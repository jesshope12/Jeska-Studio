//
//  GenerationContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Immutable run-scoped context for Generation Engine v2.
///
/// Created once at pipeline entry and threaded through every stage so difficulty
/// behaviour is available as profile values rather than scattered
/// `if difficulty == …` branches.
///
/// Sprint G4.2: Visual Analysis reads analysis sensitivities from
/// `difficultyProfile`. Other stages receive the profile but must not yet
/// change algorithms based on unread intent knobs.
nonisolated struct GenerationContext: Sendable {
    /// Engine 1 colour-quantisation output for this run.
    let quantisation: ColourQuantisationResult
    /// Resolved difficulty behaviour (intent + parameter packages).
    let difficultyProfile: DifficultyProfile

    /// Active difficulty mode (convenience).
    var difficulty: Difficulty { difficultyProfile.difficulty }

    init(quantisation: ColourQuantisationResult, difficultyProfile: DifficultyProfile) {
        self.quantisation = quantisation
        self.difficultyProfile = difficultyProfile
    }

    init(quantisation: ColourQuantisationResult, difficulty: Difficulty) {
        self.quantisation = quantisation
        self.difficultyProfile = DifficultyEngine.profile(for: difficulty)
    }
}
