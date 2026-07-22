//
//  CollectionPublisherError.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Failures raised while planning or publishing a Collection.
enum CollectionPublisherError: Error, Equatable, Sendable, LocalizedError {
    /// No collection exists for the requested identity.
    case collectionNotFound(UUID)
    /// A referenced artwork could not be loaded from the artwork repository.
    case artworkNotFound(UUID)
    /// The collection failed validation (empty membership, invalid metadata, or invalid cover).
    case invalidCollection
    /// A member artwork is missing required runtime painting assets.
    case missingRuntimeAssets(UUID)
    /// Runtime assets exist but cannot be interpreted for publishing.
    case invalidRuntimeAssets(UUID)
    /// Writing the `.jeska` package to disk failed.
    case failedToWritePackage

    var errorDescription: String? {
        switch self {
        case .collectionNotFound(let id):
            return "The collection \(id.uuidString) could not be found."
        case .artworkNotFound(let id):
            return "The artwork \(id.uuidString) referenced by this collection could not be found."
        case .invalidCollection:
            return "The collection is not valid for publishing."
        case .missingRuntimeAssets(let id):
            return "Artwork \(id.uuidString) is missing required runtime painting assets (preview, line art, palette, and geometry). Generate the artwork before publishing."
        case .invalidRuntimeAssets(let id):
            return "Artwork \(id.uuidString) has runtime assets that could not be read for publishing. Regenerate the artwork, then try again."
        case .failedToWritePackage:
            return "The published .jeska package could not be written."
        }
    }
}
