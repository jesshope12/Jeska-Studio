//
//  GenerationEngine3PublicationDecision.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework decision record.
//
//  Immutable representation of one deterministic Publication Decision.
//  Does not perform publication, export, rendering, or CAM mutation.
//

import Foundation

/// One immutable Publication Decision record.
///
/// Represents how decisions are stored: identity, category, confidence,
/// lineage context, deterministic ordinal, opaque descriptor/outcome, optional
/// Annotation & Label Planning Decision lineage, and optional Quality Validation
/// Decision lineage. This type does not publish artwork, mutate upstream
/// artefacts, write package bytes, or produce export behaviour.
nonisolated struct GenerationEngine3PublicationDecision: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns Publication Decisions.
    static let owningDomain: GenerationEngine3Domain = .publication

    /// Stable identity of this decision within its publication pass.
    let identifier: GenerationEngine3PublicationDecisionIdentifier

    /// Publication Decision category for this record.
    let category: GenerationEngine3PublicationDecisionCategory

    /// Explicit publication certainty for this record.
    let confidence: GenerationEngine3PublicationConfidence

    /// Lineage context shared with the owning publication pass.
    let context: GenerationEngine3PublicationDecisionContext

    /// Monotonic ordinal within the publication pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive outcome token for this decision record.
    ///
    /// Stable caller-supplied material only. Not a publication algorithm output
    /// schema, not export projection, not rendering, and not a commercial
    /// readiness result.
    let descriptor: String

    /// Optional Annotation & Label Planning Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Annotation & Label Planning lineage when supplied.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier?

    /// Optional Quality Validation Decision identifier this decision was derived from.
    ///
    /// Preserves fine-grained Quality Validation lineage when required.
    /// Absence is lawful when a decision is pass-scoped rather than decision-scoped.
    let sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier?

    /// Creates an immutable Publication Decision record.
    init(
        identifier: GenerationEngine3PublicationDecisionIdentifier,
        category: GenerationEngine3PublicationDecisionCategory,
        confidence: GenerationEngine3PublicationConfidence,
        context: GenerationEngine3PublicationDecisionContext,
        ordinal: UInt64,
        descriptor: String,
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
        self.sourceAnnotationAndLabelPlanningDecisionIdentifier = sourceAnnotationAndLabelPlanningDecisionIdentifier
        self.sourceQualityValidationDecisionIdentifier = sourceQualityValidationDecisionIdentifier
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3PublicationDecision,
        rhs: GenerationEngine3PublicationDecision
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
