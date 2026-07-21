//
//  CollectionPublishContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Inputs required to plan or publish a Collection.
///
/// Identifies the collection to publish. Repositories supply Collection and
/// Artwork data; this context does not carry package bytes, export results, or
/// UI concerns.
struct CollectionPublishContext: Equatable, Sendable {
    /// Identity of the collection to validate and publish.
    let collectionID: UUID

    init(collectionID: UUID) {
        self.collectionID = collectionID
    }
}
