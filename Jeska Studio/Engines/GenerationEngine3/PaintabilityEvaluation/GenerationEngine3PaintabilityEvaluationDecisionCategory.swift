//
//  GenerationEngine3PaintabilityEvaluationDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Representation Framework category vocabulary.
//
//  Categories are defined by PAINTABILITY_EVALUATION_ARCHITECTURE.md output
//  concepts. This type does not perform Paintability Evaluation, refine
//  geometry, or validate quality.
//

import Foundation

/// Architectural category of one Paintability Evaluation Decision record.
///
/// Category meaning is defined by `PAINTABILITY_EVALUATION_ARCHITECTURE.md`.
/// Cases name evaluation-decision families only — they are not evaluation
/// algorithms, geometry refiners, or quality validators.
nonisolated enum GenerationEngine3PaintabilityEvaluationDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Whether a region functions as a practical painting unit.
    case regionUsability

    /// Whether a region (or part of it) can be reached and filled fairly by hand.
    case regionAccessibility

    /// Whether painters can understand where regions begin and end.
    case regionReadability

    /// Whether region form and neighbourhood support coherent freehand interaction.
    case interactionSuitability

    /// Whether refined form and boundary geometry are fair to paint against.
    case geometricPaintability

    /// Broader structural / neighbourhood / page-level painting suitability.
    case structuralPaintability

    /// Evaluation sequencing, priority, and order posture under Refined Geometry lineage.
    case evaluationPriority

    /// Paintability Evaluation Confidence markers as decision content.
    case confidence
}
