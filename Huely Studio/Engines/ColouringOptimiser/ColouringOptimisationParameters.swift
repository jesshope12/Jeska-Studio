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
/// one contributing factor. All rules are expressed as parameters rather
/// than hard-coded values, enabling Relax, Classic, and Masterpiece presets.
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

    // MARK: - Difficulty Presets

    static func preset(for difficulty: Difficulty) -> ColouringOptimisationParameters {
        switch difficulty {
        case .relax: relax
        case .classic: classic
        case .masterpiece: masterpiece
        }
    }

    static let relax = ColouringOptimisationParameters(
        minimumPaintablePixels: 400,
        maximumThinnessRatio: 50,
        minimumCompactness: 0.15,
        minimumSharedBoundaryPixels: 2,
        maximumPaletteDistance: 80,
        minimumMergeScore: 0.45,
        maximumMergesPerPass: 2_000,
        maximumPasses: 8,
        targetOptimisationQuality: 1.01,
        ruleWeights: MergeRuleWeights(
            sizeBenefit: 0.25,
            sharedEdgeStrength: 0.18,
            colourCompatibility: 0.20,
            shapeImprovement: 0.12,
            visualImpactPenalty: 0.05,
            detailPreservation: 0.08,
            mergedShapeBenefit: 0.07,
            placementSuitabilityBenefit: 0.05
        )
    )

    static let classic = ColouringOptimisationParameters(
        minimumPaintablePixels: 100,
        maximumThinnessRatio: 120,
        minimumCompactness: 0.08,
        minimumSharedBoundaryPixels: 2,
        maximumPaletteDistance: 60,
        minimumMergeScore: 0.55,
        maximumMergesPerPass: 1_000,
        maximumPasses: 5,
        targetOptimisationQuality: 1.01,
        ruleWeights: MergeRuleWeights(
            sizeBenefit: 0.15,
            sharedEdgeStrength: 0.18,
            colourCompatibility: 0.20,
            shapeImprovement: 0.12,
            visualImpactPenalty: 0.10,
            detailPreservation: 0.10,
            mergedShapeBenefit: 0.08,
            placementSuitabilityBenefit: 0.07
        )
    )

    static let masterpiece = ColouringOptimisationParameters(
        minimumPaintablePixels: 25,
        maximumThinnessRatio: 250,
        minimumCompactness: 0.04,
        minimumSharedBoundaryPixels: 2,
        maximumPaletteDistance: 40,
        minimumMergeScore: 0.70,
        maximumMergesPerPass: 500,
        maximumPasses: 2,
        targetOptimisationQuality: 1.01,
        ruleWeights: MergeRuleWeights(
            sizeBenefit: 0.08,
            sharedEdgeStrength: 0.12,
            colourCompatibility: 0.20,
            shapeImprovement: 0.08,
            visualImpactPenalty: 0.15,
            detailPreservation: 0.22,
            mergedShapeBenefit: 0.08,
            placementSuitabilityBenefit: 0.07
        )
    )
}
