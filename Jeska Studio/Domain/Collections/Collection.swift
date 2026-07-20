//
//  Collection.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// A curated group of projects, referenced by identity only.
struct Collection: Codable, Hashable, Identifiable {
    let id: UUID
    var title: String
    var subtitle: String?
    var description: String?
    var coverProjectID: UUID?
    var projects: [ProjectReference]
    var metadata: CollectionMetadata
    var createdDate: Date
    var modifiedDate: Date

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String? = nil,
        description: String? = nil,
        coverProjectID: UUID? = nil,
        projects: [ProjectReference] = [],
        metadata: CollectionMetadata = CollectionMetadata(),
        createdDate: Date = Date(),
        modifiedDate: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.coverProjectID = coverProjectID
        self.projects = projects
        self.metadata = metadata
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}
