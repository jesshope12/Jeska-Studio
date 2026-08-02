//
//  GenerationEngine3DetailAuthoring.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Authoring record.
//
//  Durable result of transforming Structural Authoring into Detail Authoring
//  Decisions. Does not assemble Artwork Representation, construct regions,
//  or perform generation behaviour.
//

import Foundation

/// Durable record of successful Detail Authoring for one authoring pass.
///
/// Answers only how the detailed aspects of the Artwork Representation
/// should be authored. Preserves Artwork Plan lineage through Authoring
/// Decision source-planning identifiers, Authoring Strategy lineage through
/// source strategy decision identifiers, and Structural Authoring lineage
/// through source structural decision identifiers.
nonisolated struct GenerationEngine3DetailAuthoring: Sendable, Hashable, Codable {
    /// Domain that owns Detail Authoring.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Admitted Source Identity providing provenance for the detail decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Planning pass whose Artwork Plan grounded these decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Authoring pass that owns the produced Detail Authoring Decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this authoring pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Planning Confidence that grounded this Detail Authoring.
    let planningConfidence: GenerationEngine3PlanningConfidence

    /// Detail Authoring Decisions produced in deterministic order.
    let detailDecisions: [GenerationEngine3DetailAuthoringDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        planningConfidence: GenerationEngine3PlanningConfidence,
        detailDecisions: [GenerationEngine3DetailAuthoringDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.planningConfidence = planningConfidence
        self.detailDecisions = detailDecisions
    }

    /// Underlying Artwork Representation Framework decisions in deterministic order.
    var decisions: [GenerationEngine3AuthoringDecision] {
        detailDecisions.map(\.decision)
    }

    /// Number of detail authoring decisions produced.
    var count: Int { detailDecisions.count }

    /// Whether no detail authoring decisions were produced.
    var isEmpty: Bool { detailDecisions.isEmpty }

    /// Detail Authoring kinds present, in production order.
    var kinds: [GenerationEngine3DetailAuthoringKind] {
        detailDecisions.map(\.kind)
    }
}
