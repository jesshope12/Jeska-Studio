//
//  ColourContinuityAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Deterministic colour-continuity analysis for Generation v2 Visual Analysis.
///
/// # What the ColourContinuityMap measures
///
/// Per-pixel likelihood (`0...1`) that the local area belongs to the **same
/// continuous painted surface**, even when neighbouring palette colours differ.
/// High values mark coherent flats and soft ramps; low values mark hard object
/// boundaries and busy flecked detail.
///
/// # Algorithm
///
/// **Compose EdgeMap × GradientMap × TextureMap** (no additional pixel sampling).
///
/// Operates on the quantised-image analysis already produced for the same frame:
///
/// 1. Require matching non-placeholder `EdgeMap`, `GradientMap`, and `TextureMap`.
/// 2. For each pixel read:
///    - `edge` — `EdgeMap` strength (hard boundary evidence)
///    - `smooth` — `GradientMap` smoothness (gradual tonal transition)
///    - `texture` — `TextureMap` density (repeated fine detail)
/// 3. **Boundary openness** — `open = 1 − edge`
///    Strong edges collapse continuity across object silhouettes.
/// 4. **Surface calmness** — `calm = 1 − texture`
///    Busy texture is not one smooth painted surface.
/// 5. **Base continuity** — `base = open × (1 − 0.70 × texture)`
///    Flat, edge-free paint stays high; flecked detail is pulled down.
/// 6. **Soft-ramp lift** — add `0.35 × smooth × open`
///    Gradual colour steps (high gradient smoothness, weak edges) raise
///    continuity so neighbouring shades can still read as one surface.
/// 7. Clamp the result to `0...1`.
///
/// Outcomes:
/// - Flat same-colour interior → high continuity.
/// - Soft shading ramp → high continuity (colours differ, surface continues).
/// - Strong object edge → near-zero continuity.
/// - Fine texture → reduced continuity.
///
/// # Why continuity matters for paint-by-number
///
/// A sky or cheek should feel like one paint area across several palette steps.
/// Without continuity, Region Builder would hard-cut every shade boundary and
/// over-fragment smooth subjects. Continuity marks where colours may stay
/// grouped and where a silhouette must remain a break.
///
/// # Who consumes this
///
/// **Paintability Planner** (v2 Engine 3) is the primary consumer for merge/split
/// intent and protected boundaries. **Region Builder** (Engine 4) may use it
/// when growing initial regions across soft colour steps. Visual Analysis never
/// creates regions.
///
/// Deterministic only — no ML / AI. Descriptive only — no merge, split, or
/// segmentation.
/// Sprint G4.2: composition weights are scaled from `textureSensitivity` and
/// `colourSensitivity`. Sibling maps are already difficulty-interpreted.
/// Classic weight scales are identity.
nonisolated enum ColourContinuityAnalyzer {
    /// How strongly texture density suppresses base continuity (Classic).
    private static let texturePenalty: Float = 0.70
    /// Extra continuity granted along soft ramps (Classic; scaled by openness).
    private static let softRampLift: Float = 0.35

    enum AnalysisError: Error {
        case placeholderInput
        case dimensionMismatch
    }

    /// Builds a `ColourContinuityMap` from sibling Visual Analysis maps of the
    /// same quantised image.
    ///
    /// - Parameter profile: Difficulty intent; reads texture / colour sensitivities.
    static func analyze(
        edgeMap: EdgeMap,
        gradientMap: GradientMap,
        textureMap: TextureMap,
        profile: DifficultyProfile = DifficultyEngine.classic
    ) throws -> ColourContinuityMap {
        guard !edgeMap.isPlaceholder,
              !gradientMap.isPlaceholder,
              !textureMap.isPlaceholder
        else {
            throw AnalysisError.placeholderInput
        }

        let width = edgeMap.width
        let height = edgeMap.height
        guard gradientMap.width == width, gradientMap.height == height,
              textureMap.width == width, textureMap.height == height,
              edgeMap.strengths.count == width * height,
              gradientMap.smoothnesses.count == width * height,
              textureMap.densities.count == width * height
        else {
            throw AnalysisError.dimensionMismatch
        }

        // Relax reduces texture significance; Masterpiece preserves it.
        let effectiveTexturePenalty = min(
            texturePenalty * VisualAnalysisDifficultyScaling.weightScale(
                sensitivity: profile.textureSensitivity
            ),
            1
        )
        // Higher colour sensitivity lifts soft-ramp continuity (subtle transitions).
        let effectiveSoftRampLift = softRampLift * VisualAnalysisDifficultyScaling.weightScale(
            sensitivity: profile.colourSensitivity
        )

        let pixelCount = width * height
        var continuities = [Float](repeating: 0, count: pixelCount)

        for index in 0..<pixelCount {
            let edge = edgeMap.strengths[index]
            let smooth = gradientMap.smoothnesses[index]
            let texture = textureMap.densities[index]

            let open = 1 - edge
            let base = open * (1 - (effectiveTexturePenalty * texture))
            let lifted = base + (effectiveSoftRampLift * smooth * open)
            continuities[index] = min(max(lifted, 0), 1)
        }

        return ColourContinuityMap(width: width, height: height, continuities: continuities)
    }
}
