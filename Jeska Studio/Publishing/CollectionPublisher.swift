//
//  CollectionPublisher.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Orchestrates publishing a Studio Collection into a `.jeska` package.
///
/// Flow:
/// 1. Load collection
/// 2. Validate collection
/// 3. Load referenced artworks
/// 4. Build `CollectionPublishPlan`
/// 5. Write `.jeska` package
/// 6. Return `CollectionPublishResult`
///
/// Depends on repository ports and reuses `ArtworkPackageWriter` for nested
/// artwork payloads. Does not modify Export or Generation.
struct CollectionPublisher {
    private let collectionRepository: CollectionRepository
    private let artworkRepository: ArtworkRepository
    private let packageWriter: CollectionJeskaPackageWriter

    init(
        collectionRepository: CollectionRepository,
        artworkRepository: ArtworkRepository,
        artworkPackageWriter: ArtworkPackageWriter = FileArtworkPackageWriter()
    ) {
        self.collectionRepository = collectionRepository
        self.artworkRepository = artworkRepository
        self.packageWriter = CollectionJeskaPackageWriter(
            artworkPackageWriter: artworkPackageWriter
        )
    }

    /// Validates the collection and returns an orchestration plan.
    func plan(context: CollectionPublishContext) throws -> CollectionPublishPlan {
        let collection = try loadCollection(id: context.collectionID)
        try validateCollection(collection)
        let artworks = try loadReferencedArtworks(for: collection)
        return CollectionPublishPlan(collection: collection, artworks: artworks)
    }

    /// Publishes the collection to a `.jeska` package under the context destination.
    func publish(context: CollectionPublishContext) throws -> CollectionPublishResult {
        let publishPlan = try plan(context: context)
        let packageURL = try packageWriter.write(
            plan: publishPlan,
            toDestinationDirectory: context.destinationDirectoryURL
        )
        return CollectionPublishResult(
            collectionID: publishPlan.collection.id,
            publishedArtworkIDs: publishPlan.artworkIDs,
            packageURL: packageURL
        )
    }
}

// MARK: - Load & validate

private extension CollectionPublisher {
    func loadCollection(id: UUID) throws -> Collection {
        do {
            guard let collection = try collectionRepository.fetch(id: id) else {
                throw CollectionPublisherError.collectionNotFound(id)
            }
            return collection
        } catch let error as CollectionPublisherError {
            throw error
        } catch {
            throw CollectionPublisherError.collectionNotFound(id)
        }
    }

    func validateCollection(_ collection: Collection) throws {
        let trimmedTitle = collection.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            throw CollectionPublisherError.invalidCollection
        }

        guard !collection.artworkReferences.isEmpty else {
            throw CollectionPublisherError.invalidCollection
        }

        if let coverID = collection.coverArtworkID {
            let memberIDs = Set(collection.artworkReferences.map(\.artworkID))
            guard memberIDs.contains(coverID) else {
                throw CollectionPublisherError.invalidCollection
            }
        }
    }

    func loadReferencedArtworks(for collection: Collection) throws -> [Artwork] {
        let orderedReferences = collection.artworkReferences.sorted {
            $0.sortOrder < $1.sortOrder
        }

        var artworks: [Artwork] = []
        artworks.reserveCapacity(orderedReferences.count)

        for reference in orderedReferences {
            let artwork: Artwork?
            do {
                artwork = try artworkRepository.fetch(id: reference.artworkID)
            } catch {
                throw CollectionPublisherError.artworkNotFound(reference.artworkID)
            }
            guard let artwork else {
                throw CollectionPublisherError.artworkNotFound(reference.artworkID)
            }
            artworks.append(artwork)
        }

        return artworks
    }
}
