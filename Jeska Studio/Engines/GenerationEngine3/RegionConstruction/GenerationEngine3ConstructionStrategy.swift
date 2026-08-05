//
//  GenerationEngine3ConstructionStrategy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Construction Strategy record.
//
//  Durable result of transforming an Artwork Representation into Construction
//  Strategy Decisions. Does not construct primary/secondary regions, assemble
//  the Region Model, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Construction Strategy for one construction pass.
///
/// Answers only how the Artwork Representation should be executed to construct
/// the Region Model. Preserves Artwork Representation lineage through Region
/// Construction Decision source-authoring identifiers and construction-pass context.
nonisolated struct GenerationEngine3ConstructionStrategy: Sendable, Hashable, Codable {
    /// Domain that owns Construction Strategy.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Admitted Source Identity providing provenance for the strategy decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation grounded these decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Construction pass that owns the produced Construction Strategy Decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this construction pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Authoring Confidence that grounded this Construction Strategy.
    let authoringConfidence: GenerationEngine3AuthoringConfidence

    /// Authoring State that grounded this Construction Strategy.
    let authoringState: GenerationEngine3AuthoringState

    /// Construction Strategy Decisions produced in deterministic order.
    let strategyDecisions: [GenerationEngine3ConstructionStrategyDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState,
        strategyDecisions: [GenerationEngine3ConstructionStrategyDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
        self.strategyDecisions = strategyDecisions
    }

    /// Underlying Region Model Framework decisions in deterministic order.
    var decisions: [GenerationEngine3RegionConstructionDecision] {
        strategyDecisions.map(\.decision)
    }

    /// Number of construction strategy decisions produced.
    var count: Int { strategyDecisions.count }

    /// Whether no construction strategy decisions were produced.
    var isEmpty: Bool { strategyDecisions.isEmpty }

    /// Construction Strategy kinds present, in production order.
    var kinds: [GenerationEngine3ConstructionStrategyKind] {
        strategyDecisions.map(\.kind)
    }
}
