//
//  GenerationEngine3QualityValidationConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework confidence markers.
//
//  Records validation certainty or weakness for one decision or Quality
//  Validation. Does not upgrade upstream Region Construction, Geometry
//  Refinement, or Paintability Evaluation Confidence into publication readiness.
//

import Foundation

/// Explicit validation certainty attached to one Quality Validation Decision or Quality Validation.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful validation record.
/// Confidence is not a geometry authority, paintability authority, annotation
/// planner, or publication executor.
nonisolated enum GenerationEngine3QualityValidationConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Validation recorded with strong support from admitted authoritative inputs and configuration.
    case strong

    /// Validation recorded with moderate support from admitted authoritative inputs and configuration.
    case moderate

    /// Validation recorded as weakly supported.
    case weak

    /// Validation is explicitly ambiguous.
    case ambiguous

    /// Validation records conflict among overall-quality cues grounded in admitted inputs / configuration.
    case conflicting
}
