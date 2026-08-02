//
//  GenerationEngine3PlanningDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Framework lineage context.
//
//  Binds Planning Decisions to Canonical Artwork Model identity relationships
//  and Artistic Intent lineage. Does not write facets, perform planning, or
//  produce regions / geometry.
//

import Foundation

/// Lineage context shared by Planning Decisions within one planning pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artistic Intent
/// pass lineage so the Artwork Plan remains traceable to the Intent it realises.
nonisolated struct GenerationEngine3PlanningDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Planning Decisions / Artwork Plan.
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for the plan.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artistic Interpretation pass whose Intent this plan realises.
    let interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity

    /// Planning pass that owns this Artwork Plan body.
    let planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity

    /// Creates a Planning Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Creates a Planning Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .missingRequiredFacet,
                detail: "Planning Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.interpretationPassIdentity = interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Creates a Planning Decision context from Artistic Finding / Intent context.
    ///
    /// Reuses CAM identity and Artistic Intent pass lineage. Does not copy
    /// Artistic Findings, Visual Evidence, or perform planning.
    init(
        intentContext: GenerationEngine3ArtisticFindingContext,
        planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity
    ) {
        self.artworkIdentity = intentContext.artworkIdentity
        self.runIdentity = intentContext.runIdentity
        self.sourceIdentity = intentContext.sourceIdentity
        self.configurationIdentity = intentContext.configurationIdentity
        self.interpretationPassIdentity = intentContext.interpretationPassIdentity
        self.planningPassIdentity = planningPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Artistic Interpretation pass.
    func preservesArtisticIntentLineage(
        of candidate: GenerationEngine3ArtisticInterpretationPassIdentity
    ) -> Bool {
        interpretationPassIdentity == candidate
    }

    /// Whether this context belongs to the given planning pass.
    func belongs(to candidate: GenerationEngine3ArtworkPlanningPassIdentity) -> Bool {
        planningPassIdentity == candidate
    }
}
