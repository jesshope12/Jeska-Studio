//
//  MergeDecisionReason.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic primary rejection category for a merge-decision audit record.
///
/// Exactly one reason is assigned for every rejected candidate. Accepted
/// candidates have no rejection reason. Categories are diagnostics-only and
/// do not affect scoring or merge behaviour.
nonisolated enum MergeDecisionReason: String, Sendable, Equatable, CaseIterable, Identifiable {
    case colourCompatibilityFailed
    case boundaryTooWeak
    case importancePenaltyTooHigh
    case scoreBelowThreshold
    case difficultyRestriction
    case paletteDistanceExceeded
    case candidateInvalid
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .colourCompatibilityFailed:
            "Colour Compatibility"
        case .boundaryTooWeak:
            "Boundary Too Weak"
        case .importancePenaltyTooHigh:
            "Importance Penalty"
        case .scoreBelowThreshold:
            "Score Below Threshold"
        case .difficultyRestriction:
            "Difficulty Restriction"
        case .paletteDistanceExceeded:
            "Palette Distance Exceeded"
        case .candidateInvalid:
            "Candidate Invalid"
        case .other:
            "Other"
        }
    }
}
