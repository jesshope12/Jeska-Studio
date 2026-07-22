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
/// Persists each Artwork as `<artworkID>.artwork/package.json`, with optional
/// source imagery under `assets/` and generated painting assets under
/// `assets/` + `runtime/`.
struct FileArtworkRepository: ArtworkRepository {
    private let storageLocation: ArtworkStorageLocation
    private let reader: ArtworkPackageReader
    private let writer: ArtworkPackageWriter
    private let assetStore: ArtworkPackageAssetStore
    private let runtimeStore: ArtworkPackageRuntimeStore
    private let fileManager: FileManager

    init(
        storageLocation: ArtworkStorageLocation,
        reader: ArtworkPackageReader = FileArtworkPackageReader(),
        writer: ArtworkPackageWriter = FileArtworkPackageWriter(),
        assetStore: ArtworkPackageAssetStore = ArtworkPackageAssetStore(),
        runtimeStore: ArtworkPackageRuntimeStore = ArtworkPackageRuntimeStore(),
        fileManager: FileManager = .default
    ) {
        self.storageLocation = storageLocation
        self.reader = reader
        self.writer = writer
        self.assetStore = assetStore
        self.runtimeStore = runtimeStore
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

    func create(_ artwork: Artwork, copyingSourceImageFrom sourceURL: URL) throws {
        let didStartAccessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        try create(artwork)

        let packageURL = storageLocation.packageURL(forArtworkID: artwork.id)
        do {
            try assetStore.copySourceImage(from: sourceURL, intoPackageAt: packageURL)
        } catch {
            try? fileManager.removeItem(at: packageURL)
            throw error
        }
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

    func duplicate(id: UUID) throws -> Artwork {
        guard let original = try fetch(id: id) else {
            throw ArtworkPersistenceError.packageNotFound(
                storageLocation.packageURL(forArtworkID: id)
            )
        }

        let newID = UUID()
        let duplicated = Artwork(
            id: newID,
            name: duplicatedTitle(from: original.name),
            createdDate: Date(),
            modifiedDate: Date(),
            asset: ArtworkAsset(
                originalFilename: original.asset?.originalFilename,
                sourceImageIdentifier: original.asset?.sourceImageIdentifier ?? newID
            ),
            metadata: original.metadata,
            status: duplicatedStatus(from: original.status)
        )

        try create(duplicated)

        let sourcePackage = storageLocation.packageURL(forArtworkID: id)
        let destinationPackage = storageLocation.packageURL(forArtworkID: newID)
        try assetStore.copyAssets(from: sourcePackage, to: destinationPackage)
        try runtimeStore.copyRuntime(from: sourcePackage, to: destinationPackage)

        return duplicated
    }

    func sourceImageURL(for id: UUID) throws -> URL? {
        let packageURL = try existingPackageURL(for: id)
        return assetStore.sourceImageURL(inPackageAt: packageURL)
    }

    func saveRuntimeAssets(_ assets: ArtworkRuntimeAssets, for id: UUID) throws {
        let packageURL = try existingPackageURL(for: id)
        try runtimeStore.write(assets, intoPackageAt: packageURL)
    }

    func loadRuntimeAssets(for id: UUID) throws -> ArtworkRuntimeAssets? {
        let packageURL = try existingPackageURL(for: id)
        return runtimeStore.read(fromPackageAt: packageURL)
    }

    // MARK: - Private

    private func existingPackageURL(for id: UUID) throws -> URL {
        let packageURL = storageLocation.packageURL(forArtworkID: id)
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: packageURL.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            throw ArtworkPersistenceError.packageNotFound(packageURL)
        }
        return packageURL
    }

    private func duplicatedTitle(from name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? "Untitled Artwork" : trimmed
        if base.hasSuffix(" (Copy)") {
            return base
        }
        return "\(base) (Copy)"
    }

    private func duplicatedStatus(from status: ArtworkStatus) -> ArtworkStatus {
        switch status {
        case .draft:
            return .draft
        case .generated, .assignedToCollection, .published:
            return .generated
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
