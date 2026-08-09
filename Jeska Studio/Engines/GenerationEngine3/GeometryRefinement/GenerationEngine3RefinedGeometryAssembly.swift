//
//  GenerationEngine3RefinedGeometryAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Refined Geometry Assembly record.
//
//  Durable organised Refined Geometry ready for Paintability Evaluation.
//  Does not create Geometry Refinement Decisions, refine geometry, evaluate
//  paintability, or advance Canonical Artwork Model lifecycle.
//

import Foundation

/// Organised Refined Geometry assembled for one refinement pass.
///
/// Answers only how Geometry Refinement Decisions are consolidated into one
/// coherent Refined Geometry. Preserves Geometry Refinement Decision lineage
/// and Canonical Artwork Model provenance identities without writing facets.
nonisolated struct GenerationEngine3RefinedGeometryAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Refined Geometry Assembly.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Admitted Source Identity providing provenance for the Refined Geometry.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Region Construction pass whose Region Model grounded refinement.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Refinement pass that owns the source Geometry Refinement Decision Collection.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Geometry Refinement Decision Collection.
    let context: GenerationEngine3GeometryRefinementDecisionContext

    /// Organised Refined Geometry produced by this assembly.
    let refinedGeometry: GenerationEngine3RefinedGeometry

    /// Geometry Refinement subsystem lineages consolidated, in assembly order.
    let lineageGroups: [GenerationEngine3RefinedGeometryAssemblyLineageGroup]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3GeometryRefinementDecisionContext,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        lineageGroups: [GenerationEngine3RefinedGeometryAssemblyLineageGroup]
    ) {
        self.sourceIdentity = sourceIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.refinedGeometry = refinedGeometry
        self.lineageGroups = lineageGroups
    }

    /// Assembly lineage kinds present, in consolidation order.
    var kinds: [GenerationEngine3RefinedGeometryAssemblyLineageKind] {
        lineageGroups.map(\.kind)
    }

    /// All assembled decisions flattened in lineage-group order.
    var orderedDecisions: [GenerationEngine3GeometryRefinementDecision] {
        if lineageGroups.isEmpty {
            return refinedGeometry.orderedDecisions
        }
        return lineageGroups.flatMap(\.decisions)
    }

    /// Total number of assembled decisions.
    var decisionCount: Int {
        orderedDecisions.count
    }

    /// Number of non-empty assembly lineage groups.
    var groupCount: Int {
        lineageGroups.count
    }

    /// Aggregate Geometry Refinement Confidence from the assembled Refined Geometry.
    var refinementConfidence: GenerationEngine3GeometryRefinementConfidence {
        refinedGeometry.refinementConfidence
    }

    /// Geometry Refinement State from the assembled Refined Geometry.
    var refinementState: GenerationEngine3GeometryRefinementState {
        refinedGeometry.refinementState
    }
}
