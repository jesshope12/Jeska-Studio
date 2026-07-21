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

/// Reads `<collectionID>.collection/package.json` using JSON serialization.
struct FileCollectionPackageReader: CollectionPackageReader {
    func read(from url: URL) throws -> CollectionPackage {
        try validatePackageURL(url)

        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            throw CollectionPersistenceError.packageNotFound(url)
        }

        let fileURL = url.appendingPathComponent(
            CollectionPackage.packageJSONFileName,
            isDirectory: false
        )
        guard fileManager.fileExists(atPath: fileURL.path) else {
            throw CollectionPersistenceError.invalidPackageContents(url)
        }

        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            throw CollectionPersistenceError.readFailed(fileURL)
        }

        return try CollectionPackageJSONCoding.decode(data)
    }

    private func validatePackageURL(_ packageURL: URL) throws {
        let pathExtension = packageURL.pathExtension.lowercased()
        guard pathExtension == "collection",
              !packageURL.lastPathComponent.isEmpty,
              packageURL.lastPathComponent != ".collection"
        else {
            throw CollectionPersistenceError.invalidPackageURL(packageURL)
        }
    }
}
