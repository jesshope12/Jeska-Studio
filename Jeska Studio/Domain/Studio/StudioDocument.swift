//
//  StudioDocument.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// The root Jeska Studio workspace document.
///
/// Represents a complete Studio workspace. Future milestones will attach
/// projects, collections, and persistence. This type must remain independent
/// of UI, file I/O, generation, and export.
struct StudioDocument: Codable, Hashable, Identifiable {
    let id: UUID
    var name: String
    var createdDate: Date
    var modifiedDate: Date

    init(
        id: UUID = UUID(),
        name: String,
        createdDate: Date = Date(),
        modifiedDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}
