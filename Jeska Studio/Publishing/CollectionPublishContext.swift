//
//  CollectionPublishContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Inputs required to plan or publish a Collection.
///
/// Identifies the collection to publish and where the `.jeska` package should
/// be written. Repositories supply Collection and Artwork data.
struct CollectionPublishContext: Equatable, Sendable {
    /// Identity of the collection to validate and publish.
    let collectionID: UUID
    /// Parent directory in which `<CollectionName>.jeska` will be created.
    let destinationDirectoryURL: URL

    init(collectionID: UUID, destinationDirectoryURL: URL) {
        self.collectionID = collectionID
        self.destinationDirectoryURL = destinationDirectoryURL
    }
}
