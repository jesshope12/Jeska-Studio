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

/// Reads `<artworkID>.artwork/package.json` using JSON serialization.
struct FileArtworkPackageReader: ArtworkPackageReader {
    func read(from url: URL) throws -> ArtworkPackage {
        try validatePackageURL(url)

        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            throw ArtworkPersistenceError.packageNotFound(url)
        }

        let fileURL = url.appendingPathComponent(
            ArtworkPackage.packageJSONFileName,
            isDirectory: false
        )
        guard fileManager.fileExists(atPath: fileURL.path) else {
            throw ArtworkPersistenceError.invalidPackageContents(url)
        }

        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            throw ArtworkPersistenceError.readFailed(fileURL)
        }

        return try ArtworkPackageJSONCoding.decode(data)
    }

    private func validatePackageURL(_ packageURL: URL) throws {
        let pathExtension = packageURL.pathExtension.lowercased()
        guard pathExtension == "artwork",
              !packageURL.lastPathComponent.isEmpty,
              packageURL.lastPathComponent != ".artwork"
        else {
            throw ArtworkPersistenceError.invalidPackageURL(packageURL)
        }
    }
}
