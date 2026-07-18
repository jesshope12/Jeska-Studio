//
//  VisualAnalysisResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 2: Visual Analysis.
///
/// Carries the upstream `GenerationContext` forward with a `VisualAnalysis`
/// payload for the Paintability Decision Engine. Generation v1 types are
/// intentionally not used.
nonisolated struct VisualAnalysisResult: Sendable {
    let context: GenerationContext
    let analysis: VisualAnalysis

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext, analysis: VisualAnalysis) {
        self.context = context
        self.analysis = analysis
    }
}
