//
//  FileArtworkRepository.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// File-backed `ArtworkRepository` for Studio `.artwork` packages.
///
/// Coordinates storage location, package reading, and package writing.
/// Persists each Artwork as `<artworkID>.artwork/package.json`.
struct FileArtworkRepository: ArtworkRepository {
    private let storageLocation: ArtworkStorageLocation
    private let reader: ArtworkPackageReader
    private let writer: ArtworkPackageWriter
    private let fileManager: FileManager

    init(
        storageLocation: ArtworkStorageLocation,
        reader: ArtworkPackageReader = FileArtworkPackageReader(),
        writer: ArtworkPackageWriter = FileArtworkPackageWriter(),
        fileManager: FileManager = .default
    ) {
        self.storageLocation = storageLocation
        self.reader = reader
        self.writer = writer
        self.fileManager = fileManager
    }

    func fetchAll() throws -> [Artwork] {
        try ensureRootExists()

        let contents: [URL]
        do {
            contents = try fileManager.contentsOfDirectory(
                at: storageLocation.rootURL,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
        } catch {
            throw ArtworkPersistenceError.readFailed(storageLocation.rootURL)
        }

        var artworks: [Artwork] = []
        for url in contents where url.pathExtension.lowercased() == "artwork" {
            let package = try reader.read(from: url)
            artworks.append(package.artwork)
        }
        return artworks.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func fetch(id: UUID) throws -> Artwork? {
        let url = storageLocation.packageURL(forArtworkID: id)
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            return nil
        }
        return try reader.read(from: url).artwork
    }

    func create(_ artwork: Artwork) throws {
        try ensureRootExists()
        let url = storageLocation.packageURL(forArtworkID: artwork.id)
        if fileManager.fileExists(atPath: url.path) {
            throw ArtworkPersistenceError.packageAlreadyExists(url)
        }
        try writer.write(ArtworkPackage(artwork: artwork), to: url)
    }

    func update(_ artwork: Artwork) throws {
        try ensureRootExists()
        let url = storageLocation.packageURL(forArtworkID: artwork.id)
        guard fileManager.fileExists(atPath: url.path) else {
            throw ArtworkPersistenceError.packageNotFound(url)
        }
        try writer.write(ArtworkPackage(artwork: artwork), to: url)
    }

    func delete(id: UUID) throws {
        let url = storageLocation.packageURL(forArtworkID: id)
        guard fileManager.fileExists(atPath: url.path) else {
            throw ArtworkPersistenceError.packageNotFound(url)
        }
        do {
            try fileManager.removeItem(at: url)
        } catch {
            throw ArtworkPersistenceError.deleteFailed(url)
        }
    }

    private func ensureRootExists() throws {
        let root = storageLocation.rootURL
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: root.path, isDirectory: &isDirectory) {
            guard isDirectory.boolValue else {
                throw ArtworkPersistenceError.writeFailed(root)
            }
            return
        }
        do {
            try fileManager.createDirectory(
                at: root,
                withIntermediateDirectories: true,
                attributes: nil
            )
        } catch {
            throw ArtworkPersistenceError.writeFailed(root)
        }
    }
}
