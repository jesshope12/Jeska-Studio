//
//  CollectionPublishPlan.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// One artwork plus its already-persisted runtime painting assets.
struct CollectionPublishArtworkPayload: Equatable {
    let artwork: Artwork
    let runtimeAssets: ArtworkRuntimeAssets
}

/// Validated orchestration plan for publishing a Collection.
///
/// Produced after repository lookups and validation succeed.
/// Describes *what* will be published; writing the `.jeska` package is separate.
struct CollectionPublishPlan: Equatable {
    /// The collection approved for publish.
    let collection: Collection
    /// Member artworks with loaded runtime assets, in collection sort order.
    let payloads: [CollectionPublishArtworkPayload]

    var artworks: [Artwork] {
        payloads.map(\.artwork)
    }

    var artworkIDs: [UUID] {
        payloads.map(\.artwork.id)
    }

    init(collection: Collection, payloads: [CollectionPublishArtworkPayload]) {
        self.collection = collection
        self.payloads = payloads
    }
}
