//
//  GenerationEngine3PrimaryRegionConstruction.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Region Construction record.
//
//  Durable result of transforming Construction Strategy into Primary Region
//  Construction Decisions. Does not construct secondary regions, assemble the
//  Region Model, refine geometry, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Primary Region Construction for one construction pass.
///
/// Answers only how primary paintable regions should be constructed. Preserves
/// Artwork Representation lineage through Region Construction Decision
/// source-authoring identifiers, and Construction Strategy lineage through
/// source strategy decision identifiers.
nonisolated struct GenerationEngine3PrimaryRegionConstruction: Sendable, Hashable, Codable {
    /// Domain that owns Primary Region Construction.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Admitted Source Identity providing provenance for the primary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation grounded these decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Construction pass that owns the produced Primary Region Construction Decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this construction pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Authoring Confidence that grounded this Primary Region Construction.
    let authoringConfidence: GenerationEngine3AuthoringConfidence

    /// Authoring State that grounded this Primary Region Construction.
    let authoringState: GenerationEngine3AuthoringState

    /// Primary Region Construction Decisions produced in deterministic order.
    let primaryDecisions: [GenerationEngine3PrimaryRegionConstructionDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState,
        primaryDecisions: [GenerationEngine3PrimaryRegionConstructionDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
        self.primaryDecisions = primaryDecisions
    }

    /// Underlying Region Model Framework decisions in deterministic order.
    var decisions: [GenerationEngine3RegionConstructionDecision] {
        primaryDecisions.map(\.decision)
    }

    /// Number of primary region construction decisions produced.
    var count: Int { primaryDecisions.count }

    /// Whether no primary region construction decisions were produced.
    var isEmpty: Bool { primaryDecisions.isEmpty }

    /// Primary Region Construction kinds present, in production order.
    var kinds: [GenerationEngine3PrimaryRegionConstructionKind] {
        primaryDecisions.map(\.kind)
    }
}
