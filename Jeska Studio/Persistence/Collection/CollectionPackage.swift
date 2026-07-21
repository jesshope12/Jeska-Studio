//
//  CollectionPackage.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// In-memory representation of a Studio `.collection` package.
///
/// A `.collection` package stores collection metadata and `ArtworkReference`
/// membership only. It does not embed Artwork entities or assets — those live
/// in separate `.artwork` packages and are resolved by identity.
///
/// Sprint B2.2 defines the container and responsibilities only. Concrete file
/// layout and serialization arrive in a later sprint.
struct CollectionPackage: Equatable {
    /// Package format version for future on-disk compatibility.
    var formatVersion: String
    /// Domain collection carried by this package (references only).
    var collection: Collection

    init(
        formatVersion: String = CollectionPackage.currentFormatVersion,
        collection: Collection
    ) {
        self.formatVersion = formatVersion
        self.collection = collection
    }

    /// Format version written by the current Studio persistence architecture.
    static let currentFormatVersion = "0.1.0"
}
