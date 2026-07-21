//
//  ArtworkStatus.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 21/07/2026.
//

import Foundation

/// Lifecycle state of an artwork within the studio save workflow.
enum ArtworkStatus: String, Codable, Hashable {
    case draft
    case generated
    case assignedToCollection
    case published
}
