//
//  CollectionStorageLocation.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Resolves on-disk locations for Studio `.collection` packages.
///
/// Owns path policy only (root directory and per-collection URLs). Does not
/// read or write package contents.
///
/// Package path: `<root>/<collectionID>.collection/` (directory package).
protocol CollectionStorageLocation {
    /// Directory that contains `.collection` packages.
    var rootURL: URL { get }

    /// Package URL for the collection with the given identity.
    func packageURL(forCollectionID id: UUID) -> URL
}

extension CollectionStorageLocation {
    /// Standard package path: `<root>/<collectionID>.collection`.
    func defaultPackageURL(forCollectionID id: UUID) -> URL {
        rootURL
            .appendingPathComponent(id.uuidString, isDirectory: false)
            .appendingPathExtension("collection")
    }
}

/// File-system storage location under a caller-supplied root directory.
struct FileCollectionStorageLocation: CollectionStorageLocation {
    let rootURL: URL

    func packageURL(forCollectionID id: UUID) -> URL {
        defaultPackageURL(forCollectionID: id)
    }
}
