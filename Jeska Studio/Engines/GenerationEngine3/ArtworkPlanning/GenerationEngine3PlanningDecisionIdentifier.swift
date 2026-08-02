//
//  GenerationEngine3PlanningDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework identity values.
//
//  Opaque, deterministic identities for Planning Decisions and planning
//  passes. Callers supply stable raw values; this framework never invents
//  random IDs.
//

import Foundation

/// Stable identity of one Planning Decision record.
///
/// Identity only. Does not encode planning algorithms, regions, geometry,
/// or Artwork Authoring outcomes.
nonisolated struct GenerationEngine3PlanningDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3PlanningDecisionIdentifier,
        rhs: GenerationEngine3PlanningDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Artwork Planning pass.
///
/// One pass owns one coherent Planning Decision Collection / Artwork Plan
/// for a run. Intentional re-planning produces a new pass identity under
/// architecture rules.
nonisolated struct GenerationEngine3ArtworkPlanningPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3ArtworkPlanningPassIdentity,
        rhs: GenerationEngine3ArtworkPlanningPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
