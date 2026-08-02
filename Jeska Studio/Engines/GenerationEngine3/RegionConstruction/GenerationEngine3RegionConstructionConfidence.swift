//
//  GenerationEngine3RegionConstructionConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework confidence markers.
//
//  Records construction certainty or weakness for one decision or Region Model.
//  Does not upgrade weak construction into geometry, paintability, or generation.
//

import Foundation

/// Explicit construction certainty attached to one Region Construction Decision or Region Model.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful construction record.
/// Confidence is not a geometry authority, paintability authority, or generation executor.
nonisolated enum GenerationEngine3RegionConstructionConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Construction recorded with strong support from Artwork Representation, Authoring Confidence, and configuration.
    case strong

    /// Construction recorded with moderate support from Artwork Representation, Authoring Confidence, and configuration.
    case moderate

    /// Construction recorded as weakly supported.
    case weak

    /// Construction is explicitly ambiguous.
    case ambiguous

    /// Construction records conflict among construction cues grounded in representation/configuration.
    case conflicting
}
