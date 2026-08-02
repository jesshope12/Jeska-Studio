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

    /// Representation-group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3AuthoringDecisionGroup]

    /// Authoring Decisions that populate and explain this Artwork Representation.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3AuthoringDecisionCollection

    /// Aggregate Authoring Confidence for this representation.
    let authoringConfidence: GenerationEngine3AuthoringConfidence

    /// Explicit authored execution state for this representation.
    let authoringState: GenerationEngine3AuthoringState

    /// Creates an Artwork Representation from organised authoring-decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// representation context. Does not create new Authoring Decisions.
    init(
        context: GenerationEngine3AuthoringDecisionContext,
        groups: [GenerationEngine3AuthoringDecisionGroup],
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState
    ) throws {
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .artworkAuthoring,
                        kind: .ownershipViolation,
                        detail: "Artwork Representation context does not match Authoring Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            authoringConfidence: authoringConfidence,
            authoringState: authoringState
        )
    }

    /// Creates an Artwork Representation from an existing Authoring Decision Collection.
    ///
    /// When every decision classifies into a representation group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat representation).
    /// Fail-closed when the collection context does not match.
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

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3ArtworkRepresentationGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                authoringConfidence: authoringConfidence,
                authoringState: authoringState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                authoringConfidence: authoringConfidence,
                authoringState: authoringState
            )
        }
    }

    /// Creates an empty Artwork Representation for the given authoring-pass context.
    init(
        context: GenerationEngine3AuthoringDecisionContext,
        authoringConfidence: GenerationEngine3AuthoringConfidence = .ambiguous,
        authoringState: GenerationEngine3AuthoringState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3AuthoringDecisionCollection(context: context),
            authoringConfidence: authoringConfidence,
            authoringState: authoringState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3AuthoringDecisionContext,
        groups: [GenerationEngine3AuthoringDecisionGroup],
        decisions: GenerationEngine3AuthoringDecisionCollection,
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
    }

    /// Representation-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtworkRepresentationGroupKind] {
        groups.map(\.kind)
    }

    /// Number of authoring decisions in this representation.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty representation groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this representation contains no authoring decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3AuthoringDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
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

    /// Organises decisions into deterministic representation groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3AuthoringDecision],
        includedGroups: [GenerationEngine3ArtworkRepresentationGroupKind]
    ) throws -> [GenerationEngine3AuthoringDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3ArtworkRepresentationGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Artwork Representation organisation could not classify Authoring Decision descriptor lineage into a representation group."
                )
            }
        }

        var groups: [GenerationEngine3AuthoringDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3AuthoringDecisionGroup(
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
        case authoringConfidence
        case authoringState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3AuthoringDecisionContext.self,
            forKey: .context
        )
        let authoringConfidence = try container.decode(
            GenerationEngine3AuthoringConfidence.self,
            forKey: .authoringConfidence
        )
        let authoringState = try container.decode(
            GenerationEngine3AuthoringState.self,
            forKey: .authoringState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3AuthoringDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    authoringConfidence: authoringConfidence,
                    authoringState: authoringState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3AuthoringDecisionCollection.self,
            forKey: .decisions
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
        try container.encode(authoringConfidence, forKey: .authoringConfidence)
        try container.encode(authoringState, forKey: .authoringState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
