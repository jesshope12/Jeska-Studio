//
//  GenerationEngine3AnnotationAndLabelPlanningDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework decision record.
//
//  Immutable representation of one deterministic Annotation & Label Planning Decision.
//  Does not perform planning, place labels, detect collisions, render, or publish.
//

import Foundation

/// One immutable Annotation & Label Planning Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor/outcome, optional
/// planned label association / placement results, and optional Quality Validation
/// Decision lineage. This type does not plan annotations, mutate upstream
/// artefacts, or produce publication behaviour.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Annotation & Label Planning Decisions.
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    /// Stable identity of this decision within its planning pass.
    let identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier

    /// Annotation & Label Planning Decision category for this record.
    let category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory

    /// Explicit planning certainty for this record.
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence

    /// Lineage context shared with the owning planning pass.
    let context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext

    /// Monotonic ordinal within the planning pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive outcome token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a planning algorithm output
    /// schema, not placement calculation, not collision solving, and not
    /// a publication readiness result.
    let descriptor: String

    /// Optional planned label association result representation.
    ///
    /// Passive storage only. Absence is lawful when a decision is not association-scoped.
    let labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation?

    /// Optional planned label placement result representation.
    ///
    /// Passive storage only. Absence is lawful when a decision is not placement-scoped.
    let labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement?

    /// Optional Quality Validation Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Quality Validation lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?

    /// Creates an immutable Annotation & Label Planning Decision record.
    init(
        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier,
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? = nil,
        labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.labelAssociation = labelAssociation
        self.labelPlacement = labelPlacement
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3AnnotationAndLabelPlanningDecision,
        rhs: GenerationEngine3AnnotationAndLabelPlanningDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
