//
//  GenerationEngine3RegionDensityPlanning.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Density Planning record.
//
//  Durable result of transforming Artistic Intent into Region Density Planning
//  Decisions while respecting Preservation, Simplification, and Detail
//  Planning. Does not create regions, assemble a full Artwork Plan, or
//  perform Artwork Authoring.
//

import Foundation

/// Durable record of successful Region Density Planning for one planning pass.
///
/// Answers only how region density should vary across the artwork. Preserves
/// Artistic Intent lineage through Planning Decision source-finding
/// identifiers and planning-pass context.
nonisolated struct GenerationEngine3RegionDensityPlanning: Sendable, Hashable, Codable {
    /// Domain that owns Region Density Planning.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the plan decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded these decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the produced Region Density Planning Decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Region Density Planning Decisions produced in deterministic order.
    let densityDecisions: [GenerationEngine3RegionDensityPlanningDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        densityDecisions: [GenerationEngine3RegionDensityPlanningDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.densityDecisions = densityDecisions
    }

    /// Underlying Artwork Plan Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PlanningDecision] {
        densityDecisions.map(\.decision)
    }

    /// Number of region-density planning decisions produced.
    var count: Int { densityDecisions.count }

    /// Whether no region-density planning decisions were produced.
    var isEmpty: Bool { densityDecisions.isEmpty }

    /// Region Density Planning kinds present, in production order.
    var kinds: [GenerationEngine3RegionDensityPlanningKind] {
        densityDecisions.map(\.kind)
    }
}
