//
//  ArtworkPackageWriter.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Writes an `ArtworkPackage` to disk as a Studio `.artwork` package.
///
/// Responsible only for persisting package contents. Does not choose storage
/// locations, update repositories, or produce `.jeska` export packages.
protocol ArtworkPackageWriter {
    func write(_ package: ArtworkPackage, to url: URL) throws
}

/// Architecture placeholder. Serialization is intentionally unimplemented.
struct UnimplementedArtworkPackageWriter: ArtworkPackageWriter {
    func write(_ package: ArtworkPackage, to url: URL) throws {
        throw ArtworkPersistenceError.notImplemented
    }
}
