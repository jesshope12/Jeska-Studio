//
//  GenerationEngine3ArtworkPlan.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework plan record.
//
//  Organised Planning Decisions forming one coherent executable blueprint
//  representation. Does not perform planning, write facets, produce regions,
//  geometry, or Artwork Authoring.
//

import Foundation

/// Organised Artwork Plan assembled from a Planning Decision Collection.
///
/// Answers only how Planning Decisions are organised as one coherent
/// Artwork Plan for Artwork Authoring. Does not perform planning strategies,
/// mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3ArtworkPlan: Sendable, Hashable, Codable {
    /// Domain that owns the Artwork Plan.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Shared lineage context preserved from the Planning Decision Collection.
    let context: GenerationEngine3PlanningDecisionContext

    /// Plan-group kinds organised in deterministic policy order.
    let groups: [GenerationEngine3PlanningDecisionGroup]

    /// Planning Decisions that populate and explain this Artwork Plan.
    ///
    /// Flattened from `groups` in group order, preserving within-group
    /// deterministic ordering. Same decision records — not newly created.
    let decisions: GenerationEngine3PlanningDecisionCollection

    /// Aggregate Planning Confidence for this plan representation.
    let planningConfidence: GenerationEngine3PlanningConfidence

    /// Creates an Artwork Plan from organised planning-decision groups.
    ///
    /// Fail-closed when any group decision context does not match the plan
    /// context. Does not create new Planning Decisions.
    init(
        context: GenerationEngine3PlanningDecisionContext,
        groups: [GenerationEngine3PlanningDecisionGroup],
        planningConfidence: GenerationEngine3PlanningConfidence
    ) throws {
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        for group in groups {
            for decision in group.decisions {
                guard decision.context == context else {
                    throw GenerationEngine3ContractError(
                        domain: .artworkPlanning,
                        kind: .ownershipViolation,
                        detail: "Artwork Plan context does not match Planning Decision context in group \(group.kind.rawValue)."
                    )
                }
                try collection.append(decision)
            }
        }

        self.context = context
        self.groups = groups
        self.decisions = collection
        self.planningConfidence = planningConfidence
    }

    /// Creates an Artwork Plan from an existing Planning Decision Collection.
    ///
    /// Organises decisions into plan groups by category. Fail-closed when the
    /// collection context does not match the plan context, or when a decision
    /// category cannot be classified into a plan group.
    init(
        context: GenerationEngine3PlanningDecisionContext,
        decisions: GenerationEngine3PlanningDecisionCollection,
        planningConfidence: GenerationEngine3PlanningConfidence
    ) throws {
        guard decisions.context == context else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Artwork Plan context does not match Planning Decision collection context."
            )
        }

        let groups = try Self.organise(
            decisions: decisions.ordered,
            includedGroups: GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups
        )
        try self.init(
            context: context,
            groups: groups,
            planningConfidence: planningConfidence
        )
    }

    /// Creates an empty Artwork Plan for the given planning-pass context.
    init(
        context: GenerationEngine3PlanningDecisionContext,
        planningConfidence: GenerationEngine3PlanningConfidence = .ambiguous
    ) {
        self.context = context
        self.groups = []
        self.decisions = GenerationEngine3PlanningDecisionCollection(context: context)
        self.planningConfidence = planningConfidence
    }

    /// Plan-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtworkPlanGroupKind] {
        groups.map(\.kind)
    }

    /// Number of planning decisions in this plan.
    var decisionCount: Int {
        decisions.count
    }

    /// Number of non-empty plan groups.
    var groupCount: Int {
        groups.count
    }

    /// Whether this plan contains no planning decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order (group order, then within-group).
    var orderedDecisions: [GenerationEngine3PlanningDecision] {
        groups.flatMap(\.decisions)
    }

    /// Whether this plan preserves lineage to the given Artistic Interpretation pass.
    func preservesArtisticIntentLineage(
        of candidate: GenerationEngine3ArtisticInterpretationPassIdentity
    ) -> Bool {
        context.preservesArtisticIntentLineage(of: candidate)
    }

    /// Whether this plan belongs to the given planning pass.
    func belongs(to candidate: GenerationEngine3ArtworkPlanningPassIdentity) -> Bool {
        context.belongs(to: candidate)
    }

    /// Organises decisions into deterministic plan groups without creating decisions.
    ///
    /// Empty included groups are omitted. Unclassifiable decisions fail closed.
    static func organise(
        decisions: [GenerationEngine3PlanningDecision],
        includedGroups: [GenerationEngine3ArtworkPlanGroupKind]
    ) throws -> [GenerationEngine3PlanningDecisionGroup] {
        for decision in decisions {
            guard GenerationEngine3ArtworkPlanGroupKind.classifying(decision) != nil else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Artwork Plan organisation could not classify Planning Decision category \(decision.category.rawValue) into a plan group."
                )
            }
        }

        var groups: [GenerationEngine3PlanningDecisionGroup] = []
        for kind in includedGroups {
            let members = decisions.filter {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3PlanningDecisionGroup(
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
        case planningConfidence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(
            GenerationEngine3PlanningDecisionContext.self,
            forKey: .context
        )
        let groups = try container.decode(
            [GenerationEngine3PlanningDecisionGroup].self,
            forKey: .groups
        )
        let planningConfidence = try container.decode(
            GenerationEngine3PlanningConfidence.self,
            forKey: .planningConfidence
        )
        try self.init(
            context: context,
            groups: groups,
            planningConfidence: planningConfidence
        )
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(groups, forKey: .groups)
        try container.encode(planningConfidence, forKey: .planningConfidence)
    }
}
