//
//  GenerationEngine3PaintabilityEvaluationState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework evaluation state.
//
//  Explicit paintability evaluation readiness signalling. Not Geometry Refinement
//  ownership, not Quality Validation ownership, and not Publication Readiness.
//

import Foundation

/// Explicit evaluative state for one Paintability Evaluation record.
///
/// Makes evaluation progression reviewable so Quality Validation does not
/// inherit false readiness. This type does not evaluate paintability, validate
/// quality, or advance Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3PaintabilityEvaluationState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Paintability Evaluation is incomplete; not a stable Quality Validation input.
    case incomplete

    /// Paintability Evaluation is coherent but not yet signalling validation readiness.
    case coherent

    /// Paintability Evaluation is validation-ready for Quality Validation consumption.
    case validationReady

    /// Paintability Evaluation voided by intentional re-refinement / re-evaluation until rewritten.
    case invalidated
}
