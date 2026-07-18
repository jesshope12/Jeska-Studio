//
//  GenerationV2Input.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Entry input for the Generation Engine v2 paintability-first pipeline.
///
/// Starts after shared Engine 1 (Colour Quantisation). Import and quantisation
/// remain outside this type so Generation v1 and v2 can share them.
///
/// Carries a `GenerationContext` so every downstream stage can read difficulty
/// intent from `DifficultyProfile` without branching on `Difficulty`.
nonisolated struct GenerationV2Input: Sendable {
    /// Run-scoped quantisation + difficulty profile.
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

    init(
        quantisationResult: ColourQuantisationResult,
        difficulty: Difficulty
    ) {
        self.context = GenerationContext(
            quantisation: quantisationResult,
            difficulty: difficulty
        )
    }
}
