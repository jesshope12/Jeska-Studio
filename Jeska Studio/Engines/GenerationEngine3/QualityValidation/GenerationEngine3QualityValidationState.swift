//
//  GenerationEngine3QualityValidationState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Representation Framework validation state.
//
//  Explicit overall-quality validation readiness signalling for Annotation &
//  Label Planning. Not Paintability Evaluation ownership, not annotation
//  planning ownership, and not Publication Readiness.
//

import Foundation

/// Explicit evaluative state for one Quality Validation record.
///
/// Makes validation progression reviewable so Annotation & Label Planning does
/// not inherit false readiness. This type does not validate quality, evaluate
/// paintability, plan annotation, decide publication readiness, or advance
/// Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3QualityValidationState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Quality Validation is incomplete; not a stable Annotation & Label Planning input.
    case incomplete

    /// Quality Validation is coherent but not yet signalling Annotation readiness.
    case coherent

    /// Quality Validation has completed and the generated artwork is eligible to proceed to Annotation & Label Planning.
    ///
    /// Does **not** mean artwork is publishable, publication readiness is established,
    /// artwork has been exported, or artwork has been published.
    case validationReady

    /// Quality Validation voided by intentional upstream re-authorship / re-refinement / re-evaluation until rewritten.
    case invalidated
}
