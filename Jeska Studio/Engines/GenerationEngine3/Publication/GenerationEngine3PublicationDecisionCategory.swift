//
//  GenerationEngine3PublicationDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework category vocabulary.
//
//  Categories are defined by PUBLICATION_ARCHITECTURE.md (E3.52) decision
//  concepts. This type does not perform publication, export, rendering, or
//  CAM mutation.
//

import Foundation

/// Architectural category of one Publication Decision record.
///
/// Category meaning is defined by `PUBLICATION_ARCHITECTURE.md`.
/// Cases name publication-decision families only — they are not publication
/// algorithms, export writers, rendering pipelines, or commercial gates.
///
/// Publication categories are Publication-owned. They must not reuse Quality
/// Validation or Annotation & Label Planning category vocabularies.
nonisolated enum GenerationEngine3PublicationDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Whether the planning-ready artwork is eligible for publication transformation.
    case publicationEligibility

    /// Completeness judgements for required publication representation content.
    case publicationCompleteness

    /// Publication structure eligibility judgements.
    case publicationStructure

    /// Cross-component / cross-representation consistency judgements.
    case publicationConsistency

    /// Direct projection eligibility for downstream Export consumption.
    case publicationProjectionReadiness

    /// Integrity judgements about required publication components established from admitted authorities.
    case publicationComponentIntegrity

    /// Integrity judgements about the authoritative publication representation itself.
    case publicationRepresentationIntegrity

    /// Deterministic publication ordering posture.
    case publicationOrdering

    /// Publication priority posture.
    case publicationPriority

    /// Publication readiness signalling as decision content.
    case publicationReadiness

    /// Publication Confidence markers as decision content.
    case confidence
}
