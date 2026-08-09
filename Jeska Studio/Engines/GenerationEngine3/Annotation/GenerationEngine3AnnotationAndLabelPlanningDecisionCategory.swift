//
//  GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework category vocabulary.
//
//  Categories are defined by ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md (E3.45)
//  decision concepts. This type does not perform planning, placement, collision,
//  rendering, or publication.
//

import Foundation

/// Architectural category of one Annotation & Label Planning Decision record.
///
/// Category meaning is defined by `ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md`.
/// Cases name planning-decision families only — they are not planning algorithms,
/// placement solvers, collision detectors, or publication gates.
///
/// Annotation Planning and Label Planning remain one domain; categories preserve
/// the architectural distinction without collapsing them into a single vague kind.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Whether / what annotation information is required for the quality-validated artwork.
    case annotationEligibility

    /// Association of annotation requirements with admitted authoritative identities.
    case annotationAssociation

    /// Deterministic annotation planning order.
    case annotationOrdering

    /// Annotation planning priority posture.
    case annotationPriority

    /// Whether a region / identity requires a label.
    case labelEligibility

    /// Binding of a label to existing region / colour / number identity.
    case labelAssociation

    /// Planned label / number placement intent against authoritative geometry.
    case labelPlacement

    /// Planned label readability evidence.
    case labelReadability

    /// Planned label collision / relationship evidence.
    case labelCollision

    /// Deterministic label planning order.
    case labelOrdering

    /// Label planning priority posture.
    case labelPriority

    /// Planning readiness signalling as decision content.
    case planningReadiness

    /// Annotation & Label Planning Confidence markers as decision content.
    case confidence
}
