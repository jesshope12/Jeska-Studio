//
//  CollectionPublisherError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised while planning or publishing a Collection.
enum CollectionPublisherError: Error, Equatable, Sendable {
    /// No collection exists for the requested identity.
    case collectionNotFound(UUID)
    /// A referenced artwork could not be loaded from the artwork repository.
    case artworkNotFound(UUID)
    /// The collection failed validation (empty membership, invalid metadata, or invalid cover).
    case invalidCollection
    /// Writing the `.jeska` package to disk failed.
    case failedToWritePackage
}
