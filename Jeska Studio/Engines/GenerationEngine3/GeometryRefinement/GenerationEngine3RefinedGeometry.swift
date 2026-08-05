//
//  GenerationEngine3RefinedGeometry.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework representation record.
//
//  Organised Geometry Refinement Decisions forming one coherent Refined Geometry.
//  Does not perform refinement, construct regions, evaluate paintability,
//  validate quality, or produce generation behaviour.
//

import Foundation

/// Organised Refined Geometry assembled from a Geometry Refinement Decision Collection.
///
/// Answers only how Geometry Refinement Decisions are organised as one coherent
/// Refined Geometry for Paintability Evaluation. Does not perform refinement
/// strategies, mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3RefinedGeometry: Sendable, Hashable, Codable {
    /// Domain that owns Refined Geometry.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Shared lineage context preserved from the Geometry Refinement Decision Collection.
    let context: GenerationEngine3GeometryRefinementDecisionContext

    /// Refined Geometry group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3GeometryRefinementDecisionGroup]

    /// Geometry Refinement Decisions that populate and explain this Refined Geometry.
    ///
    /// Flattened from `groups` in group order when groups are present,
    /// otherwise the supplied collection. Same decision records — not newly created.
    let decisions: GenerationEngine3GeometryRefinementDecisionCollection

    /// Aggregate Geometry Refinement Confidence for this Refined Geometry.
    let refinementConfidence: GenerationEngine3GeometryRefinementConfidence

    /// Explicit refined geometric state for this Refined Geometry.
    let refinementState: GenerationEngine3GeometryRefinementState

    /// Creates Refined Geometry from organised Geometry Refinement Decision groups.
    ///
    /// Fail-closed when any group decision context does not match the
    /// Refined Geometry context. Does not create new Geometry Refinement Decisions.
    init(
        context: GenerationEngine3GeometryRefinementDecisionContext,
        groups: [GenerationEngine3GeometryRefinementDecisionGroup],
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState
    ) throws {
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .geometryRefinement,
                        kind: .ownershipViolation,
                        detail: "Refined Geometry context does not match Geometry Refinement Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.init(
            context: context,
            groups: groups,
            decisions: collection,
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    /// Creates Refined Geometry from an existing Geometry Refinement Decision Collection.
    ///
    /// When every decision classifies into a Refined Geometry group, organises
    /// groups deterministically. Otherwise stores an empty group list and keeps
    /// the supplied collection (framework-compatible flat Refined Geometry).
    /// Fail-closed when the collection context does not match.
    init(
        context: GenerationEngine3GeometryRefinementDecisionContext,
        decisions: GenerationEngine3GeometryRefinementDecisionCollection,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Refined Geometry context does not match Geometry Refinement Decision collection context."
            )
        }

        let allClassifiable = decisions.ordered.allSatisfy {
            GenerationEngine3RefinedGeometryGroupKind.classifying($0) != nil
        }

        if allClassifiable, !decisions.isEmpty {
            let groups = try Self.organise(
                decisions: decisions.ordered,
                includedGroups: GenerationEngine3RefinedGeometryGroupKind.geometryRefinementDomainGroups
            )
            try self.init(
                context: context,
                groups: groups,
                refinementConfidence: refinementConfidence,
                refinementState: refinementState
            )
        } else {
            self.init(
                context: context,
                groups: [],
                decisions: decisions,
                refinementConfidence: refinementConfidence,
                refinementState: refinementState
            )
        }
    }

    /// Creates empty Refined Geometry for the given refinement-pass context.
    init(
        context: GenerationEngine3GeometryRefinementDecisionContext,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .ambiguous,
        refinementState: GenerationEngine3GeometryRefinementState = .incomplete
    ) {
        self.init(
            context: context,
            groups: [],
            decisions: GenerationEngine3GeometryRefinementDecisionCollection(context: context),
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    /// Designated storage initializer.
    private init(
        context: GenerationEngine3GeometryRefinementDecisionContext,
        groups: [GenerationEngine3GeometryRefinementDecisionGroup],
        decisions: GenerationEngine3GeometryRefinementDecisionCollection,
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence,
        refinementState: GenerationEngine3GeometryRefinementState
    ) {
        self.context = context
        self.groups = groups
        self.decisions = decisions
        self.refinementConfidence = refinementConfidence
        self.refinementState = refinementState
    }

    /// Refined Geometry group kinds present, in group order.
    var kinds: [GenerationEngine3RefinedGeometryGroupKind] {
        groups.map(\.kind)
    }

    /// Number of refinement decisions in this Refined Geometry.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty Refined Geometry groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this Refined Geometry contains no refinement decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order when grouped).
    var orderedDecisions: [GenerationEngine3GeometryRefinementDecision] {
        if groups.isEmpty {
            return decisions.ordered
        }
        return groups.flatMap(\.decisions)
    }

    /// Whether this Refined Geometry preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        context.preservesRegionModelLineage(of: candidate)
    }

    /// Whether this Refined Geometry belongs to the given refinement pass.
    func belongs(to candidate: GenerationEngine3GeometryRefinementPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic Refined Geometry groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3GeometryRefinementDecision],
        includedGroups: [GenerationEngine3RefinedGeometryGroupKind]
    ) throws -> [GenerationEngine3GeometryRefinementDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3RefinedGeometryGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .contractUnmet,
                    detail: "Refined Geometry organisation could not classify Geometry Refinement Decision category into a Refined Geometry group."
                )
            }
        }

        var groups: [GenerationEngine3GeometryRefinementDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3RefinedGeometryGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3GeometryRefinementDecisionGroup(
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
        case refinementConfidence
        case refinementState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3GeometryRefinementDecisionContext.self,
            forKey: .context
        )
        let refinementConfidence = try container.decode(
            GenerationEngine3GeometryRefinementConfidence.self,
            forKey: .refinementConfidence
        )
        let refinementState = try container.decode(
            GenerationEngine3GeometryRefinementState.self,
            forKey: .refinementState
        )

        if container.contains(.groups) {
            let groups = try container.decode(
                [GenerationEngine3GeometryRefinementDecisionGroup].self,
                forKey: .groups
            )
            if !groups.isEmpty {
                try self.init(
                    context: context,
                    groups: groups,
                    refinementConfidence: refinementConfidence,
                    refinementState: refinementState
                )
                return
            }
        }

        let decisions = try container.decode(
            GenerationEngine3GeometryRefinementDecisionCollection.self,
            forKey: .decisions
        )
        try self.init(
            context: context,
            decisions: decisions,
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(refinementConfidence, forKey: .refinementConfidence)
        try container.encode(refinementState, forKey: .refinementState)
        if groups.isEmpty {
            try container.encode(decisions, forKey: .decisions)
            try container.encode(groups, forKey: .groups)
        } else {
            try container.encode(groups, forKey: .groups)
        }
    }
}
