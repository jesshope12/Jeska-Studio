//
//  GenerationEngine3RegionConstructionDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework decision record.
//
//  Immutable representation of one deterministic Region Construction Decision.
//  Does not perform construction, refine geometry, or evaluate paintability.
//

import Foundation

/// One immutable Region Construction Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor, and optional
/// Authoring Decision lineage. This type does not construct regions or
/// refine geometry.
nonisolated struct GenerationEngine3RegionConstructionDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Region Construction Decisions.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Stable identity of this decision within its construction pass.
    let identifier: GenerationEngine3RegionConstructionDecisionIdentifier

    /// Region Construction Decision category for this record.
    let category: GenerationEngine3RegionConstructionDecisionCategory

    /// Explicit construction certainty for this record.
    let confidence: GenerationEngine3RegionConstructionConfidence

    /// Lineage context shared with the owning construction pass.
    let context: GenerationEngine3RegionConstructionDecisionContext

    /// Monotonic ordinal within the construction pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a construction algorithm output
    /// schema, not refined geometry, and not a generation behaviour result.
    let descriptor: String

    /// Optional Authoring Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Artwork Representation lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier?

    /// Creates an immutable Region Construction Decision record.
    init(
        identifier: GenerationEngine3RegionConstructionDecisionIdentifier,
        category: GenerationEngine3RegionConstructionDecisionCategory,
        confidence: GenerationEngine3RegionConstructionConfidence,
        context: GenerationEngine3RegionConstructionDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceAuthoringDecisionIdentifier = sourceAuthoringDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3RegionConstructionDecision,
        rhs: GenerationEngine3RegionConstructionDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
