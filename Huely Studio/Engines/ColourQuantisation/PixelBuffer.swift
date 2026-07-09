//
//  PixelBuffer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Reads and writes RGB pixel buffers using Core Graphics and vImage.
nonisolated enum PixelBuffer {
    typealias RGBPixel = SIMD3<Float>

    /// The standard 8-bit BGRA bitmap layout used for all internal processing.
    private static let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
        | CGImageAlphaInfo.premultipliedFirst.rawValue

    /// Composites an image onto a white background and returns a normalised RGB bitmap.
    ///
    /// This ensures a consistent pixel format regardless of the source image's colour space,
    /// alpha mode, or bit depth. Transparent pixels become white.
    static func normalizedImage(from image: CGImage) throws -> CGImage {
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            throw ColourQuantisationError.pixelExtractionFailed
        }

        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let normalized = context.makeImage() else {
            throw ColourQuantisationError.imageCreationFailed
        }

        return normalized
    }

    static func extractRGB(from image: CGImage) throws -> (pixels: [RGBPixel], width: Int, height: Int) {
        let normalized = try normalizedImage(from: image)
        let width = normalized.width
        let height = normalized.height
        let bytesPerRow = normalized.bytesPerRow

        guard let data = normalized.dataProvider?.data as Data? else {
            throw ColourQuantisationError.pixelExtractionFailed
        }

        var pixels = [RGBPixel]()
        pixels.reserveCapacity(width * height)

        data.withUnsafeBytes { rawBuffer in
            let pointer = rawBuffer.baseAddress!.assumingMemoryBound(to: UInt8.self)

            for row in 0..<height {
                let rowStart = row * bytesPerRow
                for column in 0..<width {
                    let offset = rowStart + (column * 4)
                    // BGRA premultiplied layout (byteOrder32Little + premultipliedFirst).
                    let blue = Float(pointer[offset]) / 255
                    let green = Float(pointer[offset + 1]) / 255
                    let red = Float(pointer[offset + 2]) / 255
                    pixels.append(RGBPixel(red, green, blue))
                }
            }
        }

        return (pixels, width, height)
    }

    static func makeImage(
        from pixels: [RGBPixel],
        width: Int,
        height: Int
    ) throws -> CGImage {
        guard pixels.count == width * height else {
            throw ColourQuantisationError.imageCreationFailed
        }

        var data = [UInt8](repeating: 255, count: width * height * 4)

        for (index, pixel) in pixels.enumerated() {
            let offset = index * 4
            data[offset] = UInt8(clamping: Int((pixel.z * 255).rounded()))
            data[offset + 1] = UInt8(clamping: Int((pixel.y * 255).rounded()))
            data[offset + 2] = UInt8(clamping: Int((pixel.x * 255).rounded()))
            data[offset + 3] = 255
        }

        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let provider = CGDataProvider(data: Data(data) as CFData),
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
            throw ColourQuantisationError.imageCreationFailed
        }

        return image
    }
}
