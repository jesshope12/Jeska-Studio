//
//  GenerationEngine3RepresentationAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Representation Assembly record.
//
//  Durable organised Artwork Representation ready for Region Construction.
//  Does not create Authoring Decisions, build regions, modify geometry, or
//  advance lifecycle.
//

import Foundation

/// Organised Artwork Representation assembled for one authoring pass.
///
/// Answers only how Authoring Decisions are organised into one coherent
/// Artwork Representation. Preserves Authoring Decision lineage and Canonical
/// Artwork Model provenance identities without writing facets.
nonisolated struct GenerationEngine3RepresentationAssembly: Sendable, Hashable, Codable {
    /// Domain that owns Representation Assembly.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Admitted Source Identity providing provenance for the representation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Artwork Planning pass whose Artwork Plan grounded the authoring decisions.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Authoring pass that owns the source Authoring Decision Collection.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Authoring Decision Collection.
    let context: GenerationEngine3AuthoringDecisionContext

    /// Organised Artwork Representation produced by this assembly.
    let representation: GenerationEngine3ArtworkRepresentation

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3AuthoringDecisionContext,
        representation: GenerationEngine3ArtworkRepresentation
    ) {
        self.sourceIdentity = sourceIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.representation = representation
    }

    /// Representation-group kinds present, in group order.
    var kinds: [GenerationEngine3ArtworkRepresentationGroupKind] {
        representation.kinds
    }

    /// All assembled decisions flattened in group order.
    var orderedDecisions: [GenerationEngine3AuthoringDecision] {
        representation.orderedDecisions
    }

    /// Total number of assembled decisions.
    var decisionCount: Int {
        representation.decisionCount
    }

    /// Number of non-empty representation groups.
    var groupCount: Int {
        representation.groupCount
    }

    /// Aggregate Authoring Confidence from the assembled representation.
    var authoringConfidence: GenerationEngine3AuthoringConfidence {
        representation.authoringConfidence
    }

    /// Authoring State from the assembled representation.
    var authoringState: GenerationEngine3AuthoringState {
        representation.authoringState
    }
}
