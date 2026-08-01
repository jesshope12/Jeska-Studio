//
//  GenerationEngine3VisualEvidenceCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Framework category vocabulary.
//
//  Categories are defined by VISUAL_EVIDENCE_MODEL.md. This type does not
//  perform analysis, create Artistic Findings, or author artwork.
//

import Foundation

/// Architectural category of one Visual Evidence record.
///
/// Category meaning is defined by `VISUAL_EVIDENCE_MODEL.md`. Cases name
/// evidence families only — they are not extraction or analysis algorithms.
nonisolated enum GenerationEngine3VisualEvidenceCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed organisation of major forms, masses, and separations.
    case structural

    /// Observed colour organisation (not palette commitment).
    case colour

    /// Observed spatial arrangement and depth / layering cues.
    case spatial

    /// Observed transition and edge character (not authored Boundaries).
    case boundary

    /// Observed continuity and discontinuity cues.
    case continuity

    /// Observed surface character and patterning.
    case texture

    /// Observed gradual tone / colour / value transitions.
    case gradient

    /// Observed prominence and attention-drawing character.
    case saliency

    /// Observed likeness and affinity among parts.
    case similarity

    /// Observed nesting and containment suggestions.
    case hierarchical

    /// Observed size relationships and multi-scale organisation.
    case scale

    /// Explicit certainty / weakness markers as evidence content.
    case confidence

    /// Run-level evidence-body integrity status as evidence content.
    case integrity
}
