//
//  Artwork.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// The primary editable artwork entity in Jeska Studio.
///
/// Artworks are the source of truth for artwork content. Collections reference
/// artworks by `id` only. This type must remain free of generation, export,
/// rendering, and UI concerns.
struct Artwork: Codable, Hashable, Identifiable {
    let id: UUID
    var name: String
    var createdDate: Date
    var modifiedDate: Date
    var asset: ArtworkAsset?
    var metadata: ArtworkMetadata
    var status: ArtworkStatus

    init(
        id: UUID = UUID(),
        name: String,
        createdDate: Date = Date(),
        modifiedDate: Date = Date(),
        asset: ArtworkAsset? = nil,
        metadata: ArtworkMetadata = ArtworkMetadata(),
        status: ArtworkStatus = .draft
    ) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
        self.asset = asset
        self.metadata = metadata
        self.status = status
    }
}
