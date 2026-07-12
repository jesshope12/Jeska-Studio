//
//  NoiseAnalysis.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic estimate of whether a region is insignificant image noise.
///
/// Measurements only — never merges, deletes, or alters regions.
nonisolated struct NoiseAnalysis: Sendable, Equatable {
    /// Combined noise likelihood in `0...1` (higher ⇒ more noise-like).
    let noiseProbability: Double
    /// Contribution from very small area (`0...1`).
    let smallAreaContribution: Double
    /// Contribution from weak colour contrast vs neighbours (`0...1`).
    let weakContrastContribution: Double
    /// Contribution from isolation / few neighbours (`0...1`).
    let isolationContribution: Double
    /// Contribution from fragmented / sliver-like boundaries (`0...1`).
    let fragmentationContribution: Double
}

/// Computes `NoiseAnalysis` from shape, contrast, and adjacency signals.
nonisolated enum NoiseAnalyser {
    /// Pixel count at/below which size is considered fully noise-like.
    static let tinyAreaPixels = 8
    /// Pixel count at/above which size contributes zero small-area noise.
    static let smallAreaCeilingPixels = 64

    static func analyze(
        region: PaintableRegion,
        shape: ShapeQuality,
        colourContrast: Double,
        isolationScore: Double
    ) -> NoiseAnalysis {
        let smallArea = smallAreaContribution(pixelCount: region.pixelCount)
        let weakContrast = clamp01(1 - colourContrast)
        let isolation = clamp01(isolationScore)
        let fragmentation = fragmentationContribution(shape: shape)

        // Deterministic weighted blend — size and fragmentation dominate.
        let noiseProbability = clamp01(
            (smallArea * 0.40)
                + (weakContrast * 0.20)
                + (isolation * 0.15)
                + (fragmentation * 0.25)
        )

        return NoiseAnalysis(
            noiseProbability: noiseProbability,
            smallAreaContribution: smallArea,
            weakContrastContribution: weakContrast,
            isolationContribution: isolation,
            fragmentationContribution: fragmentation
        )
    }

    private static func smallAreaContribution(pixelCount: Int) -> Double {
        if pixelCount <= tinyAreaPixels {
            return 1
        }
        if pixelCount >= smallAreaCeilingPixels {
            return 0
        }
        let span = Double(smallAreaCeilingPixels - tinyAreaPixels)
        return clamp01(1 - Double(pixelCount - tinyAreaPixels) / span)
    }

    private static func fragmentationContribution(shape: ShapeQuality) -> Double {
        let thinnessFactor = clamp01(shape.thinness / 80)
        let elongationFactor = clamp01((shape.elongation - 1) / 6)
        let compactnessFactor = clamp01(1 - shape.compactness)
        return clamp01((thinnessFactor * 0.45) + (elongationFactor * 0.25) + (compactnessFactor * 0.30))
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
