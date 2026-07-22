//
//  ArtworkInspectorViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation
import Observation

/// Presentation and actions for the Artwork Inspector.
///
/// Observes library selection and mutates artwork / collection membership
/// through repositories — never via direct filesystem access.
@Observable
@MainActor
final class ArtworkInspectorViewModel {
    private(set) var artwork: Artwork?
    private(set) var collectionTitles: [String] = []
    private(set) var availableCollections: [Collection] = []
    private(set) var loadErrorMessage: String?
    private(set) var actionErrorMessage: String?

    var editingTitle: String = ""
    var isShowingDeleteConfirmation = false
    var isShowingAddToCollectionSheet = false

    private let artworkRepository: any ArtworkRepository
    private let collectionRepository: any CollectionRepository
    /// Called after mutations. Pass an artwork ID to select, or `nil` to keep/clear via reload.
    private var onArtworksDidChange: (UUID?) -> Void
    private var onRequestGenerate: (UUID) -> Void

    private static let unavailable = "Not available"
    private static let notAssigned = "Not assigned to a collection"

    // MARK: - Display

    var hasSelection: Bool { artwork != nil }

    var title: String {
        artwork?.name ?? ""
    }

    var uuidString: String {
        artwork?.id.uuidString ?? Self.unavailable
    }

    var statusLabel: String {
        guard let status = artwork?.status else { return Self.unavailable }
        switch status {
        case .draft:
            return "Draft"
        case .generated:
            return "Generated"
        case .assignedToCollection:
            return "In Collection"
        case .published:
            return "Published"
        }
    }

    var createdDateLabel: String {
        guard let date = artwork?.createdDate else { return Self.unavailable }
        return Self.dateFormatter.string(from: date)
    }

    var modifiedDateLabel: String {
        guard let date = artwork?.modifiedDate else { return Self.unavailable }
        return Self.dateFormatter.string(from: date)
    }

    /// Generation stats are not yet persisted on `Artwork`.
    var difficultyLabel: String { Self.unavailable }

    var paletteSizeLabel: String { Self.unavailable }

    var regionCountLabel: String { Self.unavailable }

    var collectionMembershipLabel: String {
        guard artwork != nil else { return Self.unavailable }
        if collectionTitles.isEmpty {
            return Self.notAssigned
        }
        return collectionTitles.joined(separator: ", ")
    }

    // MARK: - Init

    init(
        artworkRepository: (any ArtworkRepository)? = nil,
        collectionRepository: (any CollectionRepository)? = nil,
        onArtworksDidChange: @escaping (UUID?) -> Void = { _ in },
        onRequestGenerate: @escaping (UUID) -> Void = { _ in }
    ) {
        self.artworkRepository = artworkRepository ?? StudioRepositories.makeArtworkRepository()
        self.collectionRepository = collectionRepository ?? StudioRepositories.makeCollectionRepository()
        self.onArtworksDidChange = onArtworksDidChange
        self.onRequestGenerate = onRequestGenerate
    }

    /// Updates library coordination callbacks without recreating the view model.
    func configure(
        onArtworksDidChange: @escaping (UUID?) -> Void,
        onRequestGenerate: @escaping (UUID) -> Void
    ) {
        self.onArtworksDidChange = onArtworksDidChange
        self.onRequestGenerate = onRequestGenerate
    }

    // MARK: - Selection

    /// Reloads inspector state for the given artwork identity via repositories.
    func updateSelection(artworkID: UUID?) {
        loadErrorMessage = nil

        guard let artworkID else {
            artwork = nil
            collectionTitles = []
            editingTitle = ""
            return
        }

        do {
            artwork = try artworkRepository.fetch(id: artworkID)
            collectionTitles = try membershipTitles(for: artworkID)
            if artwork == nil {
                collectionTitles = []
                editingTitle = ""
            } else {
                editingTitle = artwork?.name ?? ""
            }
        } catch {
            artwork = nil
            collectionTitles = []
            editingTitle = ""
            loadErrorMessage = error.localizedDescription
        }
    }

    func dismissActionError() {
        actionErrorMessage = nil
    }

    // MARK: - Actions

    func regenerate() {
        guard let artwork else { return }
        onRequestGenerate(artwork.id)
    }

    func duplicate() {
        guard let artwork else { return }
        actionErrorMessage = nil

        do {
            let copy = try artworkRepository.duplicate(id: artwork.id)
            onArtworksDidChange(copy.id)
            updateSelection(artworkID: copy.id)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func requestDelete() {
        guard artwork != nil else { return }
        isShowingDeleteConfirmation = true
    }

    func confirmDelete() {
        guard let artwork else { return }
        actionErrorMessage = nil
        isShowingDeleteConfirmation = false

        do {
            try artworkRepository.delete(id: artwork.id)
            self.artwork = nil
            collectionTitles = []
            editingTitle = ""
            onArtworksDidChange(nil)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func commitRename() {
        guard var artwork else { return }
        let trimmed = editingTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            editingTitle = artwork.name
            return
        }
        guard trimmed != artwork.name else { return }

        actionErrorMessage = nil
        artwork.name = trimmed
        artwork.modifiedDate = Date()

        do {
            try artworkRepository.update(artwork)
            self.artwork = artwork
            onArtworksDidChange(artwork.id)
            updateSelection(artworkID: artwork.id)
        } catch {
            editingTitle = self.artwork?.name ?? ""
            actionErrorMessage = error.localizedDescription
        }
    }

    func beginAddToCollection() {
        guard artwork != nil else { return }
        actionErrorMessage = nil

        do {
            availableCollections = try collectionRepository.fetchAll()
                .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            isShowingAddToCollectionSheet = true
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func addToCollection(_ collection: Collection) {
        guard var artwork else { return }
        actionErrorMessage = nil

        var updatedCollection = collection
        updatedCollection.assignArtwork(&artwork)
        updatedCollection.modifiedDate = Date()
        artwork.modifiedDate = Date()

        do {
            try collectionRepository.update(updatedCollection)
            try artworkRepository.update(artwork)
            isShowingAddToCollectionSheet = false
            onArtworksDidChange(artwork.id)
            updateSelection(artworkID: artwork.id)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}

// MARK: - Private

private extension ArtworkInspectorViewModel {
    func membershipTitles(for artworkID: UUID) throws -> [String] {
        try collectionRepository
            .fetchAll()
            .filter { collection in
                collection.artworkReferences.contains { $0.artworkID == artworkID }
            }
            .map(\.title)
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
