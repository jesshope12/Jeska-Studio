//
//  GenerationEngine3AuthoringConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework confidence markers.
//
//  Records authoring certainty or weakness for one decision or representation.
//  Does not upgrade weak authoring into regions, geometry, or generation.
//

import Foundation

/// Explicit authoring certainty attached to one Authoring Decision or Artwork Representation.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful authoring record.
/// Confidence is not a region authority, geometry authority, or generation executor.
nonisolated enum GenerationEngine3AuthoringConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Authoring recorded with strong support from Artwork Plan, Planning Confidence, and configuration.
    case strong

    /// Authoring recorded with moderate support from Artwork Plan, Planning Confidence, and configuration.
    case moderate

    /// Authoring recorded as weakly supported.
    case weak

    /// Authoring is explicitly ambiguous.
    case ambiguous

    /// Authoring records conflict among authoring cues grounded in plan/configuration.
    case conflicting
}
