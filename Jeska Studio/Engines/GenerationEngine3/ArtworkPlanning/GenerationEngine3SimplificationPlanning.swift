//
//  GenerationEngine3SimplificationPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Simplification Planning record.
//
//  Durable result of transforming Artistic Intent into Simplification Planning
//  Decisions while respecting Preservation Planning. Does not allocate detail,
//  assemble a full Artwork Plan, or perform Artwork Authoring.
//

import Foundation

/// Durable record of successful Simplification Planning for one planning pass.
///
/// Answers only what artistic elements may be simplified without violating
/// the preservation strategy. Preserves Artistic Intent lineage through
/// Planning Decision source-finding identifiers and planning-pass context.
nonisolated struct GenerationEngine3SimplificationPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Simplification Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the plan decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded these decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the produced Simplification Planning Decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Simplification Planning Decisions produced in deterministic order.
    let simplificationDecisions: [GenerationEngine3SimplificationPlanningDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        simplificationDecisions: [GenerationEngine3SimplificationPlanningDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.simplificationDecisions = simplificationDecisions
    }

    /// Underlying Artwork Plan Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PlanningDecision] {
        simplificationDecisions.map(\.decision)
    }

    /// Number of simplification planning decisions produced.
    var count: Int { simplificationDecisions.count }

    /// Whether no simplification planning decisions were produced.
    var isEmpty: Bool { simplificationDecisions.isEmpty }

    /// Simplification Planning kinds present, in production order.
    var kinds: [GenerationEngine3SimplificationPlanningKind] {
        simplificationDecisions.map(\.kind)
    }
}
