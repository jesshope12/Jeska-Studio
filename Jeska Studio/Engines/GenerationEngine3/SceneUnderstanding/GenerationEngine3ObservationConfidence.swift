//
//  GenerationEngine3ObservationConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework confidence markers.
//
//  Records observational certainty or weakness. Does not upgrade weak
//  observation into artistic conclusions or discard decisions.
//

import Foundation

/// Explicit observational certainty attached to one observation.
///
/// Weak, ambiguous, or conflicting confidence remains lawful evidence.
/// Confidence is not an authorship instruction.
nonisolated enum GenerationEngine3ObservationConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observation recorded with strong observational support.
    case strong

    /// Observation recorded with moderate observational support.
    case moderate

    /// Observation recorded as weak evidence.
    case weak

    /// Observation is explicitly ambiguous.
    case ambiguous

    /// Observation records conflict among observational cues.
    case conflicting
}
