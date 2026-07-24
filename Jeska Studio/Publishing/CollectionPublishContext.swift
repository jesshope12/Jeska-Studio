//
//  CollectionPublishContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Inputs required to plan or publish a Collection.
///
/// Identifies the collection to publish and the full `.jeska` package URL where
/// the package should be written. Repositories supply Collection and Artwork data.
struct CollectionPublishContext: Equatable, Sendable {
    /// Identity of the collection to validate and publish.
    let collectionID: UUID
    /// Full URL of the `.jeska` package directory to create (e.g. from `NSSavePanel`).
    let destinationPackageURL: URL

    init(collectionID: UUID, destinationPackageURL: URL) {
        self.collectionID = collectionID
        self.destinationPackageURL = destinationPackageURL
    }
}
