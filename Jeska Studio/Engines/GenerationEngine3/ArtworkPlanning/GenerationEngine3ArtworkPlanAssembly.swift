//
//  GenerationEngine3ArtworkPlanAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Assembly record.
//
//  Durable organised Artwork Plan ready for Artwork Authoring. Does not
//  create Planning Decisions, build regions, modify geometry, or advance
//  lifecycle.
//

import Foundation

/// Organised Artwork Plan assembled for one planning pass.
///
/// Answers only how Planning Decisions are organised into one coherent
/// executable plan. Preserves Planning Decision lineage and Canonical
/// Artwork Model provenance identities without writing facets.
nonisolated struct GenerationEngine3ArtworkPlanAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Artwork Plan Assembly.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the plan.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded the planning decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the source Planning Decision Collection.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Planning Decision Collection.
    let context: GenerationEngine3PlanningDecisionContext

    /// Organised Artwork Plan produced by this assembly.
    let plan: GenerationEngine3ArtworkPlan

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3PlanningDecisionContext,
        plan: GenerationEngine3ArtworkPlan
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.plan = plan
    }

    /// Plan-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtworkPlanGroupKind] {
        plan.kinds
    }

    /// All assembled decisions flattened in group order.
    var orderedDecisions: [GenerationEngine3PlanningDecision] {
        plan.orderedDecisions
    }

    /// Total number of assembled decisions.
    var decisionCount: Int {
        plan.decisionCount
    }

    /// Number of non-empty plan groups.
    var groupCount: Int {
        plan.groupCount
    }

    /// Aggregate Planning Confidence from the assembled plan.
    var planningConfidence: GenerationEngine3PlanningConfidence {
        plan.planningConfidence
    }
}
