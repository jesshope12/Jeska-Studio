//
//  DifficultyEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Resolves a difficulty mode into a deterministic `DifficultyProfile`.
///
/// Single source of truth for Relax / Classic / Masterpiece strategy.
/// Generation v1 consumes `optimisationParameters` / `placementParameters`.
/// Generation v2 receives the full profile (including intent knobs) via
/// `GenerationContext`; intent values are unused until a later behaviour sprint.
/// Engine 1 quantisation and export format are intentionally untouched.
nonisolated protocol DifficultyResolving: GeneratorEngine
where Input == Difficulty, Output == DifficultyProfile {}

/// Stage — Difficulty Engine (Phase 3.5).
///
/// Does not run the paint-by-number pipeline itself. It publishes the behavioural
/// profile that Engine 3 (merge / stopping) and Engine 4 (placement quality)
/// apply for a chosen difficulty.
nonisolated struct DifficultyEngine: DifficultyResolving {
    func process(_ input: Difficulty) throws -> DifficultyProfile {
        Self.profile(for: input)
    }

    /// Resolves the deterministic profile for `difficulty`.
    static func profile(for difficulty: Difficulty) -> DifficultyProfile {
        switch difficulty {
        case .relax: relax
        case .classic: classic
        case .masterpiece: masterpiece
        }
    }

    // MARK: - Profiles

    /// Calm, forgiving painting — aggressively simplify while keeping the subject.
    static let relax = makeProfile(
        difficulty: .relax,
        primaryObjective: "Most approachable, enjoyable painting experience.",
        strategySummary: "Aggressive simplification: merge freely, enlarge regions, suppress tinies and slivers, favour readable numbers.",
        optimisationParameters: ColouringOptimisationParameters(
            minimumPaintablePixels: 400,
            maximumThinnessRatio: 50,
            minimumCompactness: 0.15,
            minimumSharedBoundaryPixels: 2,
            maximumPaletteDistance: 80,
            minimumMergeScore: 0.45,
            maximumMergesPerPass: 2_000,
            maximumPasses: 8,
            // Stop once the map is highly paintable; otherwise use the pass budget.
            targetOptimisationQuality: 0.94,
            ruleWeights: MergeRuleWeights(
                sizeBenefit: 0.25,
                sharedEdgeStrength: 0.18,
                colourCompatibility: 0.20,
                shapeImprovement: 0.12,
                visualImpactPenalty: 0.05,
                detailPreservation: 0.08,
                mergedShapeBenefit: 0.07,
                placementSuitabilityBenefit: 0.05,
                importancePenalty: 0.10
            )
        ),
        placementParameters: NumberPlacementParameters(
            clearanceWeight: 0.50,
            centreWeight: 0.25,
            readabilityWeight: 0.25,
            smallRegionPixelThreshold: 8,
            minimumPrimaryClearance: 2,
            enablePlateauPruning: true
        )
    )

    /// Signature Jeska balance — recommended default.
    static let classic = makeProfile(
        difficulty: .classic,
        primaryObjective: "Signature Jeska balance of detail and paintability.",
        strategySummary: "Moderate merges and colour sensitivity; preserve important features while keeping numbers readable.",
        optimisationParameters: ColouringOptimisationParameters(
            minimumPaintablePixels: 100,
            maximumThinnessRatio: 120,
            minimumCompactness: 0.08,
            minimumSharedBoundaryPixels: 2,
            maximumPaletteDistance: 60,
            minimumMergeScore: 0.55,
            maximumMergesPerPass: 1_000,
            maximumPasses: 5,
            // Pass-limited stopping — Classic relies on the balanced pass budget.
            targetOptimisationQuality: 1.01,
            ruleWeights: MergeRuleWeights(
                sizeBenefit: 0.15,
                sharedEdgeStrength: 0.18,
                colourCompatibility: 0.20,
                shapeImprovement: 0.12,
                visualImpactPenalty: 0.10,
                detailPreservation: 0.10,
                mergedShapeBenefit: 0.08,
                placementSuitabilityBenefit: 0.07,
                importancePenalty: 0.18
            )
        ),
        placementParameters: NumberPlacementParameters(
            clearanceWeight: 0.55,
            centreWeight: 0.30,
            readabilityWeight: 0.15,
            smallRegionPixelThreshold: 4,
            minimumPrimaryClearance: 1,
            enablePlateauPruning: true
        )
    )

    /// Artistic richness without impossible fragments.
    static let masterpiece = makeProfile(
        difficulty: .masterpiece,
        primaryObjective: "Preserve artistic richness while remaining enjoyable.",
        strategySummary: "Conservative merges: protect detail and subtle transitions; reject only unpaintable fragments; keep numbers readable.",
        optimisationParameters: ColouringOptimisationParameters(
            minimumPaintablePixels: 25,
            maximumThinnessRatio: 250,
            minimumCompactness: 0.04,
            minimumSharedBoundaryPixels: 2,
            maximumPaletteDistance: 40,
            minimumMergeScore: 0.70,
            maximumMergesPerPass: 500,
            maximumPasses: 2,
            // Stop early once quality is acceptable so detail is not over-merged.
            targetOptimisationQuality: 0.86,
            ruleWeights: MergeRuleWeights(
                sizeBenefit: 0.08,
                sharedEdgeStrength: 0.12,
                colourCompatibility: 0.20,
                shapeImprovement: 0.08,
                visualImpactPenalty: 0.15,
                detailPreservation: 0.22,
                mergedShapeBenefit: 0.08,
                placementSuitabilityBenefit: 0.07,
                importancePenalty: 0.28
            )
        ),
        placementParameters: NumberPlacementParameters(
            clearanceWeight: 0.60,
            centreWeight: 0.25,
            readabilityWeight: 0.15,
            smallRegionPixelThreshold: 3,
            minimumPrimaryClearance: 1,
            enablePlateauPruning: true
        )
    )

    /// Builds a profile with Generation v2 intent knobs.
    ///
    /// Sprint G4.1: all modes share identical intent values so V2 geometry stays
    /// unchanged. V1 optimisation / placement packages remain mode-specific.
    private static func makeProfile(
        difficulty: Difficulty,
        primaryObjective: String,
        strategySummary: String,
        optimisationParameters: ColouringOptimisationParameters,
        placementParameters: NumberPlacementParameters
    ) -> DifficultyProfile {
        let intent = DifficultyProfile.v2PlumbingIntent
        return DifficultyProfile(
            difficulty: difficulty,
            primaryObjective: primaryObjective,
            strategySummary: strategySummary,
            optimisationParameters: optimisationParameters,
            placementParameters: placementParameters,
            edgeSensitivity: intent.edgeSensitivity,
            textureSensitivity: intent.textureSensitivity,
            colourSensitivity: intent.colourSensitivity,
            seedDensity: intent.seedDensity,
            growthAggressiveness: intent.growthAggressiveness,
            targetComplexity: intent.targetComplexity,
            simplificationStrength: intent.simplificationStrength,
            detailPreservation: intent.detailPreservation
        )
    }
}
