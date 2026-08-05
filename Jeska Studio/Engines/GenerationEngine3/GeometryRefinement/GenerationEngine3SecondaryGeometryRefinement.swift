//
//  GenerationEngine3SecondaryGeometryRefinement.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Geometry Refinement record.
//
//  Durable result of transforming Primary Geometry Refinement into Secondary
//  Geometry Refinement Decisions. Does not assemble Refined Geometry, evaluate
//  paintability, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Secondary Geometry Refinement for one refinement pass.
///
/// Answers only how complementary geometry should be refined around the primary
/// refined geometry. Preserves Region Model lineage through Geometry Refinement
/// Decision source-construction identifiers, Geometry Refinement Strategy lineage
/// through source strategy decision identifiers, and Primary Geometry Refinement
/// lineage through source primary decision identifiers.
nonisolated struct GenerationEngine3SecondaryGeometryRefinement: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Geometry Refinement.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded these decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Refinement pass that owns the produced Secondary Geometry Refinement Decisions.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this refinement pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Region Construction Confidence that grounded this Secondary Geometry Refinement.
    let constructionConfidence: GenerationEngine3RegionConstructionConfidence

    /// Region Construction State that grounded this Secondary Geometry Refinement.
    let constructionState: GenerationEngine3RegionConstructionState

    /// Secondary Geometry Refinement Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryGeometryRefinementDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState,
        secondaryDecisions: [GenerationEngine3SecondaryGeometryRefinementDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Geometry Refinement Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3GeometryRefinementDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary geometry refinement decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary geometry refinement decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Geometry Refinement kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryGeometryRefinementKind] {
        secondaryDecisions.map(\.kind)
    }
}
