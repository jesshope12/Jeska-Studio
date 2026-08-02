//
//  GenerationEngine3DetailPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Planning record.
//
//  Durable result of transforming Artistic Intent into Detail Planning
//  Decisions while respecting Preservation and Simplification Planning.
//  Does not determine region density, assemble a full Artwork Plan, or
//  perform Artwork Authoring.
//

import Foundation

/// Durable record of successful Detail Planning for one planning pass.
///
/// Answers only where artistic detail should be concentrated. Preserves
/// Artistic Intent lineage through Planning Decision source-finding
/// identifiers and planning-pass context.
nonisolated struct GenerationEngine3DetailPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Detail Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the plan decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded these decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the produced Detail Planning Decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Detail Planning Decisions produced in deterministic order.
    let detailDecisions: [GenerationEngine3DetailPlanningDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        detailDecisions: [GenerationEngine3DetailPlanningDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.detailDecisions = detailDecisions
    }

    /// Underlying Artwork Plan Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PlanningDecision] {
        detailDecisions.map(\.decision)
    }

    /// Number of detail planning decisions produced.
    var count: Int { detailDecisions.count }

    /// Whether no detail planning decisions were produced.
    var isEmpty: Bool { detailDecisions.isEmpty }

    /// Detail Planning kinds present, in production order.
    var kinds: [GenerationEngine3DetailPlanningKind] {
        detailDecisions.map(\.kind)
    }
}
