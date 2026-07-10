//
//  PaintByNumberPreviewRenderer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import CoreText
import Foundation

/// Renders a paint-by-number preview from Stage 10 export package data.
///
/// Geometry comes from the pass-through label map. Paint numbers, colours, and
/// label positions come exclusively from `HuelyExportPackage` — this renderer
/// never recomputes engine results.
nonisolated enum PaintByNumberPreviewRenderer {
    enum PreviewError: Error, LocalizedError {
        case dimensionMismatch
        case contextCreationFailed
        case imageCreationFailed

        var errorDescription: String? {
            switch self {
            case .dimensionMismatch:
                "Export package dimensions do not match the label map."
            case .contextCreationFailed:
                "Unable to create a drawing context for the preview."
            case .imageCreationFailed:
                "Unable to create the paint-by-number preview image."
            }
        }
    }

    /// Builds a deterministic outline + numbered preview from export package data.
    static func render(
        package: HuelyExportPackage,
        labelMap: RegionLabelMap
    ) throws -> CGImage {
        guard labelMap.width == package.width,
              labelMap.height == package.height,
              labelMap.labels.count == labelMap.width * labelMap.height
        else {
            throw PreviewError.dimensionMismatch
        }

        let outlineImage = try renderOutlines(
            labels: labelMap.labels,
            width: package.width,
            height: package.height
        )

        return try drawNumbers(on: outlineImage, regions: package.regions)
    }

    // MARK: - Outline rendering

    /// Draws crisp 1-pixel region boundaries without double-painting edges.
    ///
    /// Only the right and bottom sides of each region are stroked, so shared
    /// boundaries remain a single pixel wide. Tiny regions no longer fill solid
    /// black. Region geometry is unchanged — this is display-only.
    private static func renderOutlines(
        labels: [UInt32],
        width: Int,
        height: Int
    ) throws -> CGImage {
        var pixels = [PixelBuffer.RGBPixel](
            repeating: PixelBuffer.RGBPixel(1, 1, 1),
            count: width * height
        )

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let label = labels[index]

                guard label > 0 else { continue }

                let rightDiffers = x + 1 < width && labels[index + 1] != label
                let bottomDiffers = y + 1 < height && labels[index + width] != label
                let onImageEdge = x == 0 || y == 0 || x == width - 1 || y == height - 1

                if rightDiffers || bottomDiffers || onImageEdge {
                    pixels[index] = PixelBuffer.RGBPixel(0, 0, 0)
                }
            }
        }

        return try PixelBuffer.makeImage(
            from: pixels,
            width: width,
            height: height
        )
    }

    // MARK: - Number overlay

    private static func drawNumbers(
        on image: CGImage,
        regions: [ExportedRegion]
    ) throws -> CGImage {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
            | CGImageAlphaInfo.premultipliedFirst.rawValue

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            throw PreviewError.contextCreationFailed
        }

        // Match CGImage top-left origin used by PixelBuffer / label coordinates.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        let baseFontSize = recommendedBaseFontSize(imageWidth: width, imageHeight: height)
        let black = CGColor(gray: 0, alpha: 1)
        let white = CGColor(gray: 1, alpha: 1)

        // Larger regions first so small labels yield to readable ones on collision.
        // Tie-break by ascending region ID for determinism.
        let sortedRegions = regions.sorted { lhs, rhs in
            if lhs.pixelCount != rhs.pixelCount {
                return lhs.pixelCount > rhs.pixelCount
            }
            return lhs.regionID < rhs.regionID
        }

        var occupied: [CGRect] = []
        occupied.reserveCapacity(sortedRegions.count)

        for region in sortedRegions {
            guard let placement = placeLabel(
                for: region,
                baseFontSize: baseFontSize,
                occupied: occupied
            ) else {
                continue
            }

            drawLabel(
                text: placement.text,
                font: placement.font,
                at: placement.origin,
                in: context,
                fill: black,
                halo: white
            )

            occupied.append(placement.bounds.insetBy(dx: -1.5, dy: -1.5))
        }

        guard let result = context.makeImage() else {
            throw PreviewError.imageCreationFailed
        }

        return result
    }

    // MARK: - Label placement (renderer-only)

    private struct LabelPlacement {
        let text: String
        let font: CTFont
        let origin: CGPoint
        let bounds: CGRect
    }

    /// Chooses a readable font size and skips labels that cannot fit cleanly.
    private static func placeLabel(
        for region: ExportedRegion,
        baseFontSize: CGFloat,
        occupied: [CGRect]
    ) -> LabelPlacement? {
        let text = "\(region.paintNumber)"
        let idealSize = fontSize(forPixelCount: region.pixelCount, base: baseFontSize)

        // Skip only when the region is too small for any readable digit.
        guard idealSize >= minimumReadableFontSize else {
            return nil
        }

        let candidates: [CGFloat] = [
            idealSize,
            max(minimumReadableFontSize, idealSize * 0.85),
            max(minimumReadableFontSize, idealSize * 0.7)
        ]

        for size in candidates {
            let font = CTFontCreateWithName("Helvetica" as CFString, size, nil)
            let lineBounds = measure(text: text, font: font)
            let origin = CGPoint(
                x: CGFloat(region.labelX) - (lineBounds.width / 2),
                y: CGFloat(region.labelY) + (lineBounds.height / 2)
            )
            let bounds = CGRect(
                x: origin.x,
                y: CGFloat(region.labelY) - (lineBounds.height / 2),
                width: lineBounds.width,
                height: lineBounds.height
            )

            // Reject labels that are larger than the region can reasonably hold.
            let regionSpan = sqrt(Double(max(region.pixelCount, 1)))
            if Double(max(bounds.width, bounds.height)) > regionSpan * 1.35 {
                continue
            }

            if occupied.contains(where: { $0.intersects(bounds) }) {
                continue
            }

            return LabelPlacement(text: text, font: font, origin: origin, bounds: bounds)
        }

        return nil
    }

    private static func drawLabel(
        text: String,
        font: CTFont,
        at origin: CGPoint,
        in context: CGContext,
        fill: CGColor,
        halo: CGColor
    ) {
        // White halo keeps digits readable where lines are dense.
        let haloOffsets: [(CGFloat, CGFloat)] = [
            (-1, 0), (1, 0), (0, -1), (0, 1),
            (-1, -1), (1, -1), (-1, 1), (1, 1)
        ]

        for offset in haloOffsets {
            drawText(
                text,
                font: font,
                color: halo,
                at: CGPoint(x: origin.x + offset.0, y: origin.y + offset.1),
                in: context
            )
        }

        drawText(text, font: font, color: fill, at: origin, in: context)
    }

    private static func drawText(
        _ text: String,
        font: CTFont,
        color: CGColor,
        at position: CGPoint,
        in context: CGContext
    ) {
        let attributes: [CFString: Any] = [
            kCTFontAttributeName: font,
            kCTForegroundColorAttributeName: color
        ]
        let attributed = CFAttributedStringCreate(
            kCFAllocatorDefault,
            text as CFString,
            attributes as CFDictionary
        )!
        let line = CTLineCreateWithAttributedString(attributed)

        context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        context.textPosition = position
        CTLineDraw(line, context)
    }

    private static func measure(text: String, font: CTFont) -> CGRect {
        let attributes: [CFString: Any] = [kCTFontAttributeName: font]
        let attributed = CFAttributedStringCreate(
            kCFAllocatorDefault,
            text as CFString,
            attributes as CFDictionary
        )!
        let line = CTLineCreateWithAttributedString(attributed)
        return CTLineGetBoundsWithOptions(line, [])
    }

    private static let minimumReadableFontSize: CGFloat = 7

    private static func recommendedBaseFontSize(imageWidth: Int, imageHeight: Int) -> CGFloat {
        let shortest = CGFloat(min(imageWidth, imageHeight))
        return max(9, min(18, shortest / 55))
    }

    /// Scales digits with region area so large fields stay clear and tiny ones shrink.
    private static func fontSize(forPixelCount pixelCount: Int, base: CGFloat) -> CGFloat {
        let span = sqrt(Double(max(pixelCount, 1)))
        let scaled = base * CGFloat(min(1.35, max(0.55, span / 18)))
        return max(minimumReadableFontSize, min(base * 1.25, scaled))
    }
}
