//
//  GenerationEngine3ArtworkRepresentation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework representation record.
//
//  Organised Authoring Decisions forming one coherent authored execution
//  representation. Does not perform authoring, write facets, produce regions,
//  geometry, paintability, or generation behaviour.
//

import Foundation

/// Organised Artwork Representation assembled from an Authoring Decision Collection.
///
/// Answers only how Authoring Decisions are organised as one coherent
/// Artwork Representation for Region Construction. Does not perform authoring
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3ArtworkRepresentation: Sendable, Hashable, Codable {
    /// Domain that owns the Artwork Representation.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Shared lineage context preserved from the Authoring Decision Collection.
    let context: GenerationEngine3AuthoringDecisionContext

    /// Authoring Decisions that populate and explain this Artwork Representation.
    let decisions: GenerationEngine3AuthoringDecisionCollection

    /// Aggregate Authoring Confidence for this representation.
    let authoringConfidence: GenerationEngine3AuthoringConfidence

    /// Explicit authored execution state for this representation.
    let authoringState: GenerationEngine3AuthoringState

    /// Creates an Artwork Representation from an existing Authoring Decision Collection.
    ///
    /// Fail-closed when the collection context does not match the representation
    /// context. Does not create new Authoring Decisions.
    init(
        context: GenerationEngine3AuthoringDecisionContext,
        decisions: GenerationEngine3AuthoringDecisionCollection,
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Artwork Representation context does not match Authoring Decision collection context."
            )
        }

        self.context = context
        self.decisions = decisions
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
    }

    /// Creates an empty Artwork Representation for the given authoring-pass context.
    init(
        context: GenerationEngine3AuthoringDecisionContext,
        authoringConfidence: GenerationEngine3AuthoringConfidence = .ambiguous,
        authoringState: GenerationEngine3AuthoringState = .incomplete
    ) {
        self.context = context
        self.decisions = GenerationEngine3AuthoringDecisionCollection(context: context)
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
    }

    /// Number of authoring decisions in this representation.
    var decisionCount: Int {
        decisions.count
    }

    /// Whether this representation contains no authoring decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order.
    var orderedDecisions: [GenerationEngine3AuthoringDecision] {
        decisions.ordered
    }

    /// Whether this representation preserves lineage to the given Artwork Planning pass.
    func preservesArtworkPlanLineage(
        of candidate: GenerationEngine3ArtworkPlanningPassIdentity
    ) -> Bool {
        context.preservesArtworkPlanLineage(of: candidate)
    }

    /// Whether this representation belongs to the given authoring pass.
    func belongs(to candidate: GenerationEngine3ArtworkAuthoringPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case decisions
        case authoringConfidence
        case authoringState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3AuthoringDecisionContext.self,
            forKey: .context
        )
        let decisions = try container.decode(
            GenerationEngine3AuthoringDecisionCollection.self,
            forKey: .decisions
        )
        let authoringConfidence = try container.decode(
            GenerationEngine3AuthoringConfidence.self,
            forKey: .authoringConfidence
        )
        let authoringState = try container.decode(
            GenerationEngine3AuthoringState.self,
            forKey: .authoringState
        )
        try self.init(
            context: context,
            decisions: decisions,
            authoringConfidence: authoringConfidence,
            authoringState: authoringState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(decisions, forKey: .decisions)
        try container.encode(authoringConfidence, forKey: .authoringConfidence)
        try container.encode(authoringState, forKey: .authoringState)
    }
}
