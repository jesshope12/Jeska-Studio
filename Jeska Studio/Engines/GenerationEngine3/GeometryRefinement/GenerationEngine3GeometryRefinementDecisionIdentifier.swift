//
//  GenerationEngine3GeometryRefinementDecisionIdentifier.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework identity values.
//
//  Opaque, deterministic identities for Geometry Refinement Decisions and
//  refinement passes. Callers supply stable raw values; this framework
//  never invents random IDs.
//

import Foundation

/// Stable identity of one Geometry Refinement Decision record.
///
/// Identity only. Does not encode refinement algorithms, region construction,
/// paintability evaluation, or generation behaviour.
nonisolated struct GenerationEngine3GeometryRefinementDecisionIdentifier: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3GeometryRefinementDecisionIdentifier,
        rhs: GenerationEngine3GeometryRefinementDecisionIdentifier
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Stable identity of one intentional Geometry Refinement pass.
///
/// One pass owns one coherent Geometry Refinement Decision Collection /
/// Refined Geometry for a run. Intentional re-refinement produces a new pass
/// identity under architecture rules.
nonisolated struct GenerationEngine3GeometryRefinementPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    static func < (
        lhs: GenerationEngine3GeometryRefinementPassIdentity,
        rhs: GenerationEngine3GeometryRefinementPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
