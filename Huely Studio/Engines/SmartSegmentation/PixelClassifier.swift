//
//  PixelClassifier.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Maps each quantised pixel to a palette index.
///
/// `0` means the pixel is unassigned (reserved for transparent background).
nonisolated enum PixelClassifier {
    typealias PaletteIndexMap = [UInt8]

    static func classify(
        quantisedImage: CGImage,
        palette: [PaletteColour]
    ) throws -> (paletteIndexMap: PaletteIndexMap, width: Int, height: Int) {
        guard !palette.isEmpty else {
            throw SmartSegmentationError.emptyPalette
        }

        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        let lookup = PaletteLookup(palette: palette)

        var paletteIndexMap = PaletteIndexMap(repeating: 0, count: pixels.count)

        for (index, pixel) in pixels.enumerated() {
            paletteIndexMap[index] = lookup.index(for: pixel)
        }

        return (paletteIndexMap, width, height)
    }
}

// MARK: - Palette Lookup

private nonisolated struct PaletteLookup: Sendable {
    private let entries: [(index: UInt8, red: Int, green: Int, blue: Int)]

    init(palette: [PaletteColour]) {
        entries = palette.map { colour in
            (UInt8(clamping: colour.index), Int(colour.red), Int(colour.green), Int(colour.blue))
        }
    }

    func index(for pixel: PixelBuffer.RGBPixel) -> UInt8 {
        let red = Int((pixel.x * 255).rounded())
        let green = Int((pixel.y * 255).rounded())
        let blue = Int((pixel.z * 255).rounded())

        if let exact = entries.first(where: { $0.red == red && $0.green == green && $0.blue == blue }) {
            return exact.index
        }

        var bestIndex = entries[0].index
        var bestDistance = Int.max

        for entry in entries {
            let deltaRed = entry.red - red
            let deltaGreen = entry.green - green
            let deltaBlue = entry.blue - blue
            let distance = (deltaRed * deltaRed) + (deltaGreen * deltaGreen) + (deltaBlue * deltaBlue)

            if distance < bestDistance {
                bestDistance = distance
                bestIndex = entry.index
            }
        }

        return bestIndex
    }
}
