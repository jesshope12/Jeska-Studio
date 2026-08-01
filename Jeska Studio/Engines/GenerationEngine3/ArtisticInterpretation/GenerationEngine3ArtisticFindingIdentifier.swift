//
//  GenerationEngine3ArtisticFindingIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework identity values.
//
//  Opaque, deterministic identities for Artistic Findings and interpretation
//  passes. Callers supply stable raw values; this framework never invents
//  random IDs.
//

import Foundation

/// Stable identity of one Artistic Finding record.
///
/// Identity only. Does not encode Visual Evidence, artistic algorithms, or
/// Artwork Plans.
nonisolated struct GenerationEngine3ArtisticFindingIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ArtisticFindingIdentifier,
        rhs: GenerationEngine3ArtisticFindingIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Artistic Interpretation pass.
///
/// One pass owns one coherent Artistic Finding Collection for a run.
/// Intentional re-interpretation produces a new pass identity under
/// architecture rules.
nonisolated struct GenerationEngine3ArtisticInterpretationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ArtisticInterpretationPassIdentity,
        rhs: GenerationEngine3ArtisticInterpretationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
