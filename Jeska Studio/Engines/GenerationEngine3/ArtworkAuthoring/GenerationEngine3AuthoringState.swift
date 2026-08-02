//
//  GenerationEngine3AuthoringState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework authoring state.
//
//  Explicit authored execution readiness signalling. Not Region Construction
//  lifecycle ownership and not Publication Readiness.
//

import Foundation

/// Explicit authored execution state for one Artwork Representation.
///
/// Makes representation progression reviewable so Region Construction does not
/// inherit false readiness. This type does not construct regions or advance
/// Canonical Artwork Model lifecycle.
nonisolated enum GenerationEngine3AuthoringState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Representation is incomplete; not a stable Region Construction input.
    case incomplete

    /// Representation is coherent but not yet signalling construction readiness.
    case coherent

    /// Representation is construction-ready for Region Construction consumption.
    case constructionReady

    /// Representation voided by intentional re-planning / re-authoring until rewritten.
    case invalidated
}
