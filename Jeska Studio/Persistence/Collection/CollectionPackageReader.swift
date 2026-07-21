//
//  CollectionPackageReader.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Reads a Studio `.collection` package from disk into a `CollectionPackage`.
///
/// Responsible only for loading package contents. Does not locate packages,
/// resolve Artwork entities, or participate in export / publishing.
protocol CollectionPackageReader {
    func read(from url: URL) throws -> CollectionPackage
}

/// Architecture placeholder. Serialization is intentionally unimplemented.
struct UnimplementedCollectionPackageReader: CollectionPackageReader {
    func read(from url: URL) throws -> CollectionPackage {
        throw CollectionPersistenceError.notImplemented
    }
}
