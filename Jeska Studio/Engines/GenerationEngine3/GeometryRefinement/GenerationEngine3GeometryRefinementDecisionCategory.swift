//
//  GenerationEngine3GeometryRefinementDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework category vocabulary.
//
//  Categories are defined by GEOMETRY_REFINEMENT_ARCHITECTURE.md output
//  concepts. This type does not perform Geometry Refinement, construct
//  regions, or evaluate paintability.
//

import Foundation

/// Architectural category of one Geometry Refinement Decision record.
///
/// Category meaning is defined by `GEOMETRY_REFINEMENT_ARCHITECTURE.md`.
/// Cases name refinement-decision families only — they are not refinement
/// algorithms, region constructors, or paintability evaluations.
nonisolated enum GenerationEngine3GeometryRefinementDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Painter-facing geometry form improvement under Region Model lineage.
    case geometryForm

    /// Boundary geometry-bearing quality improvement between neighbouring regions.
    case boundaryQuality

    /// Region extent and separation readability improvement.
    case regionReadability

    /// Lawful topological currency updates required for refined geometric integrity.
    case topologicalCurrency

    /// Region identity continuity preservation, or explicit lawful succession.
    case identityContinuity

    /// Refinement sequencing, priority, and order posture under Region Model lineage.
    case refinementPriority

    /// Geometry Refinement Confidence markers as decision content.
    case confidence
}
