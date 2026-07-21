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

/// Writes `<collectionID>.collection/package.json` using JSON serialization.
struct FileCollectionPackageWriter: CollectionPackageWriter {
    func write(_ package: CollectionPackage, to url: URL) throws {
        try validatePackageURL(url)
        try preparePackageDirectory(at: url)

        let data = try CollectionPackageJSONCoding.encode(package)
        let fileURL = url.appendingPathComponent(
            CollectionPackage.packageJSONFileName,
            isDirectory: false
        )
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            throw CollectionPersistenceError.writeFailed(fileURL)
        }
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

    private func preparePackageDirectory(at packageURL: URL) throws {
        let fileManager = FileManager.default
        do {
            if fileManager.fileExists(atPath: packageURL.path) {
                try fileManager.removeItem(at: packageURL)
            }
            try fileManager.createDirectory(
                at: packageURL,
                withIntermediateDirectories: true,
                attributes: nil
            )
        } catch {
            throw CollectionPersistenceError.writeFailed(packageURL)
        }
    }
}
