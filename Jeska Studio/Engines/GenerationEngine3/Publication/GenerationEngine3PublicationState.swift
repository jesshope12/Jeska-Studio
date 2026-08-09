//
//  GenerationEngine3PublicationState.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Representation Framework publication state.
//
//  Explicit publication readiness signalling for Export. Not Annotation & Label
//  Planning ownership, not Quality Validation ownership, and not commercial /
//  store distribution authority.
//

import Foundation

/// Explicit publication state for one Publication record.
///
/// Makes publication progression reviewable so Export does not inherit false
/// readiness. This type does not perform publication transformation, write
/// package bytes, mutate Canonical Artwork Model facets, or advance lifecycle.
///
/// No framework method automatically advances state — state is passive
/// representation only.
nonisolated enum GenerationEngine3PublicationState: String, Sendable, Hashable, Codable, CaseIterable {
    /// Publication is incomplete; not a stable Export input.
    case incomplete

    /// Publication is coherent but not yet signalling Export-eligible publication readiness.
    case coherent

    /// Authoritative Publication representation is complete and suitable for Export / distribution projection to begin.
    ///
    /// Does **not** mean artwork is commercially publishable, store-ready,
    /// exported, rendered, delivered, or sold.
    /// Does **not** advance Canonical Artwork Model lifecycle to `.published`
    /// and does **not** mean a `.jeska` package (or other Export artefact) exists.
    case publicationReady

    /// Publication voided by intentional upstream re-authorship / re-planning / re-validation until rewritten.
    case invalidated
}
