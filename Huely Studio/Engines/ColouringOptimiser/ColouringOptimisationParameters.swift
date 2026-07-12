//
//  ColouringOptimisationParameters.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Configurable weights applied when scoring merge candidates.
///
/// Benefit / inverted-penalty weights are normalised to the range 0.0–1.0 and
/// sum to ≈ 1.0 for presets. `importancePenalty` is a separate subtractive
/// scale applied after the weighted sum (Phase 3.6.1).
nonisolated struct MergeRuleWeights: Sendable, Equatable {
    let sizeBenefit: Double
    let sharedEdgeStrength: Double
    let colourCompatibility: Double
    let shapeImprovement: Double
    let visualImpactPenalty: Double
    let detailPreservation: Double
    let mergedShapeBenefit: Double
    let placementSuitabilityBenefit: Double
    /// Scale for subtractive `visualImportance` penalty (not part of `total`).
    let importancePenalty: Double

    /// Sum of additive rule weights (expected ≈ 1.0 for presets).
    /// Excludes `importancePenalty`, which is applied after the weighted sum.
    var total: Double {
        sizeBenefit
            + sharedEdgeStrength
            + colourCompatibility
            + shapeImprovement
            + visualImpactPenalty
            + detailPreservation
            + mergedShapeBenefit
            + placementSuitabilityBenefit
    }
}

/// Configuration for Engine 3: Colouring Optimiser.
///
/// The objective is to maximise colouring quality. Region count is only
/// one contributing factor. Difficulty-specific values are authored by
/// `DifficultyEngine` — use `preset(for:)` rather than constructing ad hoc.
nonisolated struct ColouringOptimisationParameters: Sendable, Equatable {
    let minimumPaintablePixels: Int
    let maximumThinnessRatio: Double
    let minimumCompactness: Double
    let minimumSharedBoundaryPixels: Int
    let maximumPaletteDistance: Int
    let minimumMergeScore: Double
    let maximumMergesPerPass: Int
    let maximumPasses: Int
    /// Stop when overall quality reaches this score (0...1).
    /// Values above 1 disable quality-target stopping.
    let targetOptimisationQuality: Double
    let ruleWeights: MergeRuleWeights

    // MARK: - Difficulty presets (sourced from DifficultyEngine)

    /// Engine 3 parameters for `difficulty`, resolved via `DifficultyEngine`.
    static func preset(for difficulty: Difficulty) -> ColouringOptimisationParameters {
        DifficultyEngine.profile(for: difficulty).optimisationParameters
    }

    static var relax: ColouringOptimisationParameters { preset(for: .relax) }
    static var classic: ColouringOptimisationParameters { preset(for: .classic) }
    static var masterpiece: ColouringOptimisationParameters { preset(for: .masterpiece) }
}
