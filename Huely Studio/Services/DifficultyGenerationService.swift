//
//  DifficultyGenerationService.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import Foundation

/// Resolves difficulty behaviour for the shared paint-by-number pipeline.
///
/// Phase 3.5: delegates to `DifficultyEngine`, the single source of truth for
/// Relax / Classic / Masterpiece optimisation and placement behaviour.
protocol DifficultyGenerating: Sendable {
    func profile(for difficulty: Difficulty) -> DifficultyProfile
}

struct DifficultyGenerationService: DifficultyGenerating {
    func profile(for difficulty: Difficulty) -> DifficultyProfile {
        DifficultyEngine.profile(for: difficulty)
    }
}
