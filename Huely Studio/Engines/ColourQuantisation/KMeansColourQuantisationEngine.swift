//
//  KMeansColourQuantisationEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Engine 1 implementation — k-means colour quantisation backed by vImage I/O.
nonisolated struct KMeansColourQuantisationEngine: ColourQuantisationEngine {
    func process(_ input: ColourQuantisationInput) throws -> ColourQuantisationResult {
        guard (ColourQuantisationInput.minimumColourCount...ColourQuantisationInput.maximumColourCount)
            .contains(input.colourCount)
        else {
            throw ColourQuantisationError.invalidColourCount
        }

        let (pixels, width, height) = try PixelBuffer.extractRGB(from: input.image)
        let centroids = KMeansClusterer.cluster(pixels: pixels, count: input.colourCount)
        let quantisedPixels = KMeansClusterer.mapPixels(pixels, to: centroids)
        let quantisedImage = try PixelBuffer.makeImage(
            from: quantisedPixels,
            width: width,
            height: height
        )

        let palette = makePalette(from: centroids)

        return ColourQuantisationResult(
            quantisedImage: quantisedImage,
            palette: palette,
            colourCount: palette.count
        )
    }

    private func makePalette(from centroids: [PixelBuffer.RGBPixel]) -> [PaletteColour] {
        centroids.enumerated().map { index, centroid in
            PaletteColour(
                index: index + 1,
                red: UInt8(clamping: Int((centroid.x * 255).rounded())),
                green: UInt8(clamping: Int((centroid.y * 255).rounded())),
                blue: UInt8(clamping: Int((centroid.z * 255).rounded()))
            )
        }
    }
}
