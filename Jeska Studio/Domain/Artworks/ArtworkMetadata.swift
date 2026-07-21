//
//  ArtworkMetadata.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Descriptive metadata attached to an artwork.
struct ArtworkMetadata: Codable, Hashable {
    var author: String?
    var notes: String?
    var tags: [String]
    var version: String

    init(
        author: String? = nil,
        notes: String? = nil,
        tags: [String] = [],
        version: String = "1.0"
    ) {
        self.author = author
        self.notes = notes
        self.tags = tags
        self.version = version
    }
}
