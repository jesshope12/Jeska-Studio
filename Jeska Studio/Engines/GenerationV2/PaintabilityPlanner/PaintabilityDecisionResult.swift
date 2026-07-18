//
//  PaintabilityDecisionResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 3: Paintability Decision.
///
/// Carries upstream `GenerationContext` and analysis forward with the
/// `PaintabilityPlan` for Region Builder. Contains no region geometry.
nonisolated struct PaintabilityDecisionResult: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext, analysis: VisualAnalysis, plan: PaintabilityPlan) {
        self.context = context
        self.analysis = analysis
        self.plan = plan
    }
}
