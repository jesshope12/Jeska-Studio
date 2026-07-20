//
//  CollectionMetadata.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Descriptive metadata attached to a collection.
struct CollectionMetadata: Codable, Hashable {
    var author: String?
    var theme: String?
    var difficulty: CollectionDifficulty?
    var tags: [String]
    var version: String

    init(
        author: String? = nil,
        theme: String? = nil,
        difficulty: CollectionDifficulty? = nil,
        tags: [String] = [],
        version: String = "1.0"
    ) {
        self.author = author
        self.theme = theme
        self.difficulty = difficulty
        self.tags = tags
        self.version = version
    }
}

/// Strongly typed difficulty for a collection.
enum CollectionDifficulty: String, Codable {
    case relax
    case classic
    case masterpiece
}
