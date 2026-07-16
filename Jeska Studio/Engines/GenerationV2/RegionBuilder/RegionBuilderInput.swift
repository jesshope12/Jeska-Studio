//
//  RegionBuilderInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 4: Region Builder.
///
/// Consumes Paintability Planner output without mutating it.
nonisolated struct RegionBuilderInput: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan

    init(plannerResult: PaintabilityPlannerResult) {
        self.quantisation = plannerResult.quantisation
        self.analysis = plannerResult.analysis
        self.plan = plannerResult.plan
    }
}
