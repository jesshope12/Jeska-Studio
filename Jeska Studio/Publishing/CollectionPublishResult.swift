//
//  CollectionPublishResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Outcome of a successful Collection publish.
///
/// Sprint B2.3 defines the result shape only. A future sprint will attach the
/// written `.jeska` package URL once serialization exists.
struct CollectionPublishResult: Equatable, Sendable {
    /// Identity of the published collection.
    let collectionID: UUID
    /// Artwork identities included in the publish, in plan order.
    let publishedArtworkIDs: [UUID]

    init(collectionID: UUID, publishedArtworkIDs: [UUID]) {
        self.collectionID = collectionID
        self.publishedArtworkIDs = publishedArtworkIDs
    }
}
