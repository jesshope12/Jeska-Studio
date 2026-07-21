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
///
/// Sprint B2.2 wires responsibilities only — serialization still throws
/// `CollectionPersistenceError.notImplemented` via placeholder reader/writer.
struct FileCollectionRepository: CollectionRepository {
    private let storageLocation: CollectionStorageLocation
    private let reader: CollectionPackageReader
    private let writer: CollectionPackageWriter

    init(
        storageLocation: CollectionStorageLocation,
        reader: CollectionPackageReader = UnimplementedCollectionPackageReader(),
        writer: CollectionPackageWriter = UnimplementedCollectionPackageWriter()
    ) {
        self.storageLocation = storageLocation
        self.reader = reader
        self.writer = writer
    }

    func fetchAll() -> [Collection] {
        // Directory enumeration + deserialization arrives with serialization.
        []
    }

    func fetch(id: UUID) -> Collection? {
        let url = storageLocation.packageURL(forCollectionID: id)
        return try? reader.read(from: url).collection
    }

    func create(_ collection: Collection) {
        let url = storageLocation.packageURL(forCollectionID: collection.id)
        let package = CollectionPackage(collection: collection)
        try? writer.write(package, to: url)
    }

    func update(_ collection: Collection) {
        let url = storageLocation.packageURL(forCollectionID: collection.id)
        let package = CollectionPackage(collection: collection)
        try? writer.write(package, to: url)
    }

    func delete(id: UUID) {
        // Package removal arrives with a real writer / file-management sprint.
    }
}
