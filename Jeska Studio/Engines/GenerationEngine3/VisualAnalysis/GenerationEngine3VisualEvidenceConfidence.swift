//
//  GenerationEngine3VisualEvidenceConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework confidence markers.
//
//  Records evidential certainty or weakness. Does not upgrade weak evidence
//  into artistic conclusions or discard decisions.
//

import Foundation

/// Explicit evidential certainty attached to one Visual Evidence record.
///
/// Weak, ambiguous, or conflicting confidence remains lawful evidence.
/// Confidence is not an authorship instruction.
nonisolated enum GenerationEngine3VisualEvidenceConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Evidence recorded with strong observational support.
    case strong

    /// Evidence recorded with moderate observational support.
    case moderate

    /// Evidence recorded as weak.
    case weak

    /// Evidence is explicitly ambiguous.
    case ambiguous

    /// Evidence records conflict among observational cues.
    case conflicting
}
