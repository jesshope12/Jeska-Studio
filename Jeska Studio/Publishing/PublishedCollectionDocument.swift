//
//  PublishedCollectionDocument.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// `collection.json` for a published Collection `.jeska` package (v0.1.0).
///
/// Carries Collection presentation and ordered membership only — not Artwork
/// painting payloads (those live under `artwork/<id>/package.json`).
struct PublishedCollectionDocument: Codable, Equatable {
    var id: UUID
    var title: String
    var subtitle: String?
    var description: String?
    var coverArtworkID: UUID?
    var artwork: [PublishedArtworkMembership]
    var metadata: CollectionMetadata
    var createdDate: Date
    var modifiedDate: Date

    init(collection: Collection) {
        let ordered = collection.artworkReferences.sorted { $0.sortOrder < $1.sortOrder }
        self.id = collection.id
        self.title = collection.title
        self.subtitle = collection.subtitle
        self.description = collection.description
        self.coverArtworkID = collection.coverArtworkID
        self.artwork = ordered.map {
            PublishedArtworkMembership(
                artworkID: $0.artworkID,
                displayName: $0.displayName,
                sortOrder: $0.sortOrder
            )
        }
        self.metadata = collection.metadata
        self.createdDate = collection.createdDate
        self.modifiedDate = collection.modifiedDate
    }
}

/// Ordered membership entry inside `collection.json`.
struct PublishedArtworkMembership: Codable, Equatable, Sendable {
    var artworkID: UUID
    var displayName: String
    var sortOrder: Int
}
