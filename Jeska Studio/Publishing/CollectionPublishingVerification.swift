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
/// Create Artwork → persist runtime assets → Create Collection → persist →
/// Publish → verify runtime `.jeska` directory structure.
enum CollectionPublishingVerification {
    static func run() throws {
        try verifyPublishPipeline()
        try verifyMissingRuntimeAssetsFail()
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
        try artworkRepository.saveRuntimeAssets(
            makeValidRuntimeAssets(),
            for: artwork.id
        )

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
                destinationPackageURL: publishRoot.appendingPathComponent(
                    CollectionJeskaPackageWriter.packageDirectoryName(for: collection),
                    isDirectory: true
                )
            )
        )

        try verifyPackageStructure(
            packageURL: result.packageURL,
            collection: collection,
            artworkID: artwork.id
        )
    }

    private static func verifyMissingRuntimeAssetsFail() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "jeska-publish-missing-runtime-\(UUID().uuidString)",
                isDirectory: true
            )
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
            name: "Unpublished Draft",
            status: .draft
        )
        try artworkRepository.create(artwork)

        let collection = Collection(
            id: UUID(),
            title: "Incomplete Collection",
            coverArtworkID: artwork.id,
            artworkReferences: [
                ArtworkReference(
                    artworkID: artwork.id,
                    displayName: artwork.name,
                    sortOrder: 0
                ),
            ]
        )
        try collectionRepository.create(collection)

        let publisher = CollectionPublisher(
            collectionRepository: collectionRepository,
            artworkRepository: artworkRepository
        )

        do {
            _ = try publisher.publish(
                context: CollectionPublishContext(
                    collectionID: collection.id,
                    destinationPackageURL: publishRoot.appendingPathComponent(
                        "Missing Runtime.jeska",
                        isDirectory: true
                    )
                )
            )
            throw VerificationError.expectedMissingRuntimeFailure
        } catch CollectionPublisherError.missingRuntimeAssets(let id) {
            guard id == artwork.id else {
                throw VerificationError.expectedMissingRuntimeFailure
            }
        }
    }

    private static func verifyPackageStructure(
        packageURL: URL,
        collection: Collection,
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

        let manifestURL = packageURL.appendingPathComponent(
            PublishedJeskaPackageLayout.manifestFileName
        )
        let collectionURL = packageURL.appendingPathComponent(
            PublishedJeskaPackageLayout.collectionFileName
        )
        let artworkFolder = packageURL
            .appendingPathComponent(
                PublishedJeskaPackageLayout.artworksDirectoryName,
                isDirectory: true
            )
            .appendingPathComponent(artworkID.uuidString, isDirectory: true)

        let requiredArtworkFiles = [
            PublishedJeskaPackageLayout.metadataFileName,
            PublishedJeskaPackageLayout.previewFileName,
            PublishedJeskaPackageLayout.lineArtFileName,
            PublishedJeskaPackageLayout.paletteFileName,
            PublishedJeskaPackageLayout.geometryFileName,
        ]

        guard fileManager.fileExists(atPath: manifestURL.path),
              fileManager.fileExists(atPath: collectionURL.path)
        else {
            throw VerificationError.structureMismatch
        }

        for fileName in requiredArtworkFiles {
            let url = artworkFolder.appendingPathComponent(fileName)
            guard fileManager.fileExists(atPath: url.path) else {
                throw VerificationError.structureMismatch
            }
        }

        // Studio-only payloads must not appear in the published package.
        let nestedPackageJSON = artworkFolder.appendingPathComponent(
            ArtworkPackage.packageJSONFileName
        )
        guard !fileManager.fileExists(atPath: nestedPackageJSON.path) else {
            throw VerificationError.studioPayloadPresent
        }

        let metadataData = try Data(
            contentsOf: artworkFolder.appendingPathComponent(
                PublishedJeskaPackageLayout.metadataFileName
            )
        )
        let metadata = try JSONDecoder().decode(JeskaArtworkMetadata.self, from: metadataData)
        guard metadata.title == "Lion",
              metadata.collection == collection.title,
              metadata.colourCount == 1,
              metadata.regionCount == 1
        else {
            throw VerificationError.metadataMismatch
        }

        let manifestData = try Data(contentsOf: manifestURL)
        let manifest = try JSONDecoder().decode(PublishedJeskaManifest.self, from: manifestData)
        guard manifest.packageIdentifier == collection.id.uuidString,
              manifest.formatVersion == PublishedJeskaManifest.currentFormatVersion,
              manifest.title == collection.title,
              manifest.coverArtworkID == artworkID,
              manifest.artworkIDs == [artworkID]
        else {
            throw VerificationError.manifestMismatch
        }
    }

    /// Minimal valid palette + JSKG v2 header (regionCount = 1) for publish tests.
    private static func makeValidRuntimeAssets() -> ArtworkRuntimeAssets {
        let paletteJSON = """
        {
          "colours" : [
            {
              "blue" : 40,
              "displayNumber" : 1,
              "green" : 80,
              "id" : "paint-1",
              "red" : 200
            }
          ]
        }
        """

        var geometry = Data()
        geometry.append(GeometryBinaryEncoder.magic)
        appendUInt32(GeometryBinaryEncoder.formatVersion, to: &geometry) // version
        appendUInt32(1, to: &geometry) // width
        appendUInt32(1, to: &geometry) // height
        appendUInt32(1, to: &geometry) // regionCount

        return ArtworkRuntimeAssets(
            previewData: Data([0x89, 0x50, 0x4E, 0x47]),
            lineArtData: Data([0x89, 0x50, 0x4E, 0x47, 0x0A]),
            paletteData: Data(paletteJSON.utf8),
            geometryData: geometry
        )
    }

    private static func appendUInt32(_ value: UInt32, to data: inout Data) {
        var littleEndian = value.littleEndian
        withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
    }

    private enum VerificationError: Error {
        case packageMissing
        case structureMismatch
        case studioPayloadPresent
        case metadataMismatch
        case manifestMismatch
        case expectedMissingRuntimeFailure
    }
}

#endif
