//
//  PaintabilityDecisionInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 3: Paintability Decision.
///
/// Consumes Visual Analysis output without mutating it. Carries
/// `DifficultyProfile` so decision rules read intent values instead of
/// branching on `Difficulty`. Sprint G4.3: evaluator uses `detailPreservation`
/// and `targetComplexity`.
nonisolated struct PaintabilityDecisionInput: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext, analysis: VisualAnalysis) {
        self.context = context
        self.analysis = analysis
    }

    init(visualAnalysisResult: VisualAnalysisResult) {
        self.context = visualAnalysisResult.context
        self.analysis = visualAnalysisResult.analysis
    }
}
