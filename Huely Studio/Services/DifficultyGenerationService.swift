//
//  DifficultyGenerationService.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import Foundation

/// Generates paint-by-number artwork at a chosen difficulty from the same source pair.
///
/// `DifficultyGenerationService` is the future home of Relax, Classic, and Masterpiece
/// generation. Each difficulty applies different region-detection and palette constraints
/// while sharing the same underlying generation pipeline.
///
/// Implemented in Phase 2.
protocol DifficultyGenerating: Sendable {
    func generate(
        difficulty: Difficulty
    ) async throws -> GeneratedArtworkPlaceholder
}

/// Temporary placeholder until the generation engine is built in Phase 2.
struct GeneratedArtworkPlaceholder: Sendable {
    let difficulty: Difficulty
}

/// Placeholder service stub. Real generation logic arrives in Phase 2.
struct DifficultyGenerationService: DifficultyGenerating {
    func generate(
        difficulty: Difficulty
    ) async throws -> GeneratedArtworkPlaceholder {
        GeneratedArtworkPlaceholder(difficulty: difficulty)
    }
}
