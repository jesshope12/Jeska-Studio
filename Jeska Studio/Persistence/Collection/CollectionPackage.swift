//
//  CollectionPackage.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// In-memory representation of a Studio `.collection` package.
///
/// On-disk layout:
/// ```
/// <collectionID>.collection/
///   package.json
/// ```
///
/// `package.json` encodes `formatVersion` and the domain `Collection`
/// (metadata + `ArtworkReference` membership only — no Artwork duplication).
struct CollectionPackage: Codable, Equatable {
    /// Package format version for on-disk compatibility.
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

    /// JSON file name inside a `.collection` package directory.
    static let packageJSONFileName = "package.json"
}
