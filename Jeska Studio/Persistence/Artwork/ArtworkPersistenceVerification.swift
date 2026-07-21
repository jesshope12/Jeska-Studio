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

    private enum VerificationError: Error {
        case roundTripFetchFailed
        case roundTripMismatch
        case roundTripFetchAllFailed
    }
}

#endif
