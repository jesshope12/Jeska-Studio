//
//  GenerationEngine3ArtisticFindingCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Findings Framework category vocabulary.
//
//  Categories are defined by ARTISTIC_INTERPRETATION_ARCHITECTURE.md output
//  concepts. This type does not perform interpretation, produce Artistic
//  Intent, or author artwork.
//

import Foundation

/// Architectural category of one Artistic Finding record.
///
/// Category meaning is defined by `ARTISTIC_INTERPRETATION_ARCHITECTURE.md`.
/// Cases name finding families only — they are not interpretation algorithms
/// and not Artwork Plan commitments.
nonisolated enum GenerationEngine3ArtisticFindingCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Artistic significance judgements grounded in Visual Evidence.
    case significance

    /// Preservation Intent findings — what must be protected.
    case preservation

    /// Simplification Intent findings — where complexity may later be calmed.
    case simplification

    /// Detail Intent findings — essential versus releasable detail.
    case detail

    /// Structural Importance findings — hierarchy among evidenced structures.
    case structuralImportance

    /// Emphasis / de-emphasis posture for painter-facing attention.
    case emphasis

    /// Fidelity / readability posture relative to artistic intent of the source.
    case fidelity

    /// Interpretation Confidence markers as finding content.
    case confidence
}
