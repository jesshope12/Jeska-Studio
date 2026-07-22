//
//  StudioDestination.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// Top-level Studio workspace destinations.
enum StudioDestination: String, Hashable, Identifiable, CaseIterable {
    case artworkLibrary
    case collections

    var id: String { rawValue }

    var title: String {
        switch self {
        case .artworkLibrary:
            return "Artwork Library"
        case .collections:
            return "Collections"
        }
    }

    var systemImage: String {
        switch self {
        case .artworkLibrary:
            return "square.grid.2x2"
        case .collections:
            return "rectangle.stack"
        }
    }
}

/// Sidebar filters within the Collection Manager.
enum CollectionSidebarFilter: String, Hashable, Identifiable, CaseIterable {
    case all
    case drafts
    case published

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All Collections"
        case .drafts:
            return "Draft Collections"
        case .published:
            return "Published Collections"
        }
    }

    var systemImage: String {
        switch self {
        case .all:
            return "rectangle.stack"
        case .drafts:
            return "doc"
        case .published:
            return "checkmark.seal"
        }
    }
}
