//
//  GenerationEngine3AnnotationAndLabelPlanningState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Representation Framework planning state.
//
//  Explicit planning readiness signalling for Publication. Not Quality Validation
//  ownership, not finished publication authority, and not painting interaction.
//

import Foundation

/// Explicit planning state for one Annotation & Label Planning record.
///
/// Makes planning progression reviewable so Publication does not inherit false
/// readiness. This type does not plan annotations, place labels, decide
/// publication readiness, or advance Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Annotation & Label Planning is incomplete; not a stable Publication input.
    case incomplete

    /// Annotation & Label Planning is coherent but not yet signalling Publication-eligible planning readiness.
    case coherent

    /// Annotation & Label Planning has completed and the authoritative plan is suitable for Publication to begin.
    ///
    /// Does **not** mean artwork is commercially publishable, Publication Readiness
    /// is established, artwork has been exported, rendered, or published.
    case planningReady

    /// Annotation & Label Planning voided by intentional upstream re-authorship / re-refinement / re-evaluation / re-validation until rewritten.
    case invalidated
}
