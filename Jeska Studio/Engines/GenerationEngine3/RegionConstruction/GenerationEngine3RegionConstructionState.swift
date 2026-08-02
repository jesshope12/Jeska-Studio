//
//  GenerationEngine3RegionConstructionState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework construction state.
//
//  Explicit constructed structural readiness signalling. Not Geometry ownership
//  and not Publication Readiness.
//

import Foundation

/// Explicit constructed structural state for one Region Model.
///
/// Makes construction progression reviewable so Geometry Refinement does not
/// inherit false readiness. This type does not refine geometry or advance
/// Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3RegionConstructionState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Region Model is incomplete; not a stable Geometry Refinement input.
    case incomplete

    /// Region Model is coherent but not yet signalling refinement readiness.
    case coherent

    /// Region Model is refinement-ready for Geometry Refinement consumption.
    case refinementReady

    /// Region Model voided by intentional re-authoring / re-construction until rewritten.
    case invalidated
}
