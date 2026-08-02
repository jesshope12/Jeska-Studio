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
/// Answers only how Planning Decisions are represented as one coherent
/// Artwork Plan for Artwork Authoring. Does not perform planning strategies,
/// mutate Canonical Artwork Model facets, or advance lifecycle.
nonisolated struct GenerationEngine3ArtworkPlan: Sendable, Hashable, Codable {
    /// Domain that owns the Artwork Plan.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Shared lineage context preserved from the Planning Decision Collection.
    let context: GenerationEngine3PlanningDecisionContext

    /// Planning Decisions that populate and explain this Artwork Plan.
    let decisions: GenerationEngine3PlanningDecisionCollection

    /// Aggregate Planning Confidence for this plan representation.
    ///
    /// Caller-supplied plan-level certainty. Does not invent decisions or
    /// execute planning strategies.
    let planningConfidence: GenerationEngine3PlanningConfidence

    /// Creates an Artwork Plan from an existing Planning Decision Collection.
    ///
    /// Fail-closed when the collection context does not match the plan context.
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

        self.context = context
        self.decisions = decisions
        self.planningConfidence = planningConfidence
    }

    /// Creates an empty Artwork Plan for the given planning-pass context.
    init(
        context: GenerationEngine3PlanningDecisionContext,
        planningConfidence: GenerationEngine3PlanningConfidence = .ambiguous
    ) {
        self.context = context
        self.decisions = GenerationEngine3PlanningDecisionCollection(context: context)
        self.planningConfidence = planningConfidence
    }

    /// Number of planning decisions in this plan.
    var decisionCount: Int {
        decisions.count
    }

    /// Whether this plan contains no planning decisions.
    var isEmpty: Bool {
        decisions.isEmpty
    }

    /// Decisions in deterministic collection order.
    var orderedDecisions: [GenerationEngine3PlanningDecision] {
        decisions.ordered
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
}
