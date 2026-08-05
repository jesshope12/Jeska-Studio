//
//  GenerationEngine3GeometryRefinementState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework refinement state.
//
//  Explicit refined geometric readiness signalling. Not Region Construction
//  ownership, not Paintability Evaluation ownership, and not Publication Readiness.
//

import Foundation

/// Explicit refined geometric state for one Refined Geometry record.
///
/// Makes refinement progression reviewable so Paintability Evaluation does not
/// inherit false readiness. This type does not evaluate paintability, validate
/// quality, or advance Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3GeometryRefinementState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Refined Geometry is incomplete; not a stable Paintability Evaluation input.
    case incomplete

    /// Refined Geometry is coherent but not yet signalling evaluation readiness.
    case coherent

    /// Refined Geometry is evaluation-ready for Paintability Evaluation consumption.
    case evaluationReady

    /// Refined Geometry voided by intentional re-construction / re-refinement until rewritten.
    case invalidated
}
