//
//  GenerationEngine3GeometryRefinementStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Strategy record.
//
//  Durable result of transforming a Region Model into Geometry Refinement
//  Strategy Decisions. Does not perform primary/secondary refinement, assemble
//  Refined Geometry, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Geometry Refinement Strategy for one refinement pass.
///
/// Answers only how the Region Model should be executed to produce Refined
/// Geometry. Preserves Region Model lineage through Geometry Refinement Decision
/// source-construction identifiers and refinement-pass context.
nonisolated struct GenerationEngine3GeometryRefinementStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Geometry Refinement Strategy.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded these decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Refinement pass that owns the produced Geometry Refinement Strategy Decisions.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this refinement pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Region Construction Confidence that grounded this Geometry Refinement Strategy.
    let constructionConfidence: GenerationEngine3RegionConstructionConfidence

    /// Region Construction State that grounded this Geometry Refinement Strategy.
    let constructionState: GenerationEngine3RegionConstructionState

    /// Geometry Refinement Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3GeometryRefinementStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState,
        strategyDecisions: [GenerationEngine3GeometryRefinementStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Geometry Refinement Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3GeometryRefinementDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of geometry refinement strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no geometry refinement strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Geometry Refinement Strategy kinds present, in production order.
    var kinds: [GenerationEngine3GeometryRefinementStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
