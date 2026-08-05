//
//  GenerationEngine3GeometryRefinementDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Representation Framework lineage context.
//
//  Binds Geometry Refinement Decisions to Canonical Artwork Model identity
//  relationships and Region Model lineage. Does not write facets,
//  perform refinement, or produce paintability / publication.
//

import Foundation

/// Lineage context shared by Geometry Refinement Decisions within one refinement pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Region
/// Construction / Region Model pass lineage so Refined Geometry remains
/// traceable to the Region Model it improves.
nonisolated struct GenerationEngine3GeometryRefinementDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Geometry Refinement Decisions / Refined Geometry.
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for Refined Geometry.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Region Construction pass whose Region Model this Refined Geometry improves.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Refinement pass that owns this Refined Geometry body.
    let refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity

    /// Creates a Geometry Refinement Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
    }

    /// Creates a Geometry Refinement Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .missingRequiredFacet,
                detail: "Geometry Refinement Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.constructionPassIdentity = constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
    }

    /// Creates a Geometry Refinement Decision context from Region Construction / Region Model context.
    ///
    /// Reuses CAM identity and Region Model pass lineage. Does not copy
    /// Region Construction Decisions, Artwork Representation, or perform refinement.
    init(
        constructionContext: GenerationEngine3RegionConstructionDecisionContext,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity
    ) {
        self.artworkIdentity = constructionContext.artworkIdentity
        self.runIdentity = constructionContext.runIdentity
        self.sourceIdentity = constructionContext.sourceIdentity
        self.configurationIdentity = constructionContext.configurationIdentity
        self.constructionPassIdentity = constructionContext.constructionPassIdentity
        self.refinementPassIdentity = refinementPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Region Construction pass.
    func preservesRegionModelLineage(
        of candidate: GenerationEngine3RegionConstructionPassIdentity
    ) -> Bool {
        constructionPassIdentity == candidate
    }

    /// Whether this context belongs to the given refinement pass.
    func belongs(to candidate: GenerationEngine3GeometryRefinementPassIdentity) -> Bool {
        refinementPassIdentity == candidate
    }
}
