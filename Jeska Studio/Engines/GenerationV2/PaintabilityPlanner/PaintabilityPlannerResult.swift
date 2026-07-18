//
//  PaintabilityPlannerResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 3: Paintability Planner (legacy scaffold).
nonisolated struct PaintabilityPlannerResult: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }
}
