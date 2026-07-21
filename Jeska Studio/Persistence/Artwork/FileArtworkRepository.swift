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
/// Sprint B2.1 wires responsibilities only — serialization still throws
/// `ArtworkPersistenceError.notImplemented` via placeholder reader/writer.
struct FileArtworkRepository: ArtworkRepository {
    private let storageLocation: ArtworkStorageLocation
    private let reader: ArtworkPackageReader
    private let writer: ArtworkPackageWriter

    init(
        storageLocation: ArtworkStorageLocation,
        reader: ArtworkPackageReader = UnimplementedArtworkPackageReader(),
        writer: ArtworkPackageWriter = UnimplementedArtworkPackageWriter()
    ) {
        self.storageLocation = storageLocation
        self.reader = reader
        self.writer = writer
    }

    func fetchAll() -> [Artwork] {
        // Directory enumeration + deserialization arrives with serialization.
        []
    }

    func fetch(id: UUID) -> Artwork? {
        let url = storageLocation.packageURL(forArtworkID: id)
        return try? reader.read(from: url).artwork
    }

    func create(_ artwork: Artwork) {
        let url = storageLocation.packageURL(forArtworkID: artwork.id)
        let package = ArtworkPackage(artwork: artwork)
        try? writer.write(package, to: url)
    }

    func update(_ artwork: Artwork) {
        let url = storageLocation.packageURL(forArtworkID: artwork.id)
        let package = ArtworkPackage(artwork: artwork)
        try? writer.write(package, to: url)
    }

    func delete(id: UUID) {
        // Package removal arrives with a real writer / file-management sprint.
    }
}
