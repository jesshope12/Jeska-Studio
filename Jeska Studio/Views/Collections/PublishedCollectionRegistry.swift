//
//  PublishedCollectionRegistry.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 22/07/2026.
//

import Foundation

/// UI-layer record of which collections have been published successfully.
///
/// Collection packages do not store a publish flag. This registry supports
/// Draft / Published sidebar filters without changing Collection persistence.
@MainActor
final class PublishedCollectionRegistry {
    static let shared = PublishedCollectionRegistry()

    private let defaultsKey = "jeska.studio.publishedCollectionIDs"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func isPublished(_ collectionID: UUID) -> Bool {
        publishedIDs().contains(collectionID.uuidString)
    }

    func markPublished(_ collectionID: UUID) {
        var ids = publishedIDs()
        ids.insert(collectionID.uuidString)
        defaults.set(Array(ids), forKey: defaultsKey)
    }

    private func publishedIDs() -> Set<String> {
        Set(defaults.stringArray(forKey: defaultsKey) ?? [])
    }
}
