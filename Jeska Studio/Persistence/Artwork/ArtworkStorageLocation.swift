//
//  ArtworkStorageLocation.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Resolves on-disk locations for Studio `.artwork` packages.
///
/// Owns path policy only (root directory and per-artwork URLs). Does not read
/// or write package contents.
///
/// Package path: `<root>/<artworkID>.artwork/` (directory package).
protocol ArtworkStorageLocation {
    /// Directory that contains `.artwork` packages.
    var rootURL: URL { get }

    /// Package URL for the artwork with the given identity.
    func packageURL(forArtworkID id: UUID) -> URL
}

extension ArtworkStorageLocation {
    /// Standard package path: `<root>/<artworkID>.artwork`.
    func defaultPackageURL(forArtworkID id: UUID) -> URL {
        rootURL
            .appendingPathComponent(id.uuidString, isDirectory: false)
            .appendingPathExtension("artwork")
    }
}

/// File-system storage location under a caller-supplied root directory.
struct FileArtworkStorageLocation: ArtworkStorageLocation {
    let rootURL: URL

    func packageURL(forArtworkID id: UUID) -> URL {
        defaultPackageURL(forArtworkID: id)
    }
}
