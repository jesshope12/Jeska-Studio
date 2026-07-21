//
//  CollectionPublishPlan.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Validated orchestration plan for publishing a Collection.
///
/// Produced after repository lookups and validation succeed.
/// Describes *what* will be published; writing the `.jeska` package is separate.
struct CollectionPublishPlan: Equatable {
    /// The collection approved for publish.
    let collection: Collection
    /// Member artworks in collection sort order.
    let artworks: [Artwork]

    var artworkIDs: [UUID] {
        artworks.map(\.id)
    }

    init(collection: Collection, artworks: [Artwork]) {
        self.collection = collection
        self.artworks = artworks
    }
}
