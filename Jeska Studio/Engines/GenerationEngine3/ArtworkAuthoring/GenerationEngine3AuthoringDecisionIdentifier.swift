//
//  GenerationEngine3AuthoringDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework identity values.
//
//  Opaque, deterministic identities for Authoring Decisions and authoring
//  passes. Callers supply stable raw values; this framework never invents
//  random IDs.
//

import Foundation

/// Stable identity of one Authoring Decision record.
///
/// Identity only. Does not encode authoring algorithms, regions, geometry,
/// or generation behaviour.
nonisolated struct GenerationEngine3AuthoringDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3AuthoringDecisionIdentifier,
        rhs: GenerationEngine3AuthoringDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Artwork Authoring pass.
///
/// One pass owns one coherent Authoring Decision Collection / Artwork
/// Representation for a run. Intentional re-authoring produces a new pass
/// identity under architecture rules.
nonisolated struct GenerationEngine3ArtworkAuthoringPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ArtworkAuthoringPassIdentity,
        rhs: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
