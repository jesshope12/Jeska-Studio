//
//  GenerationEngine3SecondaryRegionConstruction.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Region Construction record.
//
//  Durable result of transforming Primary Region Construction into Secondary
//  Region Construction Decisions. Does not assemble the Region Model, refine
//  geometry, or perform generation behaviour.
//

import Foundation

/// Durable record of successful Secondary Region Construction for one construction pass.
///
/// Answers only how supporting regions should be constructed around the primary
/// region structure. Preserves Artwork Representation lineage through Region
/// Construction Decision source-authoring identifiers, Construction Strategy
/// lineage through source strategy decision identifiers, and Primary Region
/// Construction lineage through source primary decision identifiers.
nonisolated struct GenerationEngine3SecondaryRegionConstruction: Sendable, Hashable, Codable {
    /// Domain that owns Secondary Region Construction.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Admitted Source Identity providing provenance for the secondary decisions.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Authoring pass whose Artwork Representation grounded these decisions.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Construction pass that owns the produced Secondary Region Construction Decisions.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this construction pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Authoring Confidence that grounded this Secondary Region Construction.
    let authoringConfidence: GenerationEngine3AuthoringConfidence

    /// Authoring State that grounded this Secondary Region Construction.
    let authoringState: GenerationEngine3AuthoringState

    /// Secondary Region Construction Decisions produced in deterministic order.
    let secondaryDecisions: [GenerationEngine3SecondaryRegionConstructionDecision]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        authoringConfidence: GenerationEngine3AuthoringConfidence,
        authoringState: GenerationEngine3AuthoringState,
        secondaryDecisions: [GenerationEngine3SecondaryRegionConstructionDecision]
    ) {
        self.sourceIdentity = sourceIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.authoringConfidence = authoringConfidence
        self.authoringState = authoringState
        self.secondaryDecisions = secondaryDecisions
    }

    /// Underlying Region Model Framework decisions in deterministic order.
    var decisions: [GenerationEngine3RegionConstructionDecision] {
        secondaryDecisions.map(\.decision)
    }

    /// Number of secondary region construction decisions produced.
    var count: Int { secondaryDecisions.count }

    /// Whether no secondary region construction decisions were produced.
    var isEmpty: Bool { secondaryDecisions.isEmpty }

    /// Secondary Region Construction kinds present, in production order.
    var kinds: [GenerationEngine3SecondaryRegionConstructionKind] {
        secondaryDecisions.map(\.kind)
    }
}
