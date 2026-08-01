//
//  GenerationEngine3ArtisticFindingConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework confidence markers.
//
//  Records interpretive certainty or weakness for one finding. Does not
//  upgrade weak interpretation into Artwork Plans or discard decisions.
//

import Foundation

/// Explicit interpretive certainty attached to one Artistic Finding record.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful finding.
/// Confidence is not a planning instruction or geometry authority.
nonisolated enum GenerationEngine3ArtisticFindingConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Finding recorded with strong support from Visual Evidence.
    case strong

    /// Finding recorded with moderate support from Visual Evidence.
    case moderate

    /// Finding recorded as weakly supported.
    case weak

    /// Finding is explicitly ambiguous.
    case ambiguous

    /// Finding records conflict among interpretive cues grounded in evidence.
    case conflicting
}
