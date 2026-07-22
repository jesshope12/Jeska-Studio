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

/// Writes `<artworkID>.artwork/package.json` using JSON serialization.
struct FileArtworkPackageWriter: ArtworkPackageWriter {
    func write(_ package: ArtworkPackage, to url: URL) throws {
        try validatePackageURL(url)
        try preparePackageDirectory(at: url)

        let data = try ArtworkPackageJSONCoding.encode(package)
        let fileURL = url.appendingPathComponent(
            ArtworkPackage.packageJSONFileName,
            isDirectory: false
        )
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            throw ArtworkPersistenceError.writeFailed(fileURL)
        }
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

    /// Ensures the package directory exists without deleting sidecar assets.
    private func preparePackageDirectory(at packageURL: URL) throws {
        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: packageURL.path, isDirectory: &isDirectory) {
            guard isDirectory.boolValue else {
                throw ArtworkPersistenceError.writeFailed(packageURL)
            }
            return
        }

        do {
            try fileManager.createDirectory(
                at: packageURL,
                withIntermediateDirectories: true,
                attributes: nil
            )
        } catch {
            throw ArtworkPersistenceError.writeFailed(packageURL)
        }
    }
}
