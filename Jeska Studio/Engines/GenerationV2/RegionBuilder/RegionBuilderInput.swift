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
/// GenerationContext + PaintabilityPlan → Region Builder
/// ```
///
/// Strictly excludes Visual Analysis maps. Those are Decision Engine inputs only.
/// `DifficultyProfile` is available for future seed/growth/budget intent; unread in G4.1.
nonisolated struct RegionBuilderInput: Sendable {
    let context: GenerationContext
    let plan: PaintabilityPlan

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext, plan: PaintabilityPlan) {
        self.context = context
        self.plan = plan
    }

    init(decisionResult: PaintabilityDecisionResult) {
        self.context = decisionResult.context
        self.plan = decisionResult.plan
    }

    init(plannerResult: PaintabilityPlannerResult) {
        self.context = plannerResult.context
        self.plan = plannerResult.plan
    }
}
