//
//  FileCollectionRepository.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// File-backed `CollectionRepository` for Studio `.collection` packages.
///
/// Coordinates storage location, package reading, and package writing.
/// Packages hold collection metadata and `ArtworkReference` membership only —
/// never duplicated Artwork data or assets.
/// Persists each Collection as `<collectionID>.collection/package.json`.
struct FileCollectionRepository: CollectionRepository {
    private let storageLocation: CollectionStorageLocation
    private let reader: CollectionPackageReader
    private let writer: CollectionPackageWriter
    private let fileManager: FileManager

    init(
        storageLocation: CollectionStorageLocation,
        reader: CollectionPackageReader = FileCollectionPackageReader(),
        writer: CollectionPackageWriter = FileCollectionPackageWriter(),
        fileManager: FileManager = .default
    ) {
        self.storageLocation = storageLocation
        self.reader = reader
        self.writer = writer
        self.fileManager = fileManager
    }

    func fetchAll() throws -> [Collection] {
        try ensureRootExists()

        let contents: [URL]
        do {
            contents = try fileManager.contentsOfDirectory(
                at: storageLocation.rootURL,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
        } catch {
            throw CollectionPersistenceError.readFailed(storageLocation.rootURL)
        }

        var collections: [Collection] = []
        for url in contents where url.pathExtension.lowercased() == "collection" {
            let package = try reader.read(from: url)
            collections.append(package.collection)
        }
        return collections.sorted {
            $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
        }
    }

    func fetch(id: UUID) throws -> Collection? {
        let url = storageLocation.packageURL(forCollectionID: id)
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            return nil
        }
        return try reader.read(from: url).collection
    }

    func create(_ collection: Collection) throws {
        try ensureRootExists()
        let url = storageLocation.packageURL(forCollectionID: collection.id)
        if fileManager.fileExists(atPath: url.path) {
            throw CollectionPersistenceError.packageAlreadyExists(url)
        }
        try writer.write(CollectionPackage(collection: collection), to: url)
    }

    func update(_ collection: Collection) throws {
        try ensureRootExists()
        let url = storageLocation.packageURL(forCollectionID: collection.id)
        guard fileManager.fileExists(atPath: url.path) else {
            throw CollectionPersistenceError.packageNotFound(url)
        }
        try writer.write(CollectionPackage(collection: collection), to: url)
    }

    func delete(id: UUID) throws {
        let url = storageLocation.packageURL(forCollectionID: id)
        guard fileManager.fileExists(atPath: url.path) else {
            throw CollectionPersistenceError.packageNotFound(url)
        }
        do {
            try fileManager.removeItem(at: url)
        } catch {
            throw CollectionPersistenceError.deleteFailed(url)
        }
    }

    private func ensureRootExists() throws {
        let root = storageLocation.rootURL
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: root.path, isDirectory: &isDirectory) {
            guard isDirectory.boolValue else {
                throw CollectionPersistenceError.writeFailed(root)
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
            throw CollectionPersistenceError.writeFailed(root)
        }
    }
}
