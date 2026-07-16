//
//  PaintabilityPlannerInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 3: Paintability Planner.
///
/// Consumes Visual Analysis output without mutating it.
nonisolated struct PaintabilityPlannerInput: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis

    init(visualAnalysisResult: VisualAnalysisResult) {
        self.quantisation = visualAnalysisResult.quantisation
        self.analysis = visualAnalysisResult.analysis
    }
}
