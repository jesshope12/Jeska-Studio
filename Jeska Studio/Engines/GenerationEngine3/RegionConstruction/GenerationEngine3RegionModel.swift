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

    /// Region Model group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3RegionConstructionDecisionGroup]

    /// Region Construction Decisions that populate and explain this Region Model.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3RegionConstructionDecisionCollection

    /// Aggregate Region Construction Confidence for this Region Model.
    let constructionConfidence: GenerationEngine3RegionConstructionConfidence

    /// Explicit constructed structural state for this Region Model.
    let constructionState: GenerationEngine3RegionConstructionState

    /// Creates a Region Model from organised Region Construction Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Region Model context. Does not create new Region Construction Decisions.
    init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        groups: [GenerationEngine3RegionConstructionDecisionGroup],
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState
    ) throws {
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .regionConstruction,
                        kind: .ownershipViolation,
                        detail: "Region Model context does not match Region Construction Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            constructionConfidence: constructionConfidence,
            constructionState: constructionState
        )
    }

    /// Creates a Region Model from an existing Region Construction Decision Collection.
    ///
    /// When every decision classifies into a Region Model group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Region Model).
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

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3RegionModelGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                constructionConfidence: constructionConfidence,
                constructionState: constructionState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                constructionConfidence: constructionConfidence,
                constructionState: constructionState
            )
        }
    }

    /// Creates an empty Region Model for the given construction-pass context.
    init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .ambiguous,
        constructionState: GenerationEngine3RegionConstructionState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3RegionConstructionDecisionCollection(context: context),
            constructionConfidence: constructionConfidence,
            constructionState: constructionState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3RegionConstructionDecisionContext,
        groups: [GenerationEngine3RegionConstructionDecisionGroup],
        decisions: GenerationEngine3RegionConstructionDecisionCollection,
        constructionConfidence: GenerationEngine3RegionConstructionConfidence,
        constructionState: GenerationEngine3RegionConstructionState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.constructionConfidence = constructionConfidence
        self.constructionState = constructionState
    }

    /// Region Model group kinds present, in group order.
    var kinds: [GenerationEngine3RegionModelGroupKind] {
        groups.map(\.kind)
    }

    /// Number of construction decisions in this Region Model.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Region Model groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Region Model contains no construction decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3RegionConstructionDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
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

    /// Organises decisions into deterministic Region Model groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3RegionConstructionDecision],
        includedGroups: [GenerationEngine3RegionModelGroupKind]
    ) throws -> [GenerationEngine3RegionConstructionDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3RegionModelGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Region Model organisation could not classify Region Construction Decision descriptor lineage into a Region Model group."
                )
            }
        }

        var groups: [GenerationEngine3RegionConstructionDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3RegionModelGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3RegionConstructionDecisionGroup(
                kind: kind,
                decisions: members
            )
            groups.append(group)
        }
        return groups
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case groups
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
        let constructionConfidence = try container.decode(
            GenerationEngine3RegionConstructionConfidence.self,
            forKey: .constructionConfidence
        )
        let constructionState = try container.decode(
            GenerationEngine3RegionConstructionState.self,
            forKey: .constructionState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3RegionConstructionDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    constructionConfidence: constructionConfidence,
                    constructionState: constructionState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3RegionConstructionDecisionCollection.self,
            forKey: .decisions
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
        try container.encode(constructionConfidence, forKey: .constructionConfidence)
        try container.encode(constructionState, forKey: .constructionState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
