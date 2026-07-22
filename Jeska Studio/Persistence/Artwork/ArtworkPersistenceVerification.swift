//
//  ArtworkPersistenceVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

#if DEBUG

/// Basic round-trip checks for Studio `.artwork` package persistence.
enum ArtworkPersistenceVerification {
    static func run() throws {
        try verifyRoundTrip()
        try verifyRuntimeAssetsRoundTrip()
        try verifyMissingRuntimeAssetsAreOptional()
        print("ArtworkPersistenceVerification: all checks passed.")
    }

    private static func verifyRoundTrip() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("jeska-artwork-persistence-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let repository = FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: root)
        )

        let original = Artwork(
            id: UUID(),
            name: "Round Trip Artwork",
            createdDate: Date(timeIntervalSince1970: 1_700_000_000),
            modifiedDate: Date(timeIntervalSince1970: 1_700_000_100),
            asset: ArtworkAsset(
                originalFilename: "safari.png",
                sourceImageIdentifier: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")
            ),
            metadata: ArtworkMetadata(
                author: "Jeska Studio",
                notes: "Persistence verification",
                tags: ["test", "round-trip"],
                version: "1.0"
            ),
            status: .generated
        )

        try repository.create(original)

        guard let loaded = try repository.fetch(id: original.id) else {
            throw VerificationError.roundTripFetchFailed
        }

        guard loaded == original else {
            throw VerificationError.roundTripMismatch
        }

        let all = try repository.fetchAll()
        guard all.count == 1, all[0] == original else {
            throw VerificationError.roundTripFetchAllFailed
        }
    }

    private static func verifyRuntimeAssetsRoundTrip() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "jeska-artwork-runtime-\(UUID().uuidString)",
                isDirectory: true
            )
        defer { try? FileManager.default.removeItem(at: root) }

        let repository = FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: root)
        )

        let artwork = Artwork(
            id: UUID(),
            name: "Runtime Assets Artwork",
            status: .generated
        )
        try repository.create(artwork)

        let assets = ArtworkRuntimeAssets(
            previewData: Data([0x89, 0x50, 0x4E, 0x47]),
            lineArtData: Data([0x89, 0x50, 0x4E, 0x47, 0x0A]),
            paletteData: Data(#"{"colours":[]}"#.utf8),
            geometryData: Data("JSKG".utf8)
        )
        try repository.saveRuntimeAssets(assets, for: artwork.id)

        guard let loaded = try repository.loadRuntimeAssets(for: artwork.id) else {
            throw VerificationError.runtimeAssetsMissing
        }
        guard loaded == assets else {
            throw VerificationError.runtimeAssetsMismatch
        }

        // Metadata-only update must not wipe runtime sidecars.
        var updated = artwork
        updated.name = "Runtime Assets Artwork Updated"
        try repository.update(updated)

        guard let stillPresent = try repository.loadRuntimeAssets(for: artwork.id),
              stillPresent == assets
        else {
            throw VerificationError.runtimeAssetsWipedByUpdate
        }
    }

    private static func verifyMissingRuntimeAssetsAreOptional() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "jeska-artwork-runtime-missing-\(UUID().uuidString)",
                isDirectory: true
            )
        defer { try? FileManager.default.removeItem(at: root) }

        let repository = FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: root)
        )

        let artwork = Artwork(
            id: UUID(),
            name: "Legacy Package",
            status: .draft
        )
        try repository.create(artwork)

        guard try repository.loadRuntimeAssets(for: artwork.id) == nil else {
            throw VerificationError.missingRuntimeAssetsExpectedNil
        }

        guard try repository.fetch(id: artwork.id) != nil else {
            throw VerificationError.roundTripFetchFailed
        }
    }

    private enum VerificationError: Error {
        case roundTripFetchFailed
        case roundTripMismatch
        case roundTripFetchAllFailed
        case runtimeAssetsMissing
        case runtimeAssetsMismatch
        case runtimeAssetsWipedByUpdate
        case missingRuntimeAssetsExpectedNil
    }
}

#endif
