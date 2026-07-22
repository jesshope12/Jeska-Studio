//
//  ArtworkRepository.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// Domain contract for accessing Artworks.
///
/// Defines how Studio reads and writes artworks without prescribing storage.
/// Persistence infrastructure (see `FileArtworkRepository`) implements this
/// protocol using `.artwork` packages. Domain and UI depend only on the
/// contract — not on package layout, readers, or writers.
protocol ArtworkRepository {
    func fetchAll() throws -> [Artwork]
    func fetch(id: UUID) throws -> Artwork?
    func create(_ artwork: Artwork) throws
    /// Creates an artwork and copies the original source image into its package.
    func create(_ artwork: Artwork, copyingSourceImageFrom sourceURL: URL) throws
    func update(_ artwork: Artwork) throws
    func delete(id: UUID) throws
    /// Duplicates an artwork (new identity) including package assets.
    func duplicate(id: UUID) throws -> Artwork
    /// Returns the stored source image URL for an artwork package, if any.
    func sourceImageURL(for id: UUID) throws -> URL?
}
