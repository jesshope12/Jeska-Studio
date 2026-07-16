//
//  VisualAnalysisEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Generation v2 Engine 2 — analyses the quantised image for paintability-relevant structure.
///
/// Responsibility: derive edge, gradient, texture, noise, visual-importance, and colour-continuity
/// cues that later v2 engines use to plan and build regions. Does not create regions or mutate
/// the quantised image / palette.
///
/// Independent from Generation v1 Smart Segmentation and Colouring Optimiser.
nonisolated protocol VisualAnalysisEngine: GeneratorEngine
where Input == VisualAnalysisInput, Output == VisualAnalysisResult {}

/// Architectural scaffold for Visual Analysis.
///
/// Passes quantisation through unchanged and emits an empty `VisualAnalysis` until
/// real analysis algorithms are implemented.
nonisolated struct PlaceholderVisualAnalysisEngine: VisualAnalysisEngine {
    func process(_ input: VisualAnalysisInput) throws -> VisualAnalysisResult {
        VisualAnalysisResult(
            quantisation: input.quantisation,
            analysis: .empty
        )
    }
}
