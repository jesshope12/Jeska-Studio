//
//  GenerationEngine3ObservationIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework identity values.
//
//  Opaque, deterministic identities for observations and observation passes.
//  Callers supply stable raw values; this framework never invents random IDs.
//

import Foundation

/// Stable identity of one Scene Understanding observation.
///
/// Identity only. Does not encode pixels, Visual Evidence content, or
/// artistic meaning.
nonisolated struct GenerationEngine3ObservationIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ObservationIdentifier,
        rhs: GenerationEngine3ObservationIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Scene Understanding observation pass.
///
/// One pass owns one coherent observation collection for a run. Intentional
/// re-runs produce a new pass identity under architecture rules.
nonisolated struct GenerationEngine3ObservationPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ObservationPassIdentity,
        rhs: GenerationEngine3ObservationPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
