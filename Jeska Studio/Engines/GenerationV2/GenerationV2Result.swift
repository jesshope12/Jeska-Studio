//
//  GenerationV2Result.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Aggregate output of the Generation Engine v2 middle stages
/// (Visual Analysis → Paintability Decision → Region Builder → Region Refinement).
///
/// Number Placement and Export remain shared tail engines; `GenerationV2TailAdapter`
/// converts `refinement` into `NumberPlacementInput`.
///
/// Forwards `GenerationContext` so the tail and diagnostics can access
/// `DifficultyProfile` without re-resolving difficulty.
nonisolated struct GenerationV2Result: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan
    let regionCount: Int
    let refinement: RegionRefinementResult

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }
}
