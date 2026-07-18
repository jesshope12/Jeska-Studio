//
//  JeskaArtworkMetadata.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Artwork information written to `metadata.json`.
///
/// Field names are provisional until `EXPORT_FORMAT.md` defines an exact schema.
/// Conceptual fields follow the shared format contract (title, collection,
/// author, difficulty, estimated time, region/colour counts, export version).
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
