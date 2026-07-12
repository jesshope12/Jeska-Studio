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
        #if DEBUG
        HangTrace.begin(
            .quantisation,
            detail: "colours=\(input.colourCount) \(input.image.width)×\(input.image.height)"
        )
        #endif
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

        let result = ColourQuantisationResult(
            quantisedImage: quantisedImage,
            palette: palette,
            colourCount: palette.count
        )
        #if DEBUG
        HangTrace.end(.quantisation, detail: "palette=\(palette.count)")
        #endif
        return result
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
