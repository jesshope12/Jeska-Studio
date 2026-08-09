//
//  GenerationEngine3PaintabilityEvaluationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework decision record.
//
//  Immutable representation of one deterministic Paintability Evaluation Decision.
//  Does not perform evaluation, refine geometry, or validate quality.
//

import Foundation

/// One immutable Paintability Evaluation Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor, and optional
/// Geometry Refinement Decision lineage. This type does not evaluate paintability
/// or mutate geometry.
nonisolated struct GenerationEngine3PaintabilityEvaluationDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Paintability Evaluation Decisions.
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Stable identity of this decision within its evaluation pass.
    let identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier

    /// Paintability Evaluation Decision category for this record.
    let category: GenerationEngine3PaintabilityEvaluationDecisionCategory

    /// Explicit evaluation certainty for this record.
    let confidence: GenerationEngine3PaintabilityEvaluationConfidence

    /// Lineage context shared with the owning evaluation pass.
    let context: GenerationEngine3PaintabilityEvaluationDecisionContext

    /// Monotonic ordinal within the evaluation pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this decision record.
    ///
    /// Stable caller-supplied material only. Not an evaluation algorithm output
    /// schema, not quality validation, and not a generation behaviour result.
    let descriptor: String

    /// Optional Geometry Refinement Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Refined Geometry lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier?

    /// Creates an immutable Paintability Evaluation Decision record.
    init(
        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier,
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceGeometryRefinementDecisionIdentifier = sourceGeometryRefinementDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3PaintabilityEvaluationDecision,
        rhs: GenerationEngine3PaintabilityEvaluationDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
