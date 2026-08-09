//
//  GenerationEngine3PaintabilityEvaluationConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework confidence markers.
//
//  Records evaluation certainty or weakness for one decision or Paintability
//  Evaluation. Does not upgrade upstream Geometry Refinement Confidence into
//  quality or publication readiness.
//

import Foundation

/// Explicit evaluation certainty attached to one Paintability Evaluation Decision or Paintability Evaluation.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful evaluation record.
/// Confidence is not a geometry authority, quality authority, or publication executor.
nonisolated enum GenerationEngine3PaintabilityEvaluationConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Evaluation recorded with strong support from Refined Geometry, Geometry Refinement Confidence, and configuration.
    case strong

    /// Evaluation recorded with moderate support from Refined Geometry, Geometry Refinement Confidence, and configuration.
    case moderate

    /// Evaluation recorded as weakly supported.
    case weak

    /// Evaluation is explicitly ambiguous.
    case ambiguous

    /// Evaluation records conflict among paintability cues grounded in Refined Geometry / configuration.
    case conflicting
}
