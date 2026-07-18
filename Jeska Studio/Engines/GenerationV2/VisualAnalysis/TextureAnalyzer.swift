//
//  TextureAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic texture analysis for Generation v2 Visual Analysis.
///
/// # What the TextureMap measures
///
/// Local **detail density** on the Engine 1 quantised image — how busy a
/// neighbourhood is, not which colours it contains. High density marks
/// repeated fine detail; low density marks smooth painted surfaces.
///
/// Complements sibling maps:
/// - `EdgeMap` — where boundaries exist.
/// - `GradientMap` — where smooth tonal transitions exist.
/// - `TextureMap` — where repeated fine detail exists.
///
/// # Algorithm
///
/// **Neighbourhood colour-diversity + luminance variation** (fixed 5×5 window).
///
/// 1. Read RGB from the quantised image via `PixelBuffer`.
/// 2. Pack each pixel to an 8-bit RGB key and compute Rec. 601 luminance
///    `L = 0.299R + 0.587G + 0.114B`.
/// 3. For every pixel, examine the clamped 5×5 neighbourhood (radius 2).
/// 4. **Colour diversity**
///    `uniqueFraction = (uniqueKeys − 1) / (sampleCount − 1)`
///    so a flat patch scores `0` and a fully mixed window scores `1`.
/// 5. **Luminance variation**
///    population variance of `L` in the window, normalised by `0.25`
///    (theoretical max variance for values in `0...1`), then square-rooted
///    to yield a normalised standard-deviation-like term in `0...1`.
/// 6. **Density**
///    `density = 0.65 × uniqueFraction + 0.35 × normalisedStdDev`
///    (clamped to `0...1`). Diversity dominates because paint-by-number
///    fragmentation follows distinct palette flecks more than soft shade.
///
/// Smooth flats → near-zero density. Soft gradients → few unique colours →
/// low-to-moderate density (GradientMap owns that signal). Fine repeated
/// detail → many local keys and high variation → high density.
///
/// # Why texture matters for paint-by-number
///
/// Fur, leaves, and fabric weave create dozens of tiny palette islands.
/// Colouring those as separate regions is unpleasant. Density tells later
/// engines where to simplify aggressively without flattening true structure.
///
/// # Who consumes this
///
/// **Paintability Planner** (v2 Engine 3) is the primary consumer for region
/// budgets and simplification intent. **Region Refinement** (Engine 5) may
/// also use it when cleaning over-detailed areas. Visual Analysis never
/// creates regions.
///
/// Deterministic only — no ML / AI. Descriptive only — no merge, split, or
/// segmentation.
/// Sprint G4.2: raw density is interpreted with
/// `DifficultyProfile.textureSensitivity` (Relax reduces texture significance;
/// Masterpiece preserves it). Classic (`0.5`) is an identity transform.
nonisolated enum TextureAnalyzer {
    /// Half-width of the square neighbourhood (5×5 samples when fully in-bounds).
    private static let radius = 2
    /// Weight for unique-colour diversity in the combined density score.
    private static let diversityWeight: Float = 0.65
    /// Weight for normalised luminance variation in the combined density score.
    private static let variationWeight: Float = 0.35
    /// Maximum population variance for samples in `0...1` (half 0, half 1).
    private static let maxLuminanceVariance: Float = 0.25
    /// Soft-floor ceiling for weak-texture gating (active only below Classic).
    private static let maxDensityFloor: Float = 0.18

    /// Analyses `quantisedImage` and returns a `TextureMap` of matching dimensions.
    ///
    /// - Parameter profile: Difficulty intent; only `textureSensitivity` is read.
    static func analyze(
        quantisedImage: CGImage,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> TextureMap {
        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        precondition(pixels.count == width * height)

        var keys = [UInt32](repeating: 0, count: pixels.count)
        var luminance = [Float](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            let pixel = pixels[index]
            keys[index] = rgbKey(pixel)
            luminance[index] = (0.299 * pixel.x) + (0.587 * pixel.y) + (0.114 * pixel.z)
        }

        var densities = [Float](repeating: 0, count: pixels.count)
        var sampleKeys = [UInt32]()
        sampleKeys.reserveCapacity((2 * radius + 1) * (2 * radius + 1))
        let textureSensitivity = profile.textureSensitivity

        for y in 0..<height {
            for x in 0..<width {
                sampleKeys.removeAll(keepingCapacity: true)
                var sumL: Float = 0
                var sumL2: Float = 0

                let yMin = max(y - radius, 0)
                let yMax = min(y + radius, height - 1)
                let xMin = max(x - radius, 0)
                let xMax = min(x + radius, width - 1)

                for yy in yMin...yMax {
                    let row = yy * width
                    for xx in xMin...xMax {
                        let sampleIndex = row + xx
                        sampleKeys.append(keys[sampleIndex])
                        let value = luminance[sampleIndex]
                        sumL += value
                        sumL2 += value * value
                    }
                }

                let sampleCount = sampleKeys.count
                guard sampleCount > 1 else {
                    densities[(y * width) + x] = 0
                    continue
                }

                let uniqueCount = distinctKeyCount(in: sampleKeys)
                let uniqueFraction = Float(uniqueCount - 1) / Float(sampleCount - 1)

                let mean = sumL / Float(sampleCount)
                let variance = max(0, (sumL2 / Float(sampleCount)) - (mean * mean))
                let normalisedStdDev = sqrt(min(variance / maxLuminanceVariance, 1))

                let rawDensity = (diversityWeight * uniqueFraction)
                    + (variationWeight * normalisedStdDev)
                densities[(y * width) + x] = VisualAnalysisDifficultyScaling.interpretSignal(
                    min(max(rawDensity, 0), 1),
                    sensitivity: textureSensitivity,
                    maxFloor: maxDensityFloor
                )
            }
        }

        return TextureMap(width: width, height: height, densities: densities)
    }

    /// Counts distinct keys without allocating a `Set` (window is tiny).
    private static func distinctKeyCount(in keys: [UInt32]) -> Int {
        var unique = [UInt32]()
        unique.reserveCapacity(keys.count)
        for key in keys {
            if !unique.contains(key) {
                unique.append(key)
            }
        }
        return unique.count
    }

    private static func rgbKey(_ pixel: PixelBuffer.RGBPixel) -> UInt32 {
        let red = UInt32(clamping: Int((pixel.x * 255).rounded()))
        let green = UInt32(clamping: Int((pixel.y * 255).rounded()))
        let blue = UInt32(clamping: Int((pixel.z * 255).rounded()))
        return (red << 16) | (green << 8) | blue
    }
}
