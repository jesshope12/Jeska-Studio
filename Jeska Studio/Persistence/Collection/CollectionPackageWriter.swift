//
//  CollectionPackageWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Writes a `CollectionPackage` to disk as a Studio `.collection` package.
///
/// Responsible only for persisting package contents (collection metadata and
/// artwork references). Does not choose storage locations, write `.artwork`
/// packages, or produce `.jeska` export packages.
protocol CollectionPackageWriter {
    func write(_ package: CollectionPackage, to url: URL) throws
}

/// Architecture placeholder. Serialization is intentionally unimplemented.
struct UnimplementedCollectionPackageWriter: CollectionPackageWriter {
    func write(_ package: CollectionPackage, to url: URL) throws {
        throw CollectionPersistenceError.notImplemented
    }
}
