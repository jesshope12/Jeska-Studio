//
//  GenerationEngine3GeometryRefinementConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework confidence markers.
//
//  Records refinement certainty or weakness for one decision or Refined Geometry.
//  Does not upgrade weak refinement into paintability, quality, or publication.
//

import Foundation

/// Explicit refinement certainty attached to one Geometry Refinement Decision or Refined Geometry.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful refinement record.
/// Confidence is not a paintability authority, quality authority, or publication executor.
nonisolated enum GenerationEngine3GeometryRefinementConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Refinement recorded with strong support from Region Model, Region Construction Confidence, and configuration.
    case strong

    /// Refinement recorded with moderate support from Region Model, Region Construction Confidence, and configuration.
    case moderate

    /// Refinement recorded as weakly supported.
    case weak

    /// Refinement is explicitly ambiguous.
    case ambiguous

    /// Refinement records conflict among refinement cues grounded in Region Model / configuration.
    case conflicting
}
