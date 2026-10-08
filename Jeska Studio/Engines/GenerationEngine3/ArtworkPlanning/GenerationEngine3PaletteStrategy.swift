//
//  GenerationEngine3PaletteStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Palette Strategy record.
//
//  Durable result of recording plan-level Palette Strategy from Artistic
//  Intent. Does not enumerate a physical palette or realise region colour.
//

import Foundation

/// Durable record of successful Palette Strategy for one planning pass.
///
/// Answers only colour-economy, harmony, and numbering posture. Preserves
/// Artistic Intent lineage through Planning Decision source-finding
/// identifiers and planning-pass context.
nonisolated struct GenerationEngine3PaletteStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Palette Strategy.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Admitted Source Identity providing provenance for the strategy.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artistic Interpretation pass whose Intent grounded these decisions.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns the produced Palette Strategy decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this planning pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Palette Strategy decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3PaletteStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        strategyDecisions: [GenerationEngine3PaletteStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Artwork Plan Framework decisions in deterministic order.
    var decisions: [GenerationEngine3PlanningDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of palette strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no palette strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Palette Strategy kinds present, in production order.
    var kinds: [GenerationEngine3PaletteStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
