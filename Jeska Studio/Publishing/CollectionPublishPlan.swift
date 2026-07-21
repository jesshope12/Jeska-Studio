//
//  CollectionPublishPlan.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Validated orchestration plan for publishing a Collection.
///
/// Produced after repository lookups and completeness checks succeed.
/// Describes *what* will be published; it does not serialize packages or
/// write `.jeska` output.
struct CollectionPublishPlan: Equatable {
    /// The collection approved for publish.
    let collection: Collection
    /// Member artwork identities in collection sort order.
    let artworkIDs: [UUID]

    init(collection: Collection, artworkIDs: [UUID]) {
        self.collection = collection
        self.artworkIDs = artworkIDs
    }
}
