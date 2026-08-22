//
//  GenerationEngine3StudioPreviewRenderer.swift
//  Jeska Studio
//
//  S1.0 — Studio presentation adapter. Renders preview/lineart bytes from
//  already-materialized Engine 3 physical authorities. Not an authority.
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
        let previewImage = try drawNumbers(on: filled, annotations: annotations)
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

    private static func renderPixels(
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        fillColours: Bool
    ) throws -> CGImage {
        let width = regions.labelMap.width
        let height = regions.labelMap.height
        let labels = regions.labelMap.rowMajorLabels
        var bytes = [UInt8](repeating: 255, count: width * height * 4)

        func writePixel(index: Int, red: UInt8, green: UInt8, blue: UInt8) {
            let offset = index * 4
            bytes[offset] = blue
            bytes[offset + 1] = green
            bytes[offset + 2] = red
            bytes[offset + 3] = 255
        }

        if fillColours {
            for index in labels.indices {
                let label = labels[index]
                guard let region = regions.region(label: label),
                      let colour = palette.colour(paintNumber: region.paintNumber)
                else {
                    continue
                }
                writePixel(
                    index: index,
                    red: GenerationEngine3PhysicalExportColourProjection.displayByte(
                        from: colour.rgb.red
                    ),
                    green: GenerationEngine3PhysicalExportColourProjection.displayByte(
                        from: colour.rgb.green
                    ),
                    blue: GenerationEngine3PhysicalExportColourProjection.displayByte(
                        from: colour.rgb.blue
                    )
                )
            }
        }

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let label = labels[index]
                guard label > 0 else { continue }
                let rightDiffers = x + 1 < width && labels[index + 1] != label
                let bottomDiffers = y + 1 < height && labels[index + width] != label
                let onImageEdge = x == 0 || y == 0 || x == width - 1 || y == height - 1
                if rightDiffers || bottomDiffers || onImageEdge {
                    writePixel(index: index, red: 0, green: 0, blue: 0)
                }
            }
        }

        return try makeImage(width: width, height: height, bytes: bytes)
    }

    private static func drawNumbers(
        on image: CGImage,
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

    private static func makeImage(width: Int, height: Int, bytes: [UInt8]) throws -> CGImage {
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
