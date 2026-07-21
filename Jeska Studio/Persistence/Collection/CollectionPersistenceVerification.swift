//
//  CollectionPersistenceVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

#if DEBUG

/// Basic round-trip checks for Studio `.collection` package persistence.
enum CollectionPersistenceVerification {
    static func run() throws {
        try verifyRoundTrip()
        print("CollectionPersistenceVerification: all checks passed.")
    }

    private static func verifyRoundTrip() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("jeska-collection-persistence-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let repository = FileCollectionRepository(
            storageLocation: FileCollectionStorageLocation(rootURL: root)
        )

        let artworkID = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
        let reference = ArtworkReference(
            id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!,
            artworkID: artworkID,
            displayName: "Lion",
            sortOrder: 0
        )

        let original = Collection(
            id: UUID(),
            title: "Safari Animals",
            subtitle: "African wildlife",
            description: "A starter collection",
            coverArtworkID: artworkID,
            artworkReferences: [reference],
            metadata: CollectionMetadata(
                author: "Jeska Studio",
                theme: "safari",
                difficulty: .classic,
                tags: ["test", "round-trip"],
                version: "1.0"
            ),
            createdDate: Date(timeIntervalSince1970: 1_700_000_000),
            modifiedDate: Date(timeIntervalSince1970: 1_700_000_100)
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
