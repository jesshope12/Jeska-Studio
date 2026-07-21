//
//  GenerationSettings.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Configuration for a generation run.
///
/// Captures settings already used by Studio. Engine algorithms and additional
/// knobs remain outside this type until adopted explicitly.
struct GenerationSettings: Codable, Hashable {
    var difficulty: Difficulty

    init(difficulty: Difficulty = .classic) {
        self.difficulty = difficulty
    }
}
