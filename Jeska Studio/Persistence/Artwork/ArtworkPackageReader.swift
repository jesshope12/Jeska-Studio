//
//  ArtworkPackageReader.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Reads a Studio `.artwork` package from disk into an `ArtworkPackage`.
///
/// Responsible only for loading package contents. Does not locate packages,
/// mutate domain state, or participate in export / publishing.
protocol ArtworkPackageReader {
    func read(from url: URL) throws -> ArtworkPackage
}

/// Architecture placeholder. Serialization is intentionally unimplemented.
struct UnimplementedArtworkPackageReader: ArtworkPackageReader {
    func read(from url: URL) throws -> ArtworkPackage {
        throw ArtworkPersistenceError.notImplemented
    }
}
