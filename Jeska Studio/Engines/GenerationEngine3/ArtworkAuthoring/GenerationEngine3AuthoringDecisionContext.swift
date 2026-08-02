//
//  GenerationEngine3AuthoringDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Representation Framework lineage context.
//
//  Binds Authoring Decisions to Canonical Artwork Model identity relationships
//  and Artwork Plan lineage. Does not write facets, perform authoring, or
//  produce regions / geometry.
//

import Foundation

/// Lineage context shared by Authoring Decisions within one authoring pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artwork Plan
/// pass lineage so the Artwork Representation remains traceable to the plan
/// it realises.
nonisolated struct GenerationEngine3AuthoringDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Authoring Decisions / Artwork Representation.
    static let owningDomain: GenerationEngine3Domain = .artworkAuthoring

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for the representation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artwork Planning pass whose Artwork Plan this representation realises.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Authoring pass that owns this Artwork Representation body.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Creates an Authoring Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
    }

    /// Creates an Authoring Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .missingRequiredFacet,
                detail: "Authoring Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.planningPassIdentity = planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
    }

    /// Creates an Authoring Decision context from Planning Decision / Artwork Plan context.
    ///
    /// Reuses CAM identity and Artwork Plan pass lineage. Does not copy
    /// Planning Decisions, Artistic Findings, or perform authoring.
    init(
        planningContext: GenerationEngine3PlanningDecisionContext,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    ) {
        self.artworkIdentity = planningContext.artworkIdentity
        self.runIdentity = planningContext.runIdentity
        self.sourceIdentity = planningContext.sourceIdentity
        self.configurationIdentity = planningContext.configurationIdentity
        self.planningPassIdentity = planningContext.planningPassIdentity
        self.authoringPassIdentity = authoringPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Artwork Planning pass.
    func preservesArtworkPlanLineage(
        of candidate: GenerationEngine3ArtworkPlanningPassIdentity
    ) -> Bool {
        planningPassIdentity == candidate
    }

    /// Whether this context belongs to the given authoring pass.
    func belongs(to candidate: GenerationEngine3ArtworkAuthoringPassIdentity) -> Bool {
        authoringPassIdentity == candidate
    }
}
