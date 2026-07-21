//
//  CollectionPublishingVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

#if DEBUG

/// DEBUG verification for the Collection → `.jeska` publishing pipeline.
///
/// Create Artwork → persist → Create Collection → persist → Publish →
/// verify `.jeska` directory structure.
enum CollectionPublishingVerification {
    static func run() throws {
        try verifyPublishPipeline()
        print("CollectionPublishingVerification: all checks passed.")
    }

    private static func verifyPublishPipeline() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("jeska-publish-verification-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let artworkRoot = root.appendingPathComponent("artworks", isDirectory: true)
        let collectionRoot = root.appendingPathComponent("collections", isDirectory: true)
        let publishRoot = root.appendingPathComponent("published", isDirectory: true)
        try FileManager.default.createDirectory(at: publishRoot, withIntermediateDirectories: true)

        let artworkRepository = FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: artworkRoot)
        )
        let collectionRepository = FileCollectionRepository(
            storageLocation: FileCollectionStorageLocation(rootURL: collectionRoot)
        )

        let artwork = Artwork(
            id: UUID(),
            name: "Lion",
            createdDate: Date(timeIntervalSince1970: 1_700_000_000),
            modifiedDate: Date(timeIntervalSince1970: 1_700_000_100),
            metadata: ArtworkMetadata(author: "Jeska Studio", tags: ["verify"]),
            status: .generated
        )
        try artworkRepository.create(artwork)

        let collection = Collection(
            id: UUID(),
            title: "Safari Animals",
            subtitle: "Verification",
            coverArtworkID: artwork.id,
            artworkReferences: [
                ArtworkReference(
                    artworkID: artwork.id,
                    displayName: artwork.name,
                    sortOrder: 0
                ),
            ],
            metadata: CollectionMetadata(author: "Jeska Studio", difficulty: .classic),
            createdDate: Date(timeIntervalSince1970: 1_700_000_000),
            modifiedDate: Date(timeIntervalSince1970: 1_700_000_200)
        )
        try collectionRepository.create(collection)

        let publisher = CollectionPublisher(
            collectionRepository: collectionRepository,
            artworkRepository: artworkRepository
        )
        let result = try publisher.publish(
            context: CollectionPublishContext(
                collectionID: collection.id,
                destinationDirectoryURL: publishRoot
            )
        )

        try verifyPackageStructure(
            packageURL: result.packageURL,
            collectionID: collection.id,
            artworkID: artwork.id
        )
    }

    private static func verifyPackageStructure(
        packageURL: URL,
        collectionID: UUID,
        artworkID: UUID
    ) throws {
        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false

        guard packageURL.pathExtension == "jeska",
              fileManager.fileExists(atPath: packageURL.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            throw VerificationError.packageMissing
        }

        let manifestURL = packageURL.appendingPathComponent("manifest.json")
        let collectionURL = packageURL.appendingPathComponent("collection.json")
        let artworkPackageURL = packageURL
            .appendingPathComponent("artwork", isDirectory: true)
            .appendingPathComponent(artworkID.uuidString, isDirectory: true)
            .appendingPathComponent("package.json")

        guard fileManager.fileExists(atPath: manifestURL.path),
              fileManager.fileExists(atPath: collectionURL.path),
              fileManager.fileExists(atPath: artworkPackageURL.path)
        else {
            throw VerificationError.structureMismatch
        }

        // Nested artwork payload must decode as an ArtworkPackage.
        let artworkData = try Data(contentsOf: artworkPackageURL)
        let nestedPackage = try ArtworkPackageJSONCoding.decode(artworkData)
        guard nestedPackage.artwork.id == artworkID else {
            throw VerificationError.nestedArtworkMismatch
        }

        let manifestData = try Data(contentsOf: manifestURL)
        let manifest = try JSONDecoder().decode(PublishedJeskaManifest.self, from: manifestData)
        guard manifest.packageIdentifier == collectionID.uuidString,
              manifest.formatVersion == PublishedJeskaManifest.currentFormatVersion
        else {
            throw VerificationError.manifestMismatch
        }
    }

    private enum VerificationError: Error {
        case packageMissing
        case structureMismatch
        case nestedArtworkMismatch
        case manifestMismatch
    }
}

#endif
