//
//  ArtworkLibraryViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation
import Observation

/// Session payload for presenting the generator over a library artwork.
struct ArtworkGeneratorSession: Identifiable {
    let id: UUID
    let artwork: Artwork
    let importedImage: ImportedImage

    init(artwork: Artwork, importedImage: ImportedImage) {
        self.id = artwork.id
        self.artwork = artwork
        self.importedImage = importedImage
    }
}

/// Drives the Artwork Library screen from `ArtworkRepository`.
@Observable
@MainActor
final class ArtworkLibraryViewModel {
    private(set) var artworks: [Artwork] = []
    private(set) var isLoading = false
    private(set) var loadErrorMessage: String?
    private(set) var actionErrorMessage: String?

    var selectedArtwork: Artwork?
    var searchText = ""
    var isShowingImporter = false
    var generatorSession: ArtworkGeneratorSession?
    /// Lightweight status after a successful generation return.
    var successMessage: String?

    private let repository: any ArtworkRepository
    private let imageImportService = ImageImportService()

    /// Artworks filtered by the current search query (name match).
    var filteredArtworks: [Artwork] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return artworks }
        return artworks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var canGenerateSelectedArtwork: Bool {
        selectedArtwork != nil
    }

    init(repository: (any ArtworkRepository)? = nil) {
        self.repository = repository ?? StudioRepositories.makeArtworkRepository()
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

    func dismissActionError() {
        actionErrorMessage = nil
    }

    func dismissSuccessMessage() {
        successMessage = nil
    }

    // MARK: - Import

    func beginImportImage() {
        isShowingImporter = true
    }

    /// Creates a draft artwork from a user-selected image via the repository.
    func importImage(from url: URL) {
        actionErrorMessage = nil

        let title = Self.title(from: url)
        let artworkID = UUID()
        let artwork = Artwork(
            id: artworkID,
            name: title,
            asset: ArtworkAsset(
                originalFilename: url.lastPathComponent,
                sourceImageIdentifier: artworkID
            ),
            status: .draft
        )

        do {
            try repository.create(artwork, copyingSourceImageFrom: url)
            loadArtworks()
            if let saved = artworks.first(where: { $0.id == artwork.id }) {
                selectedArtwork = saved
            } else {
                selectedArtwork = artwork
            }
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Generate

    /// Opens the generator for the selected artwork.
    func generateSelectedArtwork() {
        guard let selectedArtwork else {
            actionErrorMessage = "Select an artwork to generate."
            return
        }
        openGenerator(for: selectedArtwork.id)
    }

    /// Opens the generator for a specific artwork identity.
    func openGenerator(for artworkID: UUID) {
        actionErrorMessage = nil

        do {
            guard let artwork = try repository.fetch(id: artworkID) else {
                actionErrorMessage = "The selected artwork could not be found."
                return
            }
            guard let sourceURL = try repository.sourceImageURL(for: artworkID) else {
                actionErrorMessage = "This artwork has no source image to generate from."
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

    /// Closes the generator after a successful save and selects the artwork.
    ///
    /// The `.artwork` package (including runtime assets) is already persisted by
    /// `GeneratorViewModel` before this is called.
    func completeGeneration(with artwork: Artwork) {
        actionErrorMessage = nil
        generatorSession = nil
        loadArtworks()
        selectedArtwork = artworks.first(where: { $0.id == artwork.id }) ?? artwork
        successMessage = "“\(artwork.name)” is ready in the library."
    }

    func dismissGenerator() {
        generatorSession = nil
    }

    // MARK: - Helpers

    private static func title(from url: URL) -> String {
        let name = url.deletingPathExtension().lastPathComponent
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Untitled Artwork" : name
    }
}
