//
//  PaintByNumberPreviewRenderer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import CoreText
import Foundation

/// Renders a paint-by-number preview from Stage 10 export package data.
///
/// Geometry comes from the pass-through label map. Paint numbers, colours, and
/// label positions come exclusively from `JeskaExportPackage` — this renderer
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
        package: JeskaExportPackage,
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

    /// Builds a lightweight line-art image for `.jeska` `lineart.webp`.
    ///
    /// Visual asset only — not a source of painting geometry.
    static func renderLineArt(
        package: JeskaExportPackage,
        labelMap: RegionLabelMap
    ) throws -> CGImage {
        guard labelMap.width == package.width,
              labelMap.height == package.height,
              labelMap.labels.count == labelMap.width * labelMap.height
        else {
            throw PreviewError.dimensionMismatch
        }

        return try renderOutlines(
            labels: labelMap.labels,
            width: package.width,
            height: package.height
        )
    }

    /// Paints a contrasting outline for `selectedRegionID` onto an existing preview.
    ///
    /// Used by the Region Inspector so selection updates avoid a full re-render
    /// when display toggles still match the stock generation preview.
    static func overlaySelection(
        on image: CGImage,
        labelMap: RegionLabelMap,
        selectedRegionID: UInt32,
        selectedBoundingBox: CGRect?
    ) throws -> CGImage {
        guard image.width == labelMap.width,
              image.height == labelMap.height,
              labelMap.labels.count == labelMap.width * labelMap.height
        else {
            throw PreviewError.dimensionMismatch
        }

        return try overlaySelectionOutline(
            on: image,
            labels: labelMap.labels,
            width: labelMap.width,
            height: labelMap.height,
            selectedRegionID: selectedRegionID,
            selectedBoundingBox: selectedBoundingBox
        )
    }

    /// Inspector-aware preview render. Stock generation uses `render(package:labelMap:)`.
    static func render(
        package: JeskaExportPackage,
        labelMap: RegionLabelMap,
        options: RegionInspectorDisplayOptions,
        selectedRegionID: UInt32?,
        selectedBoundingBox: CGRect? = nil
    ) throws -> CGImage {
        guard labelMap.width == package.width,
              labelMap.height == package.height,
              labelMap.labels.count == labelMap.width * labelMap.height
        else {
            throw PreviewError.dimensionMismatch
        }

        // Fast path: identical to stock generation preview.
        if options.matchesStockPreview, selectedRegionID == nil {
            return try render(package: package, labelMap: labelMap)
        }

        let colourByRegion = Dictionary(
            uniqueKeysWithValues: package.regions.map {
                ($0.regionID, PixelBuffer.RGBPixel(
                    Float($0.red) / 255,
                    Float($0.green) / 255,
                    Float($0.blue) / 255
                ))
            }
        )

        let baseImage = try renderBase(
            labels: labelMap.labels,
            width: package.width,
            height: package.height,
            options: options,
            selectedRegionID: selectedRegionID,
            selectedBoundingBox: selectedBoundingBox,
            colourByRegion: colourByRegion
        )

        guard options.showNumbers else {
            return baseImage
        }

        let regionsForNumbers: [ExportedRegion]
        if options.highlightSelectedOnly, let selectedRegionID {
            regionsForNumbers = package.regions.filter { $0.regionID == selectedRegionID }
        } else {
            regionsForNumbers = package.regions
        }

        return try drawNumbers(on: baseImage, regions: regionsForNumbers)
    }

    // MARK: - Base layer (fills + outlines + selection)

    private static func renderBase(
        labels: [UInt32],
        width: Int,
        height: Int,
        options: RegionInspectorDisplayOptions,
        selectedRegionID: UInt32?,
        selectedBoundingBox: CGRect?,
        colourByRegion: [UInt32: PixelBuffer.RGBPixel]
    ) throws -> CGImage {
        let white = PixelBuffer.RGBPixel(1, 1, 1)
        let black = PixelBuffer.RGBPixel(0, 0, 0)
        let dimFill = PixelBuffer.RGBPixel(0.92, 0.92, 0.92)
        // Contrasting selection outline (orange) — display-only.
        let selectionOutline = PixelBuffer.RGBPixel(1.0, 0.45, 0.1)

        var pixels = [PixelBuffer.RGBPixel](repeating: white, count: width * height)

        let highlightOnly = options.highlightSelectedOnly && selectedRegionID != nil

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let label = labels[index]
                guard label > 0 else { continue }

                let isSelected = selectedRegionID == label

                if options.showFilledColours {
                    if highlightOnly {
                        pixels[index] = isSelected
                            ? (colourByRegion[label] ?? dimFill)
                            : dimFill
                    } else {
                        pixels[index] = colourByRegion[label] ?? white
                    }
                } else if highlightOnly && !isSelected {
                    pixels[index] = dimFill
                }
            }
        }

        if options.showOutlines {
            for y in 0..<height {
                for x in 0..<width {
                    let index = (y * width) + x
                    let label = labels[index]
                    guard label > 0 else { continue }

                    if highlightOnly, label != selectedRegionID {
                        continue
                    }

                    let rightDiffers = x + 1 < width && labels[index + 1] != label
                    let bottomDiffers = y + 1 < height && labels[index + width] != label
                    let onImageEdge = x == 0 || y == 0 || x == width - 1 || y == height - 1

                    if rightDiffers || bottomDiffers || onImageEdge {
                        pixels[index] = black
                    }
                }
            }
        }

        // Selection outline is drawn last so it stays visible over fills/outlines.
        if let selectedRegionID {
            let minX: Int
            let maxX: Int
            let minY: Int
            let maxY: Int
            if let box = selectedBoundingBox {
                minX = max(0, Int(floor(box.minX)) - 1)
                maxX = min(width - 1, Int(ceil(box.maxX)) + 1)
                minY = max(0, Int(floor(box.minY)) - 1)
                maxY = min(height - 1, Int(ceil(box.maxY)) + 1)
            } else {
                minX = 0
                maxX = width - 1
                minY = 0
                maxY = height - 1
            }

            for y in minY...maxY {
                for x in minX...maxX {
                    let index = (y * width) + x
                    let label = labels[index]
                    guard label == selectedRegionID else { continue }

                    let leftDiffers = x == 0 || labels[index - 1] != label
                    let rightDiffers = x + 1 >= width || labels[index + 1] != label
                    let topDiffers = y == 0 || labels[index - width] != label
                    let bottomDiffers = y + 1 >= height || labels[index + width] != label

                    if leftDiffers || rightDiffers || topDiffers || bottomDiffers {
                        pixels[index] = selectionOutline
                    }
                }
            }
        }

        return try PixelBuffer.makeImage(
            from: pixels,
            width: width,
            height: height
        )
    }

    /// Paints a contrasting outline for `selectedRegionID` onto an existing preview.
    private static func overlaySelectionOutline(
        on image: CGImage,
        labels: [UInt32],
        width: Int,
        height: Int,
        selectedRegionID: UInt32,
        selectedBoundingBox: CGRect?
    ) throws -> CGImage {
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
        ), let data = context.data else {
            throw PreviewError.contextCreationFailed
        }

        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        let pointer = data.bindMemory(to: UInt8.self, capacity: height * bytesPerRow)
        // BGRA in byteOrder32Little + premultipliedFirst.
        let b: UInt8 = 26
        let g: UInt8 = 115
        let r: UInt8 = 255
        let a: UInt8 = 255

        let minX: Int
        let maxX: Int
        let minY: Int
        let maxY: Int
        if let box = selectedBoundingBox {
            minX = max(0, Int(floor(box.minX)) - 1)
            maxX = min(width - 1, Int(ceil(box.maxX)) + 1)
            minY = max(0, Int(floor(box.minY)) - 1)
            maxY = min(height - 1, Int(ceil(box.maxY)) + 1)
        } else {
            minX = 0
            maxX = width - 1
            minY = 0
            maxY = height - 1
        }

        for y in minY...maxY {
            for x in minX...maxX {
                let index = (y * width) + x
                let label = labels[index]
                guard label == selectedRegionID else { continue }

                let leftDiffers = x == 0 || labels[index - 1] != label
                let rightDiffers = x + 1 >= width || labels[index + 1] != label
                let topDiffers = y == 0 || labels[index - width] != label
                let bottomDiffers = y + 1 >= height || labels[index + width] != label

                if leftDiffers || rightDiffers || topDiffers || bottomDiffers {
                    let offset = (y * bytesPerRow) + (x * 4)
                    pointer[offset] = b
                    pointer[offset + 1] = g
                    pointer[offset + 2] = r
                    pointer[offset + 3] = a
                }
            }
        }

        guard let result = context.makeImage() else {
            throw PreviewError.imageCreationFailed
        }
        return result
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

        // Draw without a Y-flip. Bitmap contexts share PixelBuffer's convention:
        // buffer row 0 is the top of the CGImage / label-map (y = 0). Flipping the
        // CTM before draw+makeImage previously inverted the entire preview.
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
                atTopLeftCenter: placement.center,
                imageHeight: height,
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
        /// Label anchor in top-left image / label-map coordinates.
        let center: CGPoint
        /// Axis-aligned glyph box in the same top-left coordinate space.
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

        let center = CGPoint(x: region.labelX, y: region.labelY)

        for size in candidates {
            let font = CTFontCreateWithName("Helvetica" as CFString, size, nil)
            let lineBounds = measure(text: text, font: font)
            let bounds = CGRect(
                x: center.x - (lineBounds.width / 2),
                y: center.y - (lineBounds.height / 2),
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

            return LabelPlacement(text: text, font: font, center: center, bounds: bounds)
        }

        return nil
    }

    private static func drawLabel(
        text: String,
        font: CTFont,
        atTopLeftCenter center: CGPoint,
        imageHeight: Int,
        in context: CGContext,
        fill: CGColor,
        halo: CGColor
    ) {
        // White halo keeps digits readable where lines are dense.
        // Offsets are in top-left image space (Y down); converted at draw time.
        let haloOffsets: [(CGFloat, CGFloat)] = [
            (-1, 0), (1, 0), (0, -1), (0, 1),
            (-1, -1), (1, -1), (-1, 1), (1, 1)
        ]

        for offset in haloOffsets {
            drawText(
                text,
                font: font,
                color: halo,
                atTopLeftCenter: CGPoint(x: center.x + offset.0, y: center.y + offset.1),
                imageHeight: imageHeight,
                in: context
            )
        }

        drawText(
            text,
            font: font,
            color: fill,
            atTopLeftCenter: center,
            imageHeight: imageHeight,
            in: context
        )
    }

    private static func drawText(
        _ text: String,
        font: CTFont,
        color: CGColor,
        atTopLeftCenter center: CGPoint,
        imageHeight: Int,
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

        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        let lineWidth = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)

        // Convert top-left label coords → default CGContext bottom-left coords.
        let contextCenterY = CGFloat(imageHeight) - center.y
        let baselineX = center.x - (CGFloat(lineWidth) / 2)
        let baselineY = contextCenterY - ((ascent - descent) / 2)

        context.textMatrix = .identity
        context.textPosition = CGPoint(x: baselineX, y: baselineY)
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
