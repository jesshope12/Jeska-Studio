//
//  RegionBuilderInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 4: Region Builder.
///
/// ```
/// Quantised Image + PaintabilityPlan → Region Builder
/// ```
///
/// Strictly excludes Visual Analysis maps. Those are Decision Engine inputs only.
nonisolated struct RegionBuilderInput: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan

    init(quantisation: ColourQuantisationResult, plan: PaintabilityPlan) {
        self.quantisation = quantisation
        self.plan = plan
    }

    init(decisionResult: PaintabilityDecisionResult) {
        self.quantisation = decisionResult.quantisation
        self.plan = decisionResult.plan
    }

    init(plannerResult: PaintabilityPlannerResult) {
        self.quantisation = plannerResult.quantisation
        self.plan = plannerResult.plan
    }
}
