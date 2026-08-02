//
//  GenerationEngine3PlanningConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework confidence markers.
//
//  Records planning certainty or weakness for one decision or plan.
//  Does not upgrade weak planning into regions, geometry, or authoring.
//

import Foundation

/// Explicit planning certainty attached to one Planning Decision or Artwork Plan.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful planning record.
/// Confidence is not a region authority, geometry authority, or authoring executor.
nonisolated enum GenerationEngine3PlanningConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Planning recorded with strong support from Artistic Intent and configuration.
    case strong

    /// Planning recorded with moderate support from Artistic Intent and configuration.
    case moderate

    /// Planning recorded as weakly supported.
    case weak

    /// Planning is explicitly ambiguous.
    case ambiguous

    /// Planning records conflict among planning cues grounded in intent/configuration.
    case conflicting
}
