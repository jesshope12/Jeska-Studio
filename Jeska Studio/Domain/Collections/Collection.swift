//
//  Collection.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// A curated group of artworks, referenced by identity only.
struct Collection: Codable, Hashable, Identifiable {
    /// A complete collection contains exactly this many artworks.
    static let completeArtworkCount = 4

    let id: UUID
    var title: String
    var subtitle: String?
    var description: String?
    var coverArtworkID: UUID?
    var artworkReferences: [ArtworkReference]
    var metadata: CollectionMetadata
    var createdDate: Date
    var modifiedDate: Date

    var artworkCount: Int {
        artworkReferences.count
    }

    var isComplete: Bool {
        artworkCount == Self.completeArtworkCount
    }

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String? = nil,
        description: String? = nil,
        coverArtworkID: UUID? = nil,
        artworkReferences: [ArtworkReference] = [],
        metadata: CollectionMetadata = CollectionMetadata(),
        createdDate: Date = Date(),
        modifiedDate: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.coverArtworkID = coverArtworkID
        self.artworkReferences = artworkReferences
        self.metadata = metadata
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }

    /// Assigns an artwork to this collection by appending an `ArtworkReference`
    /// and updating the artwork's status.
    mutating func assignArtwork(_ artwork: inout Artwork) {
        let reference = ArtworkReference(
            artworkID: artwork.id,
            displayName: artwork.name,
            sortOrder: artworkReferences.count
        )
        artworkReferences.append(reference)
        artwork.status = .assignedToCollection
    }
}
