//
//  CollectionPublishResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Outcome of a successful Collection publish.
struct CollectionPublishResult: Equatable, Sendable {
    /// Identity of the published collection.
    let collectionID: UUID
    /// Artwork identities included in the publish, in plan order.
    let publishedArtworkIDs: [UUID]
    /// Location of the written `.jeska` package directory.
    let packageURL: URL

    init(collectionID: UUID, publishedArtworkIDs: [UUID], packageURL: URL) {
        self.collectionID = collectionID
        self.publishedArtworkIDs = publishedArtworkIDs
        self.packageURL = packageURL
    }
}
