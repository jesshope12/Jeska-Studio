//
//  GenerationEngine3RegionModel.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework representation record.
//
//  Organised Region Construction Decisions forming one coherent Region Model.
//  Does not perform construction, refine geometry, evaluate paintability,
//  validate quality, or produce generation behaviour.
//

import Foundation

/// Organised Region Model assembled from a Region Construction Decision Collection.
///
/// Answers only how Region Construction Decisions are organised as one coherent
/// Region Model for Geometry Refinement. Does not perform construction
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3RegionModel: Sendable, Hashable, Codable {
    /// Domain that owns the Region Model.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Shared lineage context preserved from the Region Construction Decision Collection.
    let context: GenerationEngine3RegionConstructionDecisionContext

    /// Region Construction Decisions that populate and explain this Region Model.
    let decisions: GenerationEngine3RegionConstructionDecisionCollection

    /// Aggregate Region Construction Confidence for this Region Model.
    let constructionConfidence: GenerationEngine3RegionConstructionConfidence

    /// Explicit constructed structural state for this Region Model.
    let constructionState: GenerationEngine3RegionConstructionState

    /// Creates a Region Model from an existing Region Construction Decision Collection.
    ///
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        decisions: GenerationEngine3RegionConstructionDecisionCollection,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Model context does not match Region Construction Decision collection context."
            )
        }

        self.context = context
        self.decisions = decisions
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
    }

    /// Creates an empty Region Model for the given construction-pass context.
    init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .ambiguous,
        constructionState: GenerationEngine3RegionConstructionState = .incomplete
    ) {
        self.context = context
        self.decisions = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
    }

    /// Number of construction decisions in this Region Model.
    var decisionCount: Int {
        decisions.count
    }

    /// Whether this Region Model contains no construction decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order.
    var orderedDecisions: [GenerationEngine3RegionConstructionDecision] {
        decisions.ordered
    }

    /// Whether this Region Model preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        context.preservesArtworkRepresentationLineage(of: candidate)
    }

    /// Whether this Region Model belongs to the given construction pass.
    func belongs(to candidate: GenerationEngine3RegionConstructionPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case decisions
        case constructionConfidence
        case constructionState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3RegionConstructionDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            GenerationEngine3RegionConstructionDecisionCollection.self,
            forKey: .decisions
        )
        let constructionConfidence = try container.decode(
            GenerationEngine3RegionConstructionConfidence.self,
            forKey: .constructionConfidence
        )
        let constructionState = try container.decode(
            GenerationEngine3RegionConstructionState.self,
            forKey: .constructionState
        )
        try self.init(
            context: context,
            decisions: decisions,
            constructionConfidence: constructionConfidence,
            constructionState: constructionState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(decisions, forKey: .decisions)
        try container.encode(constructionConfidence, forKey: .constructionConfidence)
        try container.encode(constructionState, forKey: .constructionState)
    }
}
