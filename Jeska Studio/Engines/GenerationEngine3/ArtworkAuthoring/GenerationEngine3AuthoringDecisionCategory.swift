//
//  GenerationEngine3AuthoringDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework category vocabulary.
//
//  Categories are defined by ARTWORK_AUTHORING_ARCHITECTURE.md output
//  concepts. This type does not perform authoring, construct regions, or
//  refine geometry.
//

import Foundation

/// Architectural category of one Authoring Decision record.
///
/// Category meaning is defined by `ARTWORK_AUTHORING_ARCHITECTURE.md`.
/// Cases name authoring-decision families only — they are not authoring
/// algorithms, region constructors, or geometry commitments.
nonisolated enum GenerationEngine3AuthoringDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Preservation realisation — how plan preservation posture is realised.
    case preservation

    /// Simplification realisation — how plan simplification posture is realised.
    case simplification

    /// Detail realisation — how plan detail posture is realised.
    case detail

    /// Region-density realisation — how plan density posture is realised.
    case regionDensity

    /// Execution-priority realisation — how plan execution priority is realised.
    case executionPriority

    /// Authoring Confidence markers as decision content.
    case confidence
}
