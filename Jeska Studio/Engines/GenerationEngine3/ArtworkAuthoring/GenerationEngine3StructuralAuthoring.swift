//
//  GenerationEngine3StructuralAuthoring.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Authoring record.
//
//  Durable result of transforming Authoring Strategy into Structural Authoring
//  Decisions. Does not author fine detail, assemble Artwork Representation,
//  construct regions, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Structural Authoring for one authoring pass.
///
/// Answers only how the structural framework of the Artwork Representation
/// should be authored. Preserves Artwork Plan lineage through Authoring
/// Decision source-planning identifiers, and Authoring Strategy lineage
/// through source strategy decision identifiers.
nonisolated struct GenerationEngine3StructuralAuthoring: Sendable, Hashable, Codable {
    /// Domain that owns Structural Authoring.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Admitted Source Identity providing provenance for the structural decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Planning pass whose Artwork Plan grounded these decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Authoring pass that owns the produced Structural Authoring Decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this authoring pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Planning Confidence that grounded this Structural Authoring.
    let planningConfidence: GenerationEngine3PlanningConfidence

    /// Structural Authoring Decisions produced in deterministic order.
    let structuralDecisions: [GenerationEngine3StructuralAuthoringDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        planningConfidence: GenerationEngine3PlanningConfidence,
        structuralDecisions: [GenerationEngine3StructuralAuthoringDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.planningConfidence = planningConfidence
        self.structuralDecisions = structuralDecisions
    }

    /// Underlying Artwork Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AuthoringDecision] {
        structuralDecisions.map(\.decision)
    }

    /// Number of structural authoring decisions produced.
    var count: Int { structuralDecisions.count }

    /// Whether no structural authoring decisions were produced.
    var isEmpty: Bool { structuralDecisions.isEmpty }

    /// Structural Authoring kinds present, in production order.
    var kinds: [GenerationEngine3StructuralAuthoringKind] {
        structuralDecisions.map(\.kind)
    }
}
