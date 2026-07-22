//
//  CollectionPublisher.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Assembles a Studio Collection into a runtime `.jeska` package.
///
/// Flow:
/// 1. Load collection
/// 2. Validate collection
/// 3. Load referenced artworks
/// 4. Load + validate runtime assets from each `.artwork` package
/// 5. Build `CollectionPublishPlan`
/// 6. Copy assets into the published package
/// 7. Return `CollectionPublishResult`
///
/// Does not regenerate painting assets. Generation remains responsible for
/// creating runtime files; repositories load them; this publisher only validates
/// and assembles.
struct CollectionPublisher {
    private let collectionRepository: CollectionRepository
    private let artworkRepository: ArtworkRepository
    private let packageWriter: CollectionJeskaPackageWriter

    init(
        collectionRepository: CollectionRepository,
        artworkRepository: ArtworkRepository,
        packageWriter: CollectionJeskaPackageWriter = CollectionJeskaPackageWriter()
    ) {
        self.collectionRepository = collectionRepository
        self.artworkRepository = artworkRepository
        self.packageWriter = packageWriter
    }

    /// Validates the collection and returns an orchestration plan.
    func plan(context: CollectionPublishContext) throws -> CollectionPublishPlan {
        let collection = try loadCollection(id: context.collectionID)
        try validateCollection(collection)
        let payloads = try loadArtworkPayloads(for: collection)
        return CollectionPublishPlan(collection: collection, payloads: payloads)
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

    func loadArtworkPayloads(for collection: Collection) throws -> [CollectionPublishArtworkPayload] {
        let orderedReferences = collection.artworkReferences.sorted {
            $0.sortOrder < $1.sortOrder
        }

        var payloads: [CollectionPublishArtworkPayload] = []
        payloads.reserveCapacity(orderedReferences.count)

        for reference in orderedReferences {
            let artwork = try loadArtwork(id: reference.artworkID)
            let runtimeAssets = try loadRequiredRuntimeAssets(for: artwork.id)
            payloads.append(
                CollectionPublishArtworkPayload(
                    artwork: artwork,
                    runtimeAssets: runtimeAssets
                )
            )
        }

        return payloads
    }

    func loadArtwork(id: UUID) throws -> Artwork {
        let artwork: Artwork?
        do {
            artwork = try artworkRepository.fetch(id: id)
        } catch {
            throw CollectionPublisherError.artworkNotFound(id)
        }
        guard let artwork else {
            throw CollectionPublisherError.artworkNotFound(id)
        }
        return artwork
    }

    func loadRequiredRuntimeAssets(for artworkID: UUID) throws -> ArtworkRuntimeAssets {
        let assets: ArtworkRuntimeAssets?
        do {
            assets = try artworkRepository.loadRuntimeAssets(for: artworkID)
        } catch let error as CollectionPublisherError {
            throw error
        } catch {
            throw CollectionPublisherError.missingRuntimeAssets(artworkID)
        }

        guard let assets else {
            throw CollectionPublisherError.missingRuntimeAssets(artworkID)
        }

        // Explicit presence checks — never regenerate missing files.
        guard !assets.previewData.isEmpty,
              !assets.lineArtData.isEmpty,
              !assets.paletteData.isEmpty,
              !assets.geometryData.isEmpty
        else {
            throw CollectionPublisherError.missingRuntimeAssets(artworkID)
        }

        return assets
    }
}
