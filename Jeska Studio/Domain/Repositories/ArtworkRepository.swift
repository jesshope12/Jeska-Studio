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
/// Concrete infrastructure types implement this protocol; the domain and UI
/// depend only on the contract.
protocol ArtworkRepository {
    func fetchAll() -> [Artwork]
    func fetch(id: UUID) -> Artwork?
    func create(_ artwork: Artwork)
    func update(_ artwork: Artwork)
    func delete(id: UUID)
}
