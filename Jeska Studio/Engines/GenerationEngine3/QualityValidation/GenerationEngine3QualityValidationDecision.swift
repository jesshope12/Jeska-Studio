//
//  GenerationEngine3QualityValidationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework decision record.
//
//  Immutable representation of one deterministic Quality Validation Decision.
//  Does not perform validation, evaluate paintability, plan annotation,
//  or decide publication readiness.
//

import Foundation

/// One immutable Quality Validation Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor/outcome, and optional
/// Paintability Evaluation Decision lineage. This type does not validate quality,
/// mutate upstream artefacts, or produce annotation / publication behaviour.
nonisolated struct GenerationEngine3QualityValidationDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Quality Validation Decisions.
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    /// Stable identity of this decision within its validation pass.
    let identifier: GenerationEngine3QualityValidationDecisionIdentifier

    /// Quality Validation Decision category for this record.
    let category: GenerationEngine3QualityValidationDecisionCategory

    /// Explicit validation certainty for this record.
    let confidence: GenerationEngine3QualityValidationConfidence

    /// Lineage context shared with the owning validation pass.
    let context: GenerationEngine3QualityValidationDecisionContext

    /// Monotonic ordinal within the validation pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive outcome token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a validation algorithm output
    /// schema, not paintability evaluation, not annotation planning, and not
    /// a publication readiness result.
    let descriptor: String

    /// Optional Paintability Evaluation Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Paintability Evaluation lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier?

    /// Creates an immutable Quality Validation Decision record.
    init(
        identifier: GenerationEngine3QualityValidationDecisionIdentifier,
        category: GenerationEngine3QualityValidationDecisionCategory,
        confidence: GenerationEngine3QualityValidationConfidence,
        context: GenerationEngine3QualityValidationDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourcePaintabilityEvaluationDecisionIdentifier = sourcePaintabilityEvaluationDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3QualityValidationDecision,
        rhs: GenerationEngine3QualityValidationDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
