//
//  Difficulty.swift
//  Huely Studio
//
//  Created by Jessica Hope on 08/07/2026.
//

import Foundation

/// The difficulty level for paint-by-number generation.
///
/// Each level produces a different region count and palette complexity
/// from the same line art and coloured artwork pair.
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
            "Fewer regions and colours for a gentle painting experience."
        case .classic:
            "Balanced detail suited to most Huely puzzles."
        case .masterpiece:
            "Maximum detail for advanced painters."
        }
    }
}
