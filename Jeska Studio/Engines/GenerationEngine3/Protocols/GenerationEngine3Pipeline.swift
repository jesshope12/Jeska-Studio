//
//  GenerationEngine3Pipeline.swift
//  Jeska Studio
//
//  Generation Engine 3 — pipeline progression contract.
//

import Foundation

/// Contract for Generation Engine 3 authoring progression.
///
/// The downward architectural arrow means dependency direction, not a single
/// opaque processing chain. Domains remain independently owned and communicate
/// through the Canonical Artwork Model.
nonisolated protocol GenerationEngine3Pipeline: Sendable {
    /// Domain progression for a full authorship run.
    ///
    /// Must preserve architectural dependency order. Controlled refinement loops
    /// may re-enter earlier domains intentionally; they do not redefine this
    /// primary progression contract.
    static var domainProgression: [GenerationEngine3Domain] { get }
}
