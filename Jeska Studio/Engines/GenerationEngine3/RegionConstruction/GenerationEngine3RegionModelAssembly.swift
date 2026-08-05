//
//  GenerationEngine3RegionModelAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Assembly record.
//
//  Durable organised Region Model ready for Geometry Refinement.
//  Does not create Region Construction Decisions, refine geometry, evaluate
//  paintability, or advance lifecycle.
//

import Foundation

/// Organised Region Model assembled for one construction pass.
///
/// Answers only how Region Construction Decisions are organised into one
/// coherent Region Model. Preserves Region Construction Decision lineage and
/// Canonical Artwork Model provenance identities without writing facets.
nonisolated struct GenerationEngine3RegionModelAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Region Model Assembly.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Admitted Source Identity providing provenance for the Region Model.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation grounded construction.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Construction pass that owns the source Region Construction Decision Collection.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Region Construction Decision Collection.
    let context: GenerationEngine3RegionConstructionDecisionContext

    /// Organised Region Model produced by this assembly.
    let regionModel: GenerationEngine3RegionModel

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3RegionConstructionDecisionContext,
        regionModel: GenerationEngine3RegionModel
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.regionModel = regionModel
    }

    /// Region Model group kinds present, in group order.
    var kinds: [GenerationEngine3RegionModelGroupKind] {
        regionModel.kinds
    }

    /// All assembled decisions flattened in group order.
    var orderedDecisions: [GenerationEngine3RegionConstructionDecision] {
        regionModel.orderedDecisions
    }

    /// Total number of assembled decisions.
    var decisionCount: Int {
        regionModel.decisionCount
    }

    /// Number of non-empty Region Model groups.
    var groupCount: Int {
        regionModel.groupCount
    }

    /// Aggregate Region Construction Confidence from the assembled Region Model.
    var constructionConfidence: GenerationEngine3RegionConstructionConfidence {
        regionModel.constructionConfidence
    }

    /// Region Construction State from the assembled Region Model.
    var constructionState: GenerationEngine3RegionConstructionState {
        regionModel.constructionState
    }
}
