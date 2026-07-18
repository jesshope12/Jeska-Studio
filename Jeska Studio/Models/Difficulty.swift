//
//  Difficulty.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import Foundation

/// The difficulty level for paint-by-number generation.
///
/// Each level selects a `DifficultyProfile` from `DifficultyEngine`. Generation
/// v1 uses merge/placement parameter packages; Generation v2 receives the full
/// profile (including intent knobs) via `GenerationContext`.
nonisolated enum Difficulty: String, CaseIterable, Identifiable, Sendable, Codable {
    case relax
    case classic
    case masterpiece

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .relax: "Relax"
        case .classic: "Classic"
        case .masterpiece: "Masterpiece"
        }
    }

    var detail: String {
        switch self {
        case .relax:
            "Calm and forgiving — larger regions, less detail, maximum readability."
        case .classic:
            "Recommended default — balanced detail and paintability."
        case .masterpiece:
            "Artistic richness — more detail, still enjoyable to paint."
        }
    }
}
