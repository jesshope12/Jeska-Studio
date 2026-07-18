//
//  VisualAnalysisInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 2: Visual Analysis.
///
/// Consumes Engine 1 (Colour Quantisation) output without mutating it.
/// Carries `DifficultyProfile` for future intent-driven analysis; unused in G4.1.
nonisolated struct VisualAnalysisInput: Sendable {
    let context: GenerationContext

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext) {
        self.context = context
    }

    init(
        quantisationResult: ColourQuantisationResult,
        difficultyProfile: DifficultyProfile
    ) {
        self.context = GenerationContext(
            quantisation: quantisationResult,
            difficultyProfile: difficultyProfile
        )
    }
}
