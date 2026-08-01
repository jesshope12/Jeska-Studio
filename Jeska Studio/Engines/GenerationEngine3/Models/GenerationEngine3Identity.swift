//
//  GenerationEngine3Identity.swift
//  Jeska Studio
//
//  Generation Engine 3 — opaque identity wrappers for determinism and run scoping.
//  Exact artwork/model encodings remain deferred to later phases.
//

import Foundation

/// Identity of one Generation Engine 3 authoring run.
///
/// One run owns exactly one Canonical Artwork Model evolution.
nonisolated struct GenerationEngine3RunIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

/// Stable identity of an authoring configuration posture.
///
/// Same inputs and configuration identity must yield the same authored outcomes.
nonisolated struct GenerationEngine3ConfigurationIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
