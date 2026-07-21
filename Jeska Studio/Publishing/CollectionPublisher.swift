//
//  CollectionPublisher.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Orchestrates publishing a Studio Collection toward a player-facing `.jeska`
/// package.
///
/// Depends only on `CollectionRepository` and `ArtworkRepository`. Validates
/// completeness and membership, builds a `CollectionPublishPlan`, then stops
/// before serialization — Export and the existing `.jeska` format are untouched.
///
/// Intended flow:
/// 1. Load collection
/// 2. Validate completeness and resolve artworks
/// 3. Build publish plan
/// 4. (Future) Serialize collection `.jeska` via Export packaging units
/// 5. (Future) Return `CollectionPublishResult` with package URL / status updates
struct CollectionPublisher {
    private let collectionRepository: CollectionRepository
    private let artworkRepository: ArtworkRepository

    init(
        collectionRepository: CollectionRepository,
        artworkRepository: ArtworkRepository
    ) {
        self.collectionRepository = collectionRepository
        self.artworkRepository = artworkRepository
    }

    /// Validates the collection and returns an orchestration plan.
    func plan(context: CollectionPublishContext) throws -> CollectionPublishPlan {
        let collection = try loadCollection(id: context.collectionID)
        try validateCompleteness(collection)
        let artworkIDs = try resolveArtworkIDs(for: collection)
        try validateCoverArtwork(collection)
        return CollectionPublishPlan(collection: collection, artworkIDs: artworkIDs)
    }

    /// Runs the publish orchestration.
    ///
    /// Performs validation and planning, then throws `.notImplemented` until a
    /// later sprint adds `.jeska` serialization.
    func publish(context: CollectionPublishContext) throws -> CollectionPublishResult {
        _ = try plan(context: context)
        throw CollectionPublisherError.notImplemented
    }
}

// MARK: - Validation

private extension CollectionPublisher {
    func loadCollection(id: UUID) throws -> Collection {
        guard let collection = try collectionRepository.fetch(id: id) else {
            throw CollectionPublisherError.collectionNotFound(id)
        }
        return collection
    }

    func validateCompleteness(_ collection: Collection) throws {
        let expected = Collection.completeArtworkCount
        let actual = collection.artworkCount
        guard collection.isComplete else {
            throw CollectionPublisherError.collectionIncomplete(
                expected: expected,
                actual: actual
            )
        }
    }

    func resolveArtworkIDs(for collection: Collection) throws -> [UUID] {
        let orderedReferences = collection.artworkReferences.sorted {
            $0.sortOrder < $1.sortOrder
        }
        var artworkIDs: [UUID] = []
        artworkIDs.reserveCapacity(orderedReferences.count)

        for reference in orderedReferences {
            guard try artworkRepository.fetch(id: reference.artworkID) != nil else {
                throw CollectionPublisherError.artworkMissing(reference.artworkID)
            }
            artworkIDs.append(reference.artworkID)
        }
        return artworkIDs
    }

    func validateCoverArtwork(_ collection: Collection) throws {
        guard let coverID = collection.coverArtworkID else { return }
        let memberIDs = Set(collection.artworkReferences.map(\.artworkID))
        guard memberIDs.contains(coverID) else {
            throw CollectionPublisherError.invalidCoverArtwork(coverID)
        }
    }
}
