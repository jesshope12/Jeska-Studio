//
//  Project.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// The primary editable artwork entity in Jeska Studio.
///
/// Projects are the source of truth for artwork. Collections reference projects
/// by `id` only. This type must remain free of generation, export, rendering,
/// and UI concerns.
struct Project: Codable, Hashable, Identifiable {
    let id: UUID
    var name: String
    var createdDate: Date
    var modifiedDate: Date
    var asset: ProjectAsset?
    var metadata: ProjectMetadata

    init(
        id: UUID = UUID(),
        name: String,
        createdDate: Date = Date(),
        modifiedDate: Date = Date(),
        asset: ProjectAsset? = nil,
        metadata: ProjectMetadata = ProjectMetadata()
    ) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
        self.asset = asset
        self.metadata = metadata
    }
}
