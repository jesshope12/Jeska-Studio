//
//  GenerationEngine3PlanningDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework category vocabulary.
//
//  Categories are defined by ARTWORK_PLANNING_ARCHITECTURE.md output
//  concepts. This type does not perform planning, produce regions, or
//  author geometry.
//

import Foundation

/// Architectural category of one Planning Decision record.
///
/// Category meaning is defined by `ARTWORK_PLANNING_ARCHITECTURE.md`.
/// Cases name planning-decision families only — they are not planning
/// algorithms, strategy executors, or region/geometry commitments.
nonisolated enum GenerationEngine3PlanningDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Detail Strategy decisions — intended detail distribution.
    case detail

    /// Simplification Strategy decisions — where complexity may later calm.
    case simplification

    /// Preservation Strategy decisions — what authorship must protect.
    case preservation

    /// Region Density Strategy decisions — intended region-budget posture.
    case regionDensity

    /// Execution-priority decisions for later authoring trade-offs.
    case executionPriority

    /// Plan-level Palette Strategy decisions — colour economy posture.
    case palette

    /// Planning Confidence markers as decision content.
    case confidence
}
