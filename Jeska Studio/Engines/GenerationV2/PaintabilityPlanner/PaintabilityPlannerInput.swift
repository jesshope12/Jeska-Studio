//
//  PaintabilityPlannerInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 3: Paintability Planner (legacy scaffold).
///
/// Consumes Visual Analysis output without mutating it. Carries
/// `DifficultyProfile` for parity with the Decision Engine path.
nonisolated struct PaintabilityPlannerInput: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(visualAnalysisResult: VisualAnalysisResult) {
        self.context = visualAnalysisResult.context
        self.analysis = visualAnalysisResult.analysis
    }
}
