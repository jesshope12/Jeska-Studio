//
//  GenerationEngine3ObservationCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework category vocabulary.
//
//  Categories align with the Visual Evidence Model so future evidence
//  structuring can consume observations without inventing a second vocabulary.
//  This type does not perform analysis or create Visual Evidence.
//

import Foundation

/// Architectural category of one Scene Understanding observation.
///
/// Category meaning is defined by `VISUAL_EVIDENCE_MODEL.md`. Cases name
/// observational families only — they are not extraction algorithms.
nonisolated enum GenerationEngine3ObservationCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Major forms, masses, and separations.
    case structural

    /// Colour organisation of the source (not palette commitment).
    case colour

    /// Spatial arrangement and depth / layering cues.
    case spatial

    /// Transition and edge character (not authored Boundaries).
    case boundary

    /// Continuity and discontinuity cues.
    case continuity

    /// Surface character and patterning as observation.
    case texture

    /// Gradual tone / colour / value transitions.
    case gradient

    /// Prominence and attention-drawing character.
    case saliency

    /// Likeness and affinity among observed parts.
    case similarity

    /// Nesting and containment suggestions as observation.
    case hierarchical

    /// Size relationships and multi-scale organisation.
    case scale

    /// Explicit certainty / weakness markers as observational content.
    case confidence

    /// Run-level observational integrity status as observational content.
    case integrity
}
