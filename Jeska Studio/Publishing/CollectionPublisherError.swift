//
//  CollectionPublisherError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised while planning or publishing a Collection.
enum CollectionPublisherError: Error, Equatable, Sendable {
    /// Package serialization / disk publish is not implemented yet (architecture stub).
    case notImplemented
    /// No collection exists for the requested identity.
    case collectionNotFound(UUID)
    /// The collection does not contain exactly `Collection.completeArtworkCount` artworks.
    case collectionIncomplete(expected: Int, actual: Int)
    /// A referenced artwork could not be loaded from the artwork repository.
    case artworkMissing(UUID)
    /// `coverArtworkID` is set but is not among the collection's artwork references.
    case invalidCoverArtwork(UUID)
}
