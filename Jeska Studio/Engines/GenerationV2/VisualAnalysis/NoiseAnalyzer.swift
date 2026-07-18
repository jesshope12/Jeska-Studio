//
//  NoiseAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic noise analysis for Generation v2 Visual Analysis.
///
/// # What the NoiseMap measures
///
/// Per-pixel likelihood (`0...1`) that local variation is **insignificant image
/// noise** — isolated palette speckles, compression flecks, tiny inconsistent
/// dots — rather than meaningful structure (object edges, soft shading, or
/// intentional texture).
///
/// # Algorithm
///
/// **Local palette rarity × structure guards from sibling maps.**
///
/// 1. Read RGB from the Engine 1 quantised image and pack 8-bit RGB keys.
/// 2. Require matching non-placeholder `EdgeMap`, `GradientMap`, `TextureMap`,
///    and `ColourContinuityMap` of the same dimensions.
/// 3. For each pixel, examine the clamped 3×3 neighbourhood and compute
///    **rarity** of the centre key:
///    `rarity = 1 − (ownCount − 1) / (sampleCount − 1)`
///    so a unique fleck scores `1` and a solid patch scores `0`.
/// 4. Read sibling cues at the same pixel:
///    - `edge` — strong boundaries are structure, not noise
///    - `smooth` — soft gradient ramps are structure, not noise
///    - `texture` — some local variation supports a fleck reading
///    - `continuity` — speckles on an otherwise continuous surface are classic noise
/// 5. Combine:
///    ```
///    noise = rarity
///          × (1 − edge)
///          × (1 − 0.65 × smooth)
///          × (0.40 + 0.60 × continuity)
///          × (0.50 + 0.50 × texture)
///    ```
///    then clamp to `0...1`.
///
/// Outcomes:
/// - Isolated palette speckles on flat/continuous paint → high noise.
/// - Pixels on strong object edges → low noise.
/// - Soft shading ramps → suppressed noise.
/// - Solid flat interiors (not rare) → near-zero noise.
///
/// # Why noise matters for paint-by-number
///
/// Compression dots and speckles become single-pixel (or tiny) regions that are
/// miserable to paint and clutter the page. Flagging them early lets later
/// engines plan cleanup instead of preserving every fleck as structure.
///
/// # Who consumes this
///
/// **Region Refinement** (v2 Engine 5) is the primary consumer for noise cleanup.
/// **Paintability Planner** (Engine 3) may also use it when setting simplification
/// / cleanup intent. Visual Analysis never removes or merges regions.
///
/// Deterministic only — no ML / AI. Descriptive only — no merge, split, or
/// segmentation.
nonisolated enum NoiseAnalyzer {
    /// Half-width of the rarity neighbourhood (3×3 when fully in-bounds).
    private static let rarityRadius = 1
    /// How strongly soft-ramp smoothness suppresses noise likelihood.
    private static let smoothnessSuppression: Float = 0.65
    /// Continuity blend: speckles on continuous surfaces score higher.
    private static let continuityBase: Float = 0.40
    private static let continuityWeight: Float = 0.60
    /// Texture blend: some local variation supports a fleck reading.
    private static let textureBase: Float = 0.50
    private static let textureWeight: Float = 0.50

    enum AnalysisError: Error {
        case placeholderInput
        case dimensionMismatch
    }

    /// Soft-floor ceiling for weak rarity (active only below Classic).
    private static let maxRarityFloor: Float = 0.15

    /// Analyses the quantised image with sibling maps and returns a `NoiseMap`.
    ///
    /// Sibling maps are already difficulty-interpreted. `textureSensitivity`
    /// further scales how much local texture supports a fleck reading, and
    /// rarity itself is gated so Relax treats weak speckles as less significant.
    static func analyze(
        quantisedImage: CGImage,
        edgeMap: EdgeMap,
        gradientMap: GradientMap,
        textureMap: TextureMap,
        colourContinuityMap: ColourContinuityMap,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> NoiseMap {
        guard !edgeMap.isPlaceholder,
              !gradientMap.isPlaceholder,
              !textureMap.isPlaceholder,
              !colourContinuityMap.isPlaceholder
        else {
            throw AnalysisError.placeholderInput
        }

        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        guard edgeMap.width == width, edgeMap.height == height,
              gradientMap.width == width, gradientMap.height == height,
              textureMap.width == width, textureMap.height == height,
              colourContinuityMap.width == width, colourContinuityMap.height == height,
              edgeMap.strengths.count == width * height,
              gradientMap.smoothnesses.count == width * height,
              textureMap.densities.count == width * height,
              colourContinuityMap.continuities.count == width * height,
              pixels.count == width * height
        else {
            throw AnalysisError.dimensionMismatch
        }

        var keys = [UInt32](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            keys[index] = rgbKey(pixels[index])
        }

        var likelihoods = [Float](repeating: 0, count: pixels.count)
        let textureSensitivity = profile.textureSensitivity
        let textureWeightScale = VisualAnalysisDifficultyScaling.weightScale(
            sensitivity: textureSensitivity
        )
        let effectiveTextureWeight = textureWeight * textureWeightScale

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let rawRarity = keyRarity(
                    keys: keys,
                    width: width,
                    height: height,
                    x: x,
                    y: y
                )
                let rarity = VisualAnalysisDifficultyScaling.interpretSignal(
                    rawRarity,
                    sensitivity: textureSensitivity,
                    maxFloor: maxRarityFloor
                )

                let edge = edgeMap.strengths[index]
                let smooth = gradientMap.smoothnesses[index]
                let texture = textureMap.densities[index]
                let continuity = colourContinuityMap.continuities[index]

                let structureGuard = 1 - edge
                let rampGuard = 1 - (smoothnessSuppression * smooth)
                let continuityFactor = continuityBase + (continuityWeight * continuity)
                let textureFactor = min(
                    max(textureBase + (effectiveTextureWeight * texture), 0),
                    1
                )

                let noise = rarity
                    * structureGuard
                    * rampGuard
                    * continuityFactor
                    * textureFactor
                likelihoods[index] = min(max(noise, 0), 1)
            }
        }

        return NoiseMap(width: width, height: height, likelihoods: likelihoods)
    }

    /// How rare the centre key is inside the local rarity window (`0...1`).
    private static func keyRarity(
        keys: [UInt32],
        width: Int,
        height: Int,
        x: Int,
        y: Int
    ) -> Float {
        let centre = keys[(y * width) + x]
        let yMin = max(y - rarityRadius, 0)
        let yMax = min(y + rarityRadius, height - 1)
        let xMin = max(x - rarityRadius, 0)
        let xMax = min(x + rarityRadius, width - 1)

        var sampleCount = 0
        var ownCount = 0
        for yy in yMin...yMax {
            let row = yy * width
            for xx in xMin...xMax {
                sampleCount += 1
                if keys[row + xx] == centre {
                    ownCount += 1
                }
            }
        }

        guard sampleCount > 1 else { return 0 }
        return 1 - (Float(ownCount - 1) / Float(sampleCount - 1))
    }

    private static func rgbKey(_ pixel: PixelBuffer.RGBPixel) -> UInt32 {
        let red = UInt32(clamping: Int((pixel.x * 255).rounded()))
        let green = UInt32(clamping: Int((pixel.y * 255).rounded()))
        let blue = UInt32(clamping: Int((pixel.z * 255).rounded()))
        return (red << 16) | (green << 8) | blue
    }
}
