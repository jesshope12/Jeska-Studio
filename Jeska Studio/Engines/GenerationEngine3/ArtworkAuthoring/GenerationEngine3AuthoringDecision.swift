//
//  GenerationEngine3AuthoringDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework decision record.
//
//  Immutable representation of one deterministic Authoring Decision.
//  Does not perform authoring, produce regions, geometry, or generation.
//

import Foundation

/// One immutable Authoring Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor, and optional
/// Planning Decision lineage. This type does not author artwork or construct
/// regions / geometry.
nonisolated struct GenerationEngine3AuthoringDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Authoring Decisions.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Stable identity of this decision within its authoring pass.
    let identifier: GenerationEngine3AuthoringDecisionIdentifier

    /// Authoring Decision category for this record.
    let category: GenerationEngine3AuthoringDecisionCategory

    /// Explicit authoring certainty for this record.
    let confidence: GenerationEngine3AuthoringConfidence

    /// Lineage context shared with the owning authoring pass.
    let context: GenerationEngine3AuthoringDecisionContext

    /// Monotonic ordinal within the authoring pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this decision record.
    ///
    /// Stable caller-supplied material only. Not an authoring algorithm output
    /// schema, not region geometry, and not a generation behaviour result.
    let descriptor: String

    /// Optional Planning Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Artwork Plan lineage when supplied. Absence
    /// is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier?

    /// Creates an immutable Authoring Decision record.
    init(
        identifier: GenerationEngine3AuthoringDecisionIdentifier,
        category: GenerationEngine3AuthoringDecisionCategory,
        confidence: GenerationEngine3AuthoringConfidence,
        context: GenerationEngine3AuthoringDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourcePlanningDecisionIdentifier = sourcePlanningDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3AuthoringDecision,
        rhs: GenerationEngine3AuthoringDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
