//
//  ProjectReference.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 20/07/2026.
//

import Foundation

/// A lightweight reference from a collection to a project by UUID only.
struct ProjectReference: Codable, Hashable, Identifiable {
    let id: UUID
    let projectID: UUID
    var displayName: String
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        projectID: UUID,
        displayName: String,
        sortOrder: Int
    ) {
        self.id = id
        self.projectID = projectID
        self.displayName = displayName
        self.sortOrder = sortOrder
    }
}
