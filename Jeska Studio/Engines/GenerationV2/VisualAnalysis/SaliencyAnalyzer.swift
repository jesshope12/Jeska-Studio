//
//  SaliencyAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Deterministic saliency analysis for Generation v2 Visual Analysis.
///
/// # What the SaliencyMap measures
///
/// Per-pixel **visual importance** (`0...1`) — which parts of the quantised
/// image deserve greater preservation when the Paintability Planner allocates
/// a limited region budget. High scores mark prominent structure; low scores
/// mark noise and uninformative areas.
///
/// # Algorithm
///
/// **Structure cues + image statistics, suppressed by noise.**
///
/// 1. Read RGB from the Engine 1 quantised image via `PixelBuffer`.
/// 2. Require matching non-placeholder sibling maps:
///    `EdgeMap`, `GradientMap`, `TextureMap`, `ColourContinuityMap`, `NoiseMap`.
/// 3. Compute image statistics:
///    - Rec. 601 luminance `L` per pixel.
///    - Global mean RGB of the whole image.
///    - **Local contrast** — mean absolute luminance difference to available
///      4-neighbours, already in `0...1`.
///    - **Colour distinctiveness** — Euclidean RGB distance from the global
///      mean, normalised by `√3`.
/// 4. Build a **structure score** from sibling maps:
///    ```
///    structure = 0.40 × edge
///              + 0.20 × gradientSmoothness
///              + 0.20 × continuity
///              + 0.20 × texture
///    ```
/// 5. Build an **image cue** score:
///    ```
///    imageCue = 0.55 × localContrast + 0.45 × colourDistinctiveness
///    ```
/// 6. Combine and suppress insignificant speckles:
///    ```
///    saliency = (0.55 × structure + 0.45 × imageCue) × (1 − noise)
///    ```
///    then clamp to `0...1`.
///
/// Outcomes:
/// - Strong silhouettes and distinctive colours → high saliency.
/// - Soft coherent subject surfaces → moderate-to-high saliency.
/// - Noise flecks → suppressed even if locally contrasty.
/// - Flat, typical background paint → low-to-moderate saliency.
///
/// # Why visual importance matters for paint-by-number
///
/// Simplification is inevitable. Without saliency, the planner cannot tell a
/// face outline from background clutter and may spend the region budget on
/// flecks while eroding the subject. Importance marks what must survive.
///
/// # Who consumes this
///
/// **Paintability Planner** (v2 Engine 3) is the primary consumer for region
/// budgets and protected structure. Region Builder / Refinement may also use it
/// when choosing what to keep. Visual Analysis never creates regions.
///
/// Deterministic only — no ML / AI. Descriptive only — no merge, split, or
/// segmentation.
nonisolated enum SaliencyAnalyzer {
    private static let edgeWeight: Float = 0.40
    private static let smoothnessWeight: Float = 0.20
    private static let continuityWeight: Float = 0.20
    private static let textureWeight: Float = 0.20

    private static let contrastWeight: Float = 0.55
    private static let distinctivenessWeight: Float = 0.45

    private static let structureBlend: Float = 0.55
    private static let imageBlend: Float = 0.45

    enum AnalysisError: Error {
        case placeholderInput
        case dimensionMismatch
    }

    /// Soft-floor ceiling for weak image cues (active only below Classic).
    private static let maxImageCueFloor: Float = 0.10

    /// Analyses the quantised image with sibling maps and returns a `SaliencyMap`.
    ///
    /// Structure terms consume already difficulty-interpreted sibling maps.
    /// `colourSensitivity` additionally interprets local contrast and colour
    /// distinctiveness so subtle colour cues matter less for Relax.
    static func analyze(
        quantisedImage: CGImage,
        edgeMap: EdgeMap,
        gradientMap: GradientMap,
        textureMap: TextureMap,
        colourContinuityMap: ColourContinuityMap,
        noiseMap: NoiseMap,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> SaliencyMap {
        guard !edgeMap.isPlaceholder,
              !gradientMap.isPlaceholder,
              !textureMap.isPlaceholder,
              !colourContinuityMap.isPlaceholder,
              !noiseMap.isPlaceholder
        else {
            throw AnalysisError.placeholderInput
        }

        let (pixels, width, height) = try PixelBuffer.extractRGB(from: quantisedImage)
        guard edgeMap.width == width, edgeMap.height == height,
              gradientMap.width == width, gradientMap.height == height,
              textureMap.width == width, textureMap.height == height,
              colourContinuityMap.width == width, colourContinuityMap.height == height,
              noiseMap.width == width, noiseMap.height == height,
              edgeMap.strengths.count == width * height,
              gradientMap.smoothnesses.count == width * height,
              textureMap.densities.count == width * height,
              colourContinuityMap.continuities.count == width * height,
              noiseMap.likelihoods.count == width * height,
              pixels.count == width * height
        else {
            throw AnalysisError.dimensionMismatch
        }

        var luminance = [Float](repeating: 0, count: pixels.count)
        var meanRed: Float = 0
        var meanGreen: Float = 0
        var meanBlue: Float = 0

        for index in pixels.indices {
            let pixel = pixels[index]
            luminance[index] = (0.299 * pixel.x) + (0.587 * pixel.y) + (0.114 * pixel.z)
            meanRed += pixel.x
            meanGreen += pixel.y
            meanBlue += pixel.z
        }

        let inverseCount = 1 / Float(pixels.count)
        meanRed *= inverseCount
        meanGreen *= inverseCount
        meanBlue *= inverseCount
        let distinctivenessScale = Float(3).squareRoot()
        let colourSensitivity = profile.colourSensitivity

        var scores = [Float](repeating: 0, count: pixels.count)

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let pixel = pixels[index]

                let rawContrast = neighbourLuminanceContrast(
                    luminance: luminance,
                    width: width,
                    height: height,
                    x: x,
                    y: y
                )
                let localContrast = VisualAnalysisDifficultyScaling.interpretSignal(
                    rawContrast,
                    sensitivity: colourSensitivity,
                    maxFloor: maxImageCueFloor
                )

                let dr = pixel.x - meanRed
                let dg = pixel.y - meanGreen
                let db = pixel.z - meanBlue
                let rawDistinctiveness = min(
                    hypot(hypot(dr, dg), db) / distinctivenessScale,
                    1
                )
                let colourDistinctiveness = VisualAnalysisDifficultyScaling.interpretColourDistance(
                    rawDistinctiveness,
                    colourSensitivity: colourSensitivity,
                    maxFloor: maxImageCueFloor
                )

                let structure = (edgeWeight * edgeMap.strengths[index])
                    + (smoothnessWeight * gradientMap.smoothnesses[index])
                    + (continuityWeight * colourContinuityMap.continuities[index])
                    + (textureWeight * textureMap.densities[index])

                let imageCue = (contrastWeight * localContrast)
                    + (distinctivenessWeight * colourDistinctiveness)

                let combined = (structureBlend * structure) + (imageBlend * imageCue)
                let saliency = combined * (1 - noiseMap.likelihoods[index])
                scores[index] = min(max(saliency, 0), 1)
            }
        }

        return SaliencyMap(width: width, height: height, scores: scores)
    }

    /// Mean absolute luminance difference to available 4-neighbours (`0...1`).
    private static func neighbourLuminanceContrast(
        luminance: [Float],
        width: Int,
        height: Int,
        x: Int,
        y: Int
    ) -> Float {
        let centre = luminance[(y * width) + x]
        var total: Float = 0
        var count: Float = 0

        if y > 0 {
            total += abs(centre - luminance[((y - 1) * width) + x])
            count += 1
        }
        if x + 1 < width {
            total += abs(centre - luminance[(y * width) + (x + 1)])
            count += 1
        }
        if y + 1 < height {
            total += abs(centre - luminance[((y + 1) * width) + x])
            count += 1
        }
        if x > 0 {
            total += abs(centre - luminance[(y * width) + (x - 1)])
            count += 1
        }

        guard count > 0 else { return 0 }
        return total / count
    }
}
