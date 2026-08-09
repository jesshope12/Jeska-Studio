//
//  GenerationEngine3AnnotationAndLabelPlanningConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework confidence markers.
//
//  Records planning certainty or weakness for one decision or Annotation &
//  Label Planning. Does not upgrade upstream Quality Validation, Paintability
//  Evaluation, Geometry Refinement, or Region Construction Confidence into
//  publication readiness.
//

import Foundation

/// Explicit planning certainty attached to one Annotation & Label Planning Decision or Annotation & Label Planning.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful planning record.
/// Confidence is not a validation authority, placement algorithm, collision
/// solver, or publication executor.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Planning recorded with strong support from admitted authoritative inputs and configuration.
    case strong

    /// Planning recorded with moderate support from admitted authoritative inputs and configuration.
    case moderate

    /// Planning recorded as weakly supported.
    case weak

    /// Planning is explicitly ambiguous.
    case ambiguous

    /// Planning records conflict among planning cues grounded in admitted inputs / configuration.
    case conflicting
}
