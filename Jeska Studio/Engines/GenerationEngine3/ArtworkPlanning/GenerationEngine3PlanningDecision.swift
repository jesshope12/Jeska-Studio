//
//  GenerationEngine3PlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework decision record.
//
//  Immutable representation of one deterministic Planning Decision.
//  Does not perform planning, produce regions, geometry, or authoring.
//

import Foundation

/// One immutable Planning Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor, and optional
/// Artistic Finding lineage. This type does not plan artwork or author
/// regions / geometry.
nonisolated struct GenerationEngine3PlanningDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Planning Decisions.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Stable identity of this decision within its planning pass.
    let identifier: GenerationEngine3PlanningDecisionIdentifier

    /// Planning Decision category for this record.
    let category: GenerationEngine3PlanningDecisionCategory

    /// Explicit planning certainty for this record.
    let confidence: GenerationEngine3PlanningConfidence

    /// Lineage context shared with the owning planning pass.
    let context: GenerationEngine3PlanningDecisionContext

    /// Monotonic ordinal within the planning pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a planning algorithm output
    /// schema, not region geometry, and not an Artwork Authoring result.
    let descriptor: String

    /// Optional Artistic Finding identifier this decision was derived from.
    ///
    /// Preserves fine-grained Artistic Intent lineage when supplied. Absence
    /// is lawful when a decision is pass-scoped rather than finding-scoped.
    let sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier?

    /// Creates an immutable Planning Decision record.
    init(
        identifier: GenerationEngine3PlanningDecisionIdentifier,
        category: GenerationEngine3PlanningDecisionCategory,
        confidence: GenerationEngine3PlanningConfidence,
        context: GenerationEngine3PlanningDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceFindingIdentifier = sourceFindingIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3PlanningDecision,
        rhs: GenerationEngine3PlanningDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
