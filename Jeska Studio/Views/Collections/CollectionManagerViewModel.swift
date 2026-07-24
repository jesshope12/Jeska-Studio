//
//  CollectionManagerViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation
import Observation
import AppKit

/// Slot in the fixed 2×2 collection grid.
struct CollectionArtworkSlot: Identifiable, Hashable {
    /// Position 1…4.
    let position: Int
    var reference: ArtworkReference?
    var artwork: Artwork?

    var id: Int { position }

    var isEmpty: Bool { reference == nil }

    var artworkID: UUID? { reference?.artworkID ?? artwork?.id }
}

/// Drives the Collection Manager from repositories and CollectionPublisher.
@Observable
@MainActor
final class CollectionManagerViewModel {
    private(set) var collections: [Collection] = []
    private(set) var memberArtworks: [UUID: Artwork] = [:]
    private(set) var eligibleArtworksForAdd: [Artwork] = []
    private(set) var isLoading = false
    private(set) var loadErrorMessage: String?
    private(set) var actionErrorMessage: String?
    private(set) var lastPublishResult: CollectionPublishResult?
    /// Relative path shown after a successful user-facing publish.
    private(set) var publishSuccessLocationLabel: String?
    var isShowingPublishSuccess = false

    var selectedCollectionID: UUID?
    var selectedSlotPosition: Int?
    var sidebarFilter: CollectionSidebarFilter = .all
    var searchText = ""

    var isShowingNewCollectionSheet = false
    var isShowingAddArtworkSheet = false
    var isShowingPublishSheet = false
    var isShowingDeleteConfirmation = false
    var isRenamingInline = false
    var newCollectionTitle = ""
    var renameCollectionTitle = ""
    var addArtworkTargetPosition: Int?
    var generatorSession: ArtworkGeneratorSession?

    private let collectionRepository: any CollectionRepository
    private let artworkRepository: any ArtworkRepository
    private let imageImportService = ImageImportService()
    private let publisher: CollectionPublisher
    private let publishedRegistry: PublishedCollectionRegistry

    // MARK: - Derived

    var selectedCollection: Collection? {
        guard let selectedCollectionID else { return nil }
        return collections.first { $0.id == selectedCollectionID }
    }

    var filteredCollections: [Collection] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return collections.filter { collection in
            matchesFilter(collection) && matchesSearch(collection, query: query)
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var slots: [CollectionArtworkSlot] {
        guard let collection = selectedCollection else { return [] }
        let ordered = collection.artworkReferences.sorted { $0.sortOrder < $1.sortOrder }
        return (0..<Collection.completeArtworkCount).map { index in
            let reference = index < ordered.count ? ordered[index] : nil
            let artwork = reference.flatMap { memberArtworks[$0.artworkID] }
            return CollectionArtworkSlot(
                position: index + 1,
                reference: reference,
                artwork: artwork
            )
        }
    }

    var progressLabel: String {
        let count = selectedCollection?.artworkCount ?? 0
        return "\(count) / \(Collection.completeArtworkCount)"
    }

    var publishingStatusLabel: String {
        guard let collection = selectedCollection else { return "—" }
        if publishedRegistry.isPublished(collection.id) {
            return "Published"
        }
        if canPublish {
            return "Ready to publish"
        }
        return "Draft"
    }

    var canPublish: Bool {
        guard let collection = selectedCollection else { return false }
        guard collection.artworkCount == Collection.completeArtworkCount else { return false }
        let artworks = collection.artworkReferences.compactMap { memberArtworks[$0.artworkID] }
        guard artworks.count == Collection.completeArtworkCount else { return false }
        return artworks.allSatisfy(Self.isPublishReady(_:))
    }

    var coverArtwork: Artwork? {
        guard let collection = selectedCollection else { return nil }
        if let coverID = collection.coverArtworkID {
            return memberArtworks[coverID]
        }
        return slots.first(where: { !$0.isEmpty })?.artwork
    }

    var selectedSlot: CollectionArtworkSlot? {
        guard let selectedSlotPosition else { return nil }
        return slots.first { $0.position == selectedSlotPosition }
    }

    // MARK: - Init

    init(
        collectionRepository: (any CollectionRepository)? = nil,
        artworkRepository: (any ArtworkRepository)? = nil,
        publishedRegistry: PublishedCollectionRegistry = .shared
    ) {
        let collections = collectionRepository ?? StudioRepositories.makeCollectionRepository()
        let artworks = artworkRepository ?? StudioRepositories.makeArtworkRepository()
        self.collectionRepository = collections
        self.artworkRepository = artworks
        self.publisher = CollectionPublisher(
            collectionRepository: collections,
            artworkRepository: artworks
        )
        self.publishedRegistry = publishedRegistry
    }

    // MARK: - Loading

    func loadCollections() {
        isLoading = true
        loadErrorMessage = nil
        defer { isLoading = false }

        do {
            collections = try collectionRepository.fetchAll()
            if let selectedCollectionID,
               !collections.contains(where: { $0.id == selectedCollectionID }) {
                self.selectedCollectionID = nil
                selectedSlotPosition = nil
                memberArtworks = [:]
            } else if selectedCollectionID != nil {
                try reloadMemberArtworks()
            }
        } catch {
            collections = []
            memberArtworks = [:]
            loadErrorMessage = error.localizedDescription
        }
    }

    func selectCollection(_ collection: Collection?) {
        selectedCollectionID = collection?.id
        selectedSlotPosition = nil
        do {
            try reloadMemberArtworks()
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func selectSlot(_ slot: CollectionArtworkSlot) {
        selectedSlotPosition = slot.position
    }

    func dismissActionError() {
        actionErrorMessage = nil
    }

    // MARK: - Create / Rename

    func beginNewCollection() {
        newCollectionTitle = "Untitled Collection"
        isShowingNewCollectionSheet = true
    }

    func createCollection() {
        let title = newCollectionTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else {
            actionErrorMessage = "Enter a collection title."
            return
        }

        let collection = Collection(title: title)
        do {
            try collectionRepository.create(collection)
            isShowingNewCollectionSheet = false
            newCollectionTitle = ""
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id } ?? collection)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func beginRename() {
        guard let collection = selectedCollection else { return }
        renameCollectionTitle = collection.title
        isRenamingInline = true
    }

    func cancelRename() {
        renameCollectionTitle = selectedCollection?.title ?? ""
        isRenamingInline = false
    }

    func commitRename() {
        guard var collection = selectedCollection else {
            isRenamingInline = false
            return
        }
        let title = renameCollectionTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else {
            renameCollectionTitle = collection.title
            isRenamingInline = false
            return
        }
        guard title != collection.title else {
            isRenamingInline = false
            return
        }

        collection.title = title
        collection.modifiedDate = Date()
        do {
            try collectionRepository.update(collection)
            isRenamingInline = false
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
        } catch {
            renameCollectionTitle = selectedCollection?.title ?? ""
            isRenamingInline = false
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Delete collection

    func requestDelete() {
        guard selectedCollection != nil else { return }
        isShowingDeleteConfirmation = true
    }

    func confirmDelete() {
        guard let collection = selectedCollection else { return }
        actionErrorMessage = nil
        isShowingDeleteConfirmation = false

        do {
            try collectionRepository.delete(id: collection.id)
            selectedCollectionID = nil
            selectedSlotPosition = nil
            memberArtworks = [:]
            isRenamingInline = false
            loadCollections()
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Artwork placement

    func beginAddArtwork(at position: Int) {
        guard let collection = selectedCollection else { return }
        guard collection.artworkCount < Collection.completeArtworkCount else {
            actionErrorMessage = "This collection already has \(Collection.completeArtworkCount) artworks."
            return
        }

        addArtworkTargetPosition = position
        do {
            let memberIDs = Set(collection.artworkReferences.map(\.artworkID))
            eligibleArtworksForAdd = try artworkRepository.fetchAll()
                .filter { !memberIDs.contains($0.id) }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            isShowingAddArtworkSheet = true
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func addArtwork(_ artwork: Artwork) {
        guard var collection = selectedCollection else { return }
        actionErrorMessage = nil

        var mutableArtwork = artwork
        collection.assignArtwork(&mutableArtwork)
        collection.modifiedDate = Date()
        if collection.coverArtworkID == nil {
            collection.coverArtworkID = mutableArtwork.id
        }

        // Keep sort orders contiguous after append (assignArtwork already sets next index).
        normalizeSortOrders(&collection)

        do {
            try collectionRepository.update(collection)
            try artworkRepository.update(mutableArtwork)
            isShowingAddArtworkSheet = false
            addArtworkTargetPosition = nil
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Remove artwork

    /// Removes an artwork reference from the selected collection without deleting the artwork package.
    func removeArtwork(artworkID: UUID) {
        guard var collection = selectedCollection else { return }
        actionErrorMessage = nil

        guard collection.artworkReferences.contains(where: { $0.artworkID == artworkID }) else {
            return
        }

        collection.artworkReferences.removeAll { $0.artworkID == artworkID }
        normalizeSortOrders(&collection)
        if collection.coverArtworkID == artworkID {
            collection.coverArtworkID = collection.artworkReferences.first?.artworkID
        }
        collection.modifiedDate = Date()

        do {
            try collectionRepository.update(collection)

            if var artwork = try artworkRepository.fetch(id: artworkID) {
                if artwork.status == .assignedToCollection {
                    artwork.status = .generated
                    artwork.modifiedDate = Date()
                    try artworkRepository.update(artwork)
                }
            }

            if selectedSlot?.artworkID == artworkID {
                selectedSlotPosition = nil
            }

            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Reorder

    func reorderArtwork(draggingArtworkID: UUID, ontoPosition: Int) {
        guard var collection = selectedCollection else { return }
        var ordered = collection.artworkReferences.sorted { $0.sortOrder < $1.sortOrder }
        guard let fromIndex = ordered.firstIndex(where: { $0.artworkID == draggingArtworkID }) else {
            return
        }

        let targetIndex = min(max(ontoPosition - 1, 0), max(ordered.count - 1, 0))
        guard fromIndex != targetIndex else { return }

        let item = ordered.remove(at: fromIndex)
        ordered.insert(item, at: targetIndex)
        for index in ordered.indices {
            ordered[index].sortOrder = index
        }
        collection.artworkReferences = ordered
        collection.modifiedDate = Date()

        do {
            try collectionRepository.update(collection)
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
            selectedSlotPosition = targetIndex + 1
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Cover

    func setCover(artworkID: UUID) {
        guard var collection = selectedCollection else { return }
        guard collection.artworkReferences.contains(where: { $0.artworkID == artworkID }) else {
            return
        }

        collection.coverArtworkID = artworkID
        collection.modifiedDate = Date()
        do {
            try collectionRepository.update(collection)
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Open artwork workspace

    /// Opens the generator workspace for a collection member artwork.
    func openArtworkWorkspace(for artworkID: UUID) {
        actionErrorMessage = nil

        do {
            guard let artwork = try artworkRepository.fetch(id: artworkID) else {
                actionErrorMessage = "The selected artwork could not be found."
                return
            }
            guard let sourceURL = try artworkRepository.sourceImageURL(for: artworkID) else {
                actionErrorMessage = "This artwork has no source image to open."
                return
            }

            let loaded = try imageImportService.importImage(from: sourceURL)
            let imported = ImportedImage(
                id: artwork.asset?.sourceImageIdentifier ?? artwork.id,
                cgImage: loaded.cgImage,
                sourceURL: sourceURL
            )
            generatorSession = ArtworkGeneratorSession(
                artwork: artwork,
                importedImage: imported
            )
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func dismissGenerator() {
        generatorSession = nil
    }

    func completeArtworkWorkspace(with artwork: Artwork) {
        actionErrorMessage = nil
        // Artwork package already persisted by GeneratorViewModel.
        generatorSession = nil
        loadCollections()
        if let selectedCollectionID {
            selectCollection(collections.first { $0.id == selectedCollectionID })
        }
    }

    // MARK: - Publish

    func beginPublish() {
        guard canPublish else { return }
        isShowingPublishSheet = true
    }

    func confirmPublish() {
        guard let collection = selectedCollection, canPublish else { return }
        actionErrorMessage = nil
        isShowingPublishSheet = false

        switch CollectionPublishDestinationPicker.choosePackageURL(
            collectionTitle: collection.title
        ) {
        case .cancelled:
            return
        case .selected(let packageURL):
            publish(collection: collection, to: packageURL)
        }
    }

    func revealLastPublishedPackageInFinder() {
        guard let packageURL = lastPublishResult?.packageURL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([packageURL])
    }

    func dismissPublishSuccess() {
        isShowingPublishSuccess = false
        publishSuccessLocationLabel = nil
    }

    // MARK: - Private

    private func publish(collection: Collection, to packageURL: URL) {
        let accessed = packageURL.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                packageURL.stopAccessingSecurityScopedResource()
            }
        }

        // Also scope the parent directory when overwriting / creating inside it.
        let directoryURL = packageURL.deletingLastPathComponent()
        let directoryAccessed = directoryURL.startAccessingSecurityScopedResource()
        defer {
            if directoryAccessed {
                directoryURL.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let result = try publisher.publish(
                context: CollectionPublishContext(
                    collectionID: collection.id,
                    destinationPackageURL: packageURL
                )
            )
            JeskaExportLocation.rememberDirectory(containingPackageAt: result.packageURL)
            publishedRegistry.markPublished(collection.id)
            lastPublishResult = result
            publishSuccessLocationLabel = JeskaExportLocation.displayPath(
                for: result.packageURL
            )
            isShowingPublishSuccess = true
            loadCollections()
            selectCollection(collections.first { $0.id == collection.id })
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    private func reloadMemberArtworks() throws {
        guard let collection = selectedCollection else {
            memberArtworks = [:]
            return
        }

        var map: [UUID: Artwork] = [:]
        for reference in collection.artworkReferences {
            if let artwork = try artworkRepository.fetch(id: reference.artworkID) {
                map[reference.artworkID] = artwork
            }
        }
        memberArtworks = map
    }

    private func matchesFilter(_ collection: Collection) -> Bool {
        let isPublished = publishedRegistry.isPublished(collection.id)
        switch sidebarFilter {
        case .all:
            return true
        case .drafts:
            return !isPublished
        case .published:
            return isPublished
        }
    }

    private func matchesSearch(_ collection: Collection, query: String) -> Bool {
        guard !query.isEmpty else { return true }
        return collection.title.localizedCaseInsensitiveContains(query)
    }

    private func normalizeSortOrders(_ collection: inout Collection) {
        var ordered = collection.artworkReferences.sorted { $0.sortOrder < $1.sortOrder }
        for index in ordered.indices {
            ordered[index].sortOrder = index
        }
        collection.artworkReferences = ordered
    }

    /// Artwork is publish-ready when it is no longer a pure draft.
    ///
    /// Membership sets `.assignedToCollection`, so that status counts as ready.
    private static func isPublishReady(_ artwork: Artwork) -> Bool {
        switch artwork.status {
        case .draft:
            return false
        case .generated, .assignedToCollection, .published:
            return true
        }
    }
}
