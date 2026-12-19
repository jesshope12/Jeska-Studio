//
//  GenerationEngine3StudioPreviewRenderer.swift
//  Jeska Studio
//
//  S1.0 — Studio presentation adapter. Renders preview/lineart bytes from
//  already-materialized Engine 3 physical authorities. Not an authority.
//
//  Fills stay on the pixels that own them. A shared edge or image edge
//  darkens those pixels; it does not replace them with black. Number badges
//  are drawn only when the whole badge sits inside the owning region.
//

import CoreGraphics
import CoreText
import Foundation

/// Presentation-only preview/lineart derived from Engine 3 physical authorities.
///
/// Does not modify geometry, regions, palette, or annotations. Does not invoke
/// `PaintByNumberPreviewRenderer` or the V1/V2 export pipeline.
nonisolated enum GenerationEngine3StudioPreviewRenderer {
    enum PreviewError: Error, LocalizedError {
        case emptyAuthorities
        case contextCreationFailed
        case imageCreationFailed
        case encodingFailed

        var errorDescription: String? {
            switch self {
            case .emptyAuthorities:
                "Engine 3 preview requires materialized physical regions and palette."
            case .contextCreationFailed:
                "Unable to create a drawing context for the Engine 3 preview."
            case .imageCreationFailed:
                "Unable to create the Engine 3 preview image."
            case .encodingFailed:
                "Unable to encode Engine 3 preview or lineart presentation bytes."
            }
        }
    }

    struct Presentation: Sendable {
        let previewImage: CGImage
        let previewData: Data
        let lineArtData: Data
    }

    /// How far a boundary pixel moves toward black, in 0...255.
    ///
    /// One application per pixel. Several exposed sides do not stack, so a
    /// one-pixel region stays a darkened fill instead of becoming black.
    static let previewBoundaryDarkening: UInt8 = 32
    static let lineArtBoundaryDarkening: UInt8 = 180

    static func render(
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        annotations: GenerationEngine3PhysicalAnnotations
    ) throws -> Presentation {
        guard palette.colourCount > 0, regions.regionCount > 0 else {
            throw PreviewError.emptyAuthorities
        }

        let filled = try renderPixels(
            palette: palette,
            regions: regions,
            fillColours: true
        )
        let previewImage = try drawNumbers(
            on: filled,
            regions: regions,
            annotations: annotations
        )
        let lineArtImage = try renderPixels(
            palette: palette,
            regions: regions,
            fillColours: false
        )

        guard let previewData = try? WebPImageEncoder.encode(previewImage, file: .preview),
              let lineArtData = try? WebPImageEncoder.encode(lineArtImage, file: .lineArt),
              !previewData.isEmpty,
              !lineArtData.isEmpty
        else {
            throw PreviewError.encodingFailed
        }

        return Presentation(
            previewImage: previewImage,
            previewData: previewData,
            lineArtData: lineArtData
        )
    }

    // MARK: - Pixel presentation

    /// Fills every owned pixel, then darkens pixels that touch a different
    /// region or the image edge.
    ///
    /// The darkened pixel keeps its fill. This is the boundary mark. It is
    /// not a black replacement of the boundary-owned pixel, and an image-edge
    /// pixel is not painted solid black.
    static func renderPixels(
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        fillColours: Bool
    ) throws -> CGImage {
        let width = regions.labelMap.width
        let height = regions.labelMap.height
        let labels = regions.labelMap.rowMajorLabels
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        let darkening = fillColours ? previewBoundaryDarkening : lineArtBoundaryDarkening

        func writePixel(index: Int, red: UInt8, green: UInt8, blue: UInt8, boundary: Bool) {
            let offset = index * 4
            if boundary {
                bytes[offset] = blendTowardBlack(blue, amount: darkening)
                bytes[offset + 1] = blendTowardBlack(green, amount: darkening)
                bytes[offset + 2] = blendTowardBlack(red, amount: darkening)
            } else {
                bytes[offset] = blue
                bytes[offset + 1] = green
                bytes[offset + 2] = red
            }
            bytes[offset + 3] = 255
        }

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let label = labels[index]
                let boundary = isBoundary(labels: labels, width: width, height: height, x: x, y: y)
                var red: UInt8 = 255
                var green: UInt8 = 255
                var blue: UInt8 = 255
                if fillColours, label > 0,
                   let region = regions.region(label: label),
                   let colour = palette.colour(paintNumber: region.paintNumber)
                {
                    red = GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.red)
                    green = GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.green)
                    blue = GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.blue)
                }
                writePixel(index: index, red: red, green: green, blue: blue, boundary: boundary)
            }
        }

        return try makeImage(width: width, height: height, bytes: bytes)
    }

    /// A pixel is on a boundary when an orthogonal neighbour is outside the
    /// raster or belongs to a different region. Diagonals are not boundaries.
    static func isBoundary(
        labels: [UInt32],
        width: Int,
        height: Int,
        x: Int,
        y: Int
    ) -> Bool {
        let label = labels[(y * width) + x]
        if x == 0 || y == 0 || x == width - 1 || y == height - 1 {
            return true
        }
        let neighbors = [
            labels[(y * width) + (x - 1)],
            labels[(y * width) + (x + 1)],
            labels[((y - 1) * width) + x],
            labels[((y + 1) * width) + x]
        ]
        return neighbors.contains { $0 != label }
    }

    /// Integer mix toward black. `amount` 0 keeps `component`; 255 yields 0.
    static func blendTowardBlack(_ component: UInt8, amount: UInt8) -> UInt8 {
        let kept = 255 - Int(amount)
        return UInt8((Int(component) * kept + 127) / 255)
    }

    static func drawNumbers(
        on image: CGImage,
        regions: GenerationEngine3PhysicalRegions,
        annotations: GenerationEngine3PhysicalAnnotations
    ) throws -> CGImage {
        let width = image.width
        let height = image.height
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
            | CGImageAlphaInfo.premultipliedFirst.rawValue

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            throw PreviewError.contextCreationFailed
        }

        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        let fontSize = max(6.0, min(Double(min(width, height)) / 6.0, 18.0))
        let font = CTFontCreateWithName("Helvetica" as CFString, CGFloat(fontSize), nil)
        let black = CGColor(gray: 0, alpha: 1)
        let white = CGColor(gray: 1, alpha: 1)
        let labels = regions.labelMap.rowMajorLabels

        for annotation in annotations.annotations {
            let text = "\(annotation.paintNumber)" as CFString
            let attributes: [CFString: Any] = [
                kCTFontAttributeName: font,
                kCTForegroundColorAttributeName: black
            ]
            let attributed = CFAttributedStringCreate(
                kCFAllocatorDefault,
                text,
                attributes as CFDictionary
            )!
            let line = CTLineCreateWithAttributedString(attributed)
            var ascent: CGFloat = 0
            var descent: CGFloat = 0
            var leading: CGFloat = 0
            let lineWidth = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
            let lineHeight = ascent + descent
            guard badgeFits(
                annotation: annotation,
                labels: labels,
                width: width,
                height: height,
                textWidth: lineWidth,
                textHeight: lineHeight
            ) else {
                continue
            }

            let contextCenterY = CGFloat(height) - CGFloat(annotation.position.y)
            context.setFillColor(white)
            context.fillEllipse(
                in: CGRect(
                    x: annotation.position.x - (Double(lineWidth) / 2) - 1,
                    y: Double(contextCenterY) - (Double(lineHeight) / 2) - 1,
                    width: Double(lineWidth) + 2,
                    height: Double(lineHeight) + 2
                )
            )

            context.textMatrix = .identity
            context.textPosition = CGPoint(
                x: CGFloat(annotation.position.x) - (CGFloat(lineWidth) / 2),
                y: contextCenterY - ((ascent - descent) / 2)
            )
            CTLineDraw(line, context)
        }

        guard let preview = context.makeImage() else {
            throw PreviewError.imageCreationFailed
        }
        return preview
    }

    /// The badge fits only when its ellipse rectangle lies on pixels owned by
    /// the annotation's region. A badge larger than the region is omitted.
    static func badgeFits(
        annotation: GenerationEngine3PhysicalAnnotation,
        labels: [UInt32],
        width: Int,
        height: Int,
        textWidth: CGFloat,
        textHeight: CGFloat
    ) -> Bool {
        let pad = 1.0
        let minX = annotation.position.x - (Double(textWidth) / 2) - pad
        let minY = annotation.position.y - (Double(textHeight) / 2) - pad
        let maxX = annotation.position.x + (Double(textWidth) / 2) + pad
        let maxY = annotation.position.y + (Double(textHeight) / 2) + pad
        guard minX >= 0, minY >= 0,
              maxX <= Double(width), maxY <= Double(height),
              maxX > minX, maxY > minY
        else {
            return false
        }

        let x0 = Int(floor(minX))
        let y0 = Int(floor(minY))
        let x1 = min(width, Int(ceil(maxX)))
        let y1 = min(height, Int(ceil(maxY)))
        guard x0 < x1, y0 < y1 else { return false }

        for y in y0..<y1 {
            for x in x0..<x1 {
                let coversX = Double(x) < maxX && Double(x + 1) > minX
                let coversY = Double(y) < maxY && Double(y + 1) > minY
                guard coversX, coversY else { continue }
                if labels[(y * width) + x] != annotation.regionLabel {
                    return false
                }
            }
        }
        return true
    }

    static func makeImage(width: Int, height: Int, bytes: [UInt8]) throws -> CGImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
            | CGImageAlphaInfo.premultipliedFirst.rawValue
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGBitmapInfo(rawValue: bitmapInfo),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
              )
        else {
            throw PreviewError.imageCreationFailed
        }
        return image
    }
}
