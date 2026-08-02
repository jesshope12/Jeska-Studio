//
//  GenerationEngine3AuthoringStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Authoring Strategy record.
//
//  Durable result of transforming an Artwork Plan into Authoring Strategy
//  Decisions. Does not construct regions, assemble Artwork Representation,
//  or perform generation behaviour.
//

import Foundation

/// Durable record of successful Authoring Strategy for one authoring pass.
///
/// Answers only how the validated Artwork Plan should be executed.
/// Preserves Artwork Plan lineage through Authoring Decision
/// source-planning identifiers and authoring-pass context.
nonisolated struct GenerationEngine3AuthoringStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Authoring Strategy.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Planning pass whose Artwork Plan grounded these decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Authoring pass that owns the produced Authoring Strategy Decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this authoring pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Planning Confidence that grounded this Authoring Strategy.
    let planningConfidence: GenerationEngine3PlanningConfidence

    /// Authoring Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3AuthoringStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        planningConfidence: GenerationEngine3PlanningConfidence,
        strategyDecisions: [GenerationEngine3AuthoringStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.planningConfidence = planningConfidence
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Artwork Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AuthoringDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of authoring strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no authoring strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Authoring Strategy kinds present, in production order.
    var kinds: [GenerationEngine3AuthoringStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
