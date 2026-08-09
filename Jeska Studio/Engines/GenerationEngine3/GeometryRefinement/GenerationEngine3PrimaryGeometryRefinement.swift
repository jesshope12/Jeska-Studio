//
//  GenerationEngine3PrimaryGeometryRefinement.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Geometry Refinement record.
//
//  Durable result of transforming Geometry Refinement Strategy into Primary
//  Geometry Refinement Decisions — the initial refined geometry authorship for
//  the pass. Does not perform secondary refinement, assemble final Refined
//  Geometry, evaluate paintability, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Primary Geometry Refinement for one refinement pass.
///
/// Answers only how primary region geometry should be refined. Preserves
/// Region Model lineage through Geometry Refinement Decision
/// source-construction identifiers, and Geometry Refinement Strategy lineage
/// through source strategy decision identifiers.
///
/// This is the initial authoritative refined-geometry authorship result for the
/// pass. Completion, consolidation, and evaluation-ready publication are owned
/// by Refined Geometry Assembly.
nonisolated struct GenerationEngine3PrimaryGeometryRefinement: Sendable, Hashable, Codable {
    /// Domain that owns Primary Geometry Refinement.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Admitted Source Identity providing provenance for the primary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded these decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Refinement pass that owns the produced Primary Geometry Refinement Decisions.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this refinement pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Region Construction Confidence that grounded this Primary Geometry Refinement.
    let constructionConfidence: GenerationEngine3RegionConstructionConfidence

    /// Region Construction State that grounded this Primary Geometry Refinement.
    let constructionState: GenerationEngine3RegionConstructionState

    /// Primary Geometry Refinement Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryGeometryRefinementDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState,
        primaryDecisions: [GenerationEngine3PrimaryGeometryRefinementDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Geometry Refinement Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3GeometryRefinementDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary geometry refinement decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary geometry refinement decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Geometry Refinement kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryGeometryRefinementKind] {
        primaryDecisions.map(\.kind)
    }
}
