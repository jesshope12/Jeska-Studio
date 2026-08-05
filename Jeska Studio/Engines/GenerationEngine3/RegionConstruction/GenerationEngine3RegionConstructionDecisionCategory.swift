//
//  GenerationEngine3RegionConstructionDecisionCategory.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework category vocabulary.
//
//  Categories are defined by REGION_CONSTRUCTION_ARCHITECTURE.md output
//  concepts. This type does not perform Region Construction, refine
//  geometry, or evaluate paintability.
//

import Foundation

/// Architectural category of one Region Construction Decision record.
///
/// Category meaning is defined by `REGION_CONSTRUCTION_ARCHITECTURE.md`.
/// Cases name construction-decision families only — they are not construction
/// algorithms, geometry commitments, or paintability evaluations.
nonisolated enum GenerationEngine3RegionConstructionDecisionCategory: String, Sendable, Hashable, Codable, CaseIterable {
    /// Paintable Region identity establishment under the shared Region Model.
    case regionIdentity

    /// Structural relationships among constructed regions (adjacency, hierarchy, grouping, layer).
    case structuralRelationship

    /// Boundary participation meaning established during construction.
    case boundaryParticipation

    /// Realised palette assignment under Artwork Representation lineage.
    case paletteRealisation

    /// Construction sequencing, priority, and order posture under Artwork Representation lineage.
    case constructionPriority

    /// Region Construction Confidence markers as decision content.
    case confidence
}
