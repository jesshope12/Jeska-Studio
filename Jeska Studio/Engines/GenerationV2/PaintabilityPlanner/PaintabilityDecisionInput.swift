//
//  PaintabilityDecisionInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 3: Paintability Decision.
///
/// Consumes Visual Analysis output without mutating it. Difficulty / style
/// knobs may be added in a later sprint; Sprint G3.0 keeps the contract minimal.
nonisolated struct PaintabilityDecisionInput: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis

    init(quantisation: ColourQuantisationResult, analysis: VisualAnalysis) {
        self.quantisation = quantisation
        self.analysis = analysis
    }

    init(visualAnalysisResult: VisualAnalysisResult) {
        self.quantisation = visualAnalysisResult.quantisation
        self.analysis = visualAnalysisResult.analysis
    }
}
