//
//  ArtworkInspectorViewModel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation
import Observation

/// Read-only presentation model for the Artwork Inspector.
///
/// Observes library selection and reloads artwork + collection membership
/// through repositories — never via direct filesystem access.
@Observable
@MainActor
final class ArtworkInspectorViewModel {
    private(set) var artwork: Artwork?
    private(set) var collectionTitles: [String] = []
    private(set) var loadErrorMessage: String?

    private let artworkRepository: any ArtworkRepository
    private let collectionRepository: any CollectionRepository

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
        collectionRepository: (any CollectionRepository)? = nil
    ) {
        self.artworkRepository = artworkRepository ?? Self.makeDefaultArtworkRepository()
        self.collectionRepository = collectionRepository ?? Self.makeDefaultCollectionRepository()
    }

    // MARK: - Selection

    /// Reloads inspector state for the given artwork identity via repositories.
    func updateSelection(artworkID: UUID?) {
        loadErrorMessage = nil

        guard let artworkID else {
            artwork = nil
            collectionTitles = []
            return
        }

        do {
            artwork = try artworkRepository.fetch(id: artworkID)
            collectionTitles = try membershipTitles(for: artworkID)
            if artwork == nil {
                collectionTitles = []
            }
        } catch {
            artwork = nil
            collectionTitles = []
            loadErrorMessage = error.localizedDescription
        }
    }

    // MARK: - Actions (stubs)

    func regenerate() {
        // TODO: Regenerate the selected artwork.
    }

    func duplicate() {
        // TODO: Duplicate the selected artwork via ArtworkRepository.
    }

    func delete() {
        // TODO: Delete the selected artwork via ArtworkRepository.
    }

    func addToCollection() {
        // TODO: Assign the selected artwork to a collection.
    }

    // MARK: - Private

    private func membershipTitles(for artworkID: UUID) throws -> [String] {
        try collectionRepository
            .fetchAll()
            .filter { collection in
                collection.artworkReferences.contains { $0.artworkID == artworkID }
            }
            .map(\.title)
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    private static func makeDefaultArtworkRepository() -> any ArtworkRepository {
        FileArtworkRepository(
            storageLocation: FileArtworkStorageLocation(rootURL: studioSupportURL.appendingPathComponent("Artworks", isDirectory: true))
        )
    }

    private static func makeDefaultCollectionRepository() -> any CollectionRepository {
        FileCollectionRepository(
            storageLocation: FileCollectionStorageLocation(rootURL: studioSupportURL.appendingPathComponent("Collections", isDirectory: true))
        )
    }

    private static var studioSupportURL: URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        return appSupport.appendingPathComponent("Jeska Studio", isDirectory: true)
    }
}
