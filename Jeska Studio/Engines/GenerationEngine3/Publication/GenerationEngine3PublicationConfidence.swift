//
//  GenerationEngine3PublicationConfidence.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework confidence markers.
//
//  Records publication certainty or weakness for one decision or Publication.
//  Does not upgrade upstream Annotation & Label Planning, Quality Validation,
//  Paintability Evaluation, Geometry Refinement, or Region Construction
//  Confidence into Export eligibility.
//

import Foundation

/// Explicit publication certainty attached to one Publication Decision or Publication.
///
/// Weak, ambiguous, or conflicting confidence remains a lawful publication record.
/// Confidence is not an export executor, rendering authority, CAM writer, or
/// commercial readiness decision.
nonisolated enum GenerationEngine3PublicationConfidence: String, Sendable, Hashable, Codable, CaseIterable {
    /// Publication recorded with strong support from admitted authoritative inputs and configuration.
    case strong

    /// Publication recorded with moderate support from admitted authoritative inputs and configuration.
    case moderate

    /// Publication recorded as weakly supported.
    case weak

    /// Publication is explicitly ambiguous.
    case ambiguous

    /// Publication records conflict among publication cues grounded in admitted inputs / configuration.
    case conflicting
}
