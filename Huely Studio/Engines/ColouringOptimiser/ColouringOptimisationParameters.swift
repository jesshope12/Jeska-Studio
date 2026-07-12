//
//  ColouringOptimisationParameters.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Configurable weights applied when scoring merge candidates.
///
/// Each weight is normalised to the range 0.0–1.0. The scoring engine
/// combines weighted rule values to decide whether a merge improves
/// the colouring experience. Weights across a preset sum to 1.0.
nonisolated struct MergeRuleWeights: Sendable, Equatable {
    let sizeBenefit: Double
    let sharedEdgeStrength: Double
    let colourCompatibility: Double
    let shapeImprovement: Double
    let visualImpactPenalty: Double
    let detailPreservation: Double
    let mergedShapeBenefit: Double
    let placementSuitabilityBenefit: Double

    /// Sum of all weights (expected ≈ 1.0 for presets).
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
