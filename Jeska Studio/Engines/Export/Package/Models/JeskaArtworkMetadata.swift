//
//  JeskaArtworkMetadata.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Artwork information written to `metadata.json`.
///
/// Fields follow the conceptual `EXPORT_FORMAT.md` metadata responsibilities
/// (title, collection, author, difficulty, estimated time, region/colour counts,
/// export version) and are populated from real Stage 10 export data.
nonisolated struct JeskaArtworkMetadata: Sendable, Equatable, Codable {
    let title: String
    let collection: String
    let author: String
    let difficulty: String
    let estimatedPaintingTimeMinutes: Int?
    let regionCount: Int
    let colourCount: Int
    let exportVersion: String
}
