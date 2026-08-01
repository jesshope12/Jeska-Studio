//
//  GenerationEngine3Diagnostics.swift
//  Jeska Studio
//
//  Generation Engine 3 — diagnostics contract (non-authorship).
//

import Foundation

/// Engineering diagnostics for a Generation Engine 3 run.
///
/// Diagnostics may support authors and engineers. They must never become a
/// second export truth or substitute for validated Canonical Artwork Model facets.
nonisolated protocol GenerationEngine3Diagnostics: Sendable {
    /// Domain that produced the diagnostic.
    var domain: GenerationEngine3Domain { get }

    /// Run the diagnostic belongs to.
    var runIdentity: GenerationEngine3RunIdentity { get }

    /// Human-readable engineering detail.
    var detail: String { get }
}
