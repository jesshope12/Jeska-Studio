//
//  GenerationEngine3RegionConstructionDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework identity values.
//
//  Opaque, deterministic identities for Region Construction Decisions and
//  construction passes. Callers supply stable raw values; this framework
//  never invents random IDs.
//

import Foundation

/// Stable identity of one Region Construction Decision record.
///
/// Identity only. Does not encode construction algorithms, geometry,
/// paintability, or generation behaviour.
nonisolated struct GenerationEngine3RegionConstructionDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3RegionConstructionDecisionIdentifier,
        rhs: GenerationEngine3RegionConstructionDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Region Construction pass.
///
/// One pass owns one coherent Region Construction Decision Collection /
/// Region Model for a run. Intentional re-construction produces a new pass
/// identity under architecture rules.
nonisolated struct GenerationEngine3RegionConstructionPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3RegionConstructionPassIdentity,
        rhs: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
