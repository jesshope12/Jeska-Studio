//
//  ArtworkLibraryViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation
import Observation

/// Drives the Artwork Library screen from `ArtworkRepository`.
@Observable
@MainActor
final class ArtworkLibraryViewModel {
    private(set) var artworks: [Artwork] = []
    private(set) var isLoading = false
    private(set) var loadErrorMessage: String?

    var selectedArtwork: Artwork?
    var searchText = ""

    private let repository: any ArtworkRepository

    /// Artworks filtered by the current search query (name match).
    var filteredArtworks: [Artwork] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return artworks }
        return artworks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    init(repository: (any ArtworkRepository)? = nil) {
        self.repository = repository ?? Self.makeDefaultRepository()
    }

    /// Reloads the artwork list from the repository.
    func loadArtworks() {
        isLoading = true
        loadErrorMessage = nil
        defer { isLoading = false }

        do {
            let loaded = try repository.fetchAll()
            artworks = loaded

            if let selected = selectedArtwork {
                if let refreshed = loaded.first(where: { $0.id == selected.id }) {
                    selectedArtwork = refreshed
                } else {
                    selectedArtwork = nil
                }
            }
        } catch {
            artworks = []
            selectedArtwork = nil
            loadErrorMessage = error.localizedDescription
        }
    }

    func selectArtwork(_ artwork: Artwork) {
        selectedArtwork = artwork
    }

    /// Present an image importer and create a new artwork.
    func importImage() {
        // TODO: Present image importer and create artwork via ArtworkRepository.
    }

    /// Open the generation workspace for a new or selected artwork.
    func generateArtwork() {
        // TODO: Navigate to generation workspace.
    }

    // MARK: - Defaults

    /// Application Support root for Studio `.artwork` packages.
    ///
    /// Lives in the UI layer so Persistence path policy stays caller-supplied.
    private static func makeDefaultRepository() -> any ArtworkRepository {
        FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: defaultArtworkRootURL)
        )
    }

    private static var defaultArtworkRootURL: URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        return appSupport
            .appendingPathComponent("Jeska Studio", isDirectory: true)
            .appendingPathComponent("Artworks", isDirectory: true)
    }
}
