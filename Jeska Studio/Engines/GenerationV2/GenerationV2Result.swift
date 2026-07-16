//
//  GenerationV2Result.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Aggregate output of the Generation Engine v2 middle stages
/// (Visual Analysis → Paintability Planner → Region Builder → Region Refinement).
///
/// Number Placement and Export remain shared tail engines and are not included here
/// until a typed handoff from `RegionRefinementResult` is defined.
nonisolated struct GenerationV2Result: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan
    let regionCount: Int
    let refinement: RegionRefinementResult
}
