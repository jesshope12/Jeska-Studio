//
//  GenerationEngine3GeometryRefinementDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework decision record.
//
//  Immutable representation of one deterministic Geometry Refinement Decision.
//  Does not perform refinement, construct regions, or evaluate paintability.
//

import Foundation

/// One immutable Geometry Refinement Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor, and optional
/// Region Construction Decision lineage. This type does not refine geometry
/// or evaluate paintability.
nonisolated struct GenerationEngine3GeometryRefinementDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Geometry Refinement Decisions.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Stable identity of this decision within its refinement pass.
    let identifier: GenerationEngine3GeometryRefinementDecisionIdentifier

    /// Geometry Refinement Decision category for this record.
    let category: GenerationEngine3GeometryRefinementDecisionCategory

    /// Explicit refinement certainty for this record.
    let confidence: GenerationEngine3GeometryRefinementConfidence

    /// Lineage context shared with the owning refinement pass.
    let context: GenerationEngine3GeometryRefinementDecisionContext

    /// Monotonic ordinal within the refinement pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a refinement algorithm output
    /// schema, not paintability evaluation, and not a generation behaviour result.
    let descriptor: String

    /// Optional Region Construction Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Region Model lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier?

    /// Creates an immutable Geometry Refinement Decision record.
    init(
        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier,
        category: GenerationEngine3GeometryRefinementDecisionCategory,
        confidence: GenerationEngine3GeometryRefinementConfidence,
        context: GenerationEngine3GeometryRefinementDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceRegionConstructionDecisionIdentifier = sourceRegionConstructionDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3GeometryRefinementDecision,
        rhs: GenerationEngine3GeometryRefinementDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
