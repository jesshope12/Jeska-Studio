//
//  GenerationEngine3PreservationPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Preservation Planning record.
//
//  Durable result of transforming Artistic Intent into Preservation Planning
//  Decisions. Does not simplify artwork, assemble a full Artwork Plan, or
//  perform Artwork Authoring.
//

import Foundation

/// Durable record of successful Preservation Planning for one planning pass.
///
/// Answers only what artistic elements must be preserved during authoring.
/// Preserves Artistic Intent lineage through Planning Decision
/// source-finding identifiers and planning-pass context.
nonisolated struct GenerationEngine3PreservationPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Preservation Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the plan decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded these decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the produced Preservation Planning Decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Preservation Planning Decisions produced in deterministic order.
    let preservationDecisions: [GenerationEngine3PreservationPlanningDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        preservationDecisions: [GenerationEngine3PreservationPlanningDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.preservationDecisions = preservationDecisions
    }

    /// Underlying Artwork Plan Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PlanningDecision] {
        preservationDecisions.map(\.decision)
    }

    /// Number of preservation planning decisions produced.
    var count: Int { preservationDecisions.count }

    /// Whether no preservation planning decisions were produced.
    var isEmpty: Bool { preservationDecisions.isEmpty }

    /// Preservation Planning kinds present, in production order.
    var kinds: [GenerationEngine3PreservationPlanningKind] {
        preservationDecisions.map(\.kind)
    }
}
