//
//  StudioRepositories.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// Shared Application Support repository factories for Studio UI.
enum StudioRepositories {
    static func makeArtworkRepository() -> FileArtworkRepository {
        FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: artworkRootURL)
        )
    }

    static func makeCollectionRepository() -> FileCollectionRepository {
        FileCollectionRepository(
            storageLocation: FileCollectionStorageLocation(rootURL: collectionRootURL)
        )
    }

    static var artworkRootURL: URL {
        studioSupportURL.appendingPathComponent("Artworks", isDirectory: true)
    }

    static var collectionRootURL: URL {
        studioSupportURL.appendingPathComponent("Collections", isDirectory: true)
    }

    /// Legacy internal Application Support folder for published packages.
    /// User-facing publish now uses `NSSavePanel` via `JeskaExportLocation`.
    static var publishedRootURL: URL {
        studioSupportURL.appendingPathComponent("Published", isDirectory: true)
    }

    private static var studioSupportURL: URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        return appSupport.appendingPathComponent("Jeska Studio", isDirectory: true)
    }
}
