//
//  ArtworkReference.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// A lightweight reference from a collection to an artwork by UUID only.
struct ArtworkReference: Codable, Hashable, Identifiable {
    let id: UUID
    let artworkID: UUID
    var displayName: String
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        artworkID: UUID,
        displayName: String,
        sortOrder: Int
    ) {
        self.id = id
        self.artworkID = artworkID
        self.displayName = displayName
        self.sortOrder = sortOrder
    }
}
