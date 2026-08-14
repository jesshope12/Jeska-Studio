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
///
/// `physicalLineage` is an additive Engine 3 physical-export extension. Legacy
/// packages omit it. Existing identity fields are not replaced.
nonisolated struct JeskaArtworkMetadata: Sendable, Equatable, Codable {
    let title: String
    let collection: String
    let author: String
    let difficulty: String
    let estimatedPaintingTimeMinutes: Int?
    let regionCount: Int
    let colourCount: Int
    let exportVersion: String
    let physicalLineage: JeskaArtworkPhysicalLineage?

    init(
        title: String,
        collection: String,
        author: String,
        difficulty: String,
        estimatedPaintingTimeMinutes: Int?,
        regionCount: Int,
        colourCount: Int,
        exportVersion: String,
        physicalLineage: JeskaArtworkPhysicalLineage? = nil
    ) {
        self.title = title
        self.collection = collection
        self.author = author
        self.difficulty = difficulty
        self.estimatedPaintingTimeMinutes = estimatedPaintingTimeMinutes
        self.regionCount = regionCount
        self.colourCount = colourCount
        self.exportVersion = exportVersion
        self.physicalLineage = physicalLineage
    }

    private enum CodingKeys: String, CodingKey {
        case title
        case collection
        case author
        case difficulty
        case estimatedPaintingTimeMinutes
        case regionCount
        case colourCount
        case exportVersion
        case physicalLineage
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        collection = try container.decode(String.self, forKey: .collection)
        author = try container.decode(String.self, forKey: .author)
        difficulty = try container.decode(String.self, forKey: .difficulty)
        estimatedPaintingTimeMinutes = try container.decodeIfPresent(
            Int.self,
            forKey: .estimatedPaintingTimeMinutes
        )
        regionCount = try container.decode(Int.self, forKey: .regionCount)
        colourCount = try container.decode(Int.self, forKey: .colourCount)
        exportVersion = try container.decode(String.self, forKey: .exportVersion)
        physicalLineage = try container.decodeIfPresent(
            JeskaArtworkPhysicalLineage.self,
            forKey: .physicalLineage
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(collection, forKey: .collection)
        try container.encode(author, forKey: .author)
        try container.encode(difficulty, forKey: .difficulty)
        try container.encode(
            estimatedPaintingTimeMinutes,
            forKey: .estimatedPaintingTimeMinutes
        )
        try container.encode(regionCount, forKey: .regionCount)
        try container.encode(colourCount, forKey: .colourCount)
        try container.encode(exportVersion, forKey: .exportVersion)
        try container.encodeIfPresent(physicalLineage, forKey: .physicalLineage)
    }
}
