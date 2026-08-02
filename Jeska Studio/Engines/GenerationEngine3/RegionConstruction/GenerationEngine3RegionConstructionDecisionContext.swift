//
//  GenerationEngine3RegionConstructionDecisionContext.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Framework lineage context.
//
//  Binds Region Construction Decisions to Canonical Artwork Model identity
//  relationships and Artwork Representation lineage. Does not write facets,
//  perform construction, or produce geometry / paintability.
//

import Foundation

/// Lineage context shared by Region Construction Decisions within one construction pass.
///
/// Integrates with the Canonical Artwork Model through existing identity
/// values (artwork, run, source, configuration). Preserves Artwork
/// Representation / authoring-pass lineage so the Region Model remains
/// traceable to the representation it realises.
nonisolated struct GenerationEngine3RegionConstructionDecisionContext: Sendable, Hashable, Codable {
    /// Domain that owns Region Construction Decisions / Region Model.
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    /// Artwork being authored.
    let artworkIdentity: GenerationEngine3ArtworkIdentity

    /// Generation Run that owns the Canonical Artwork Model evolution.
    let runIdentity: GenerationEngine3RunIdentity

    /// Admitted Source Identity providing provenance for the Region Model.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Configuration posture participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Artwork Authoring pass whose Artwork Representation this Region Model realises.
    let authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity

    /// Construction pass that owns this Region Model body.
    let constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity

    /// Creates a Region Construction Decision context from explicit identity linkage.
    init(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    ) {
        self.artworkIdentity = artworkIdentity
        self.runIdentity = runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
    }

    /// Creates a Region Construction Decision context from Canonical Artwork Model core identity.
    ///
    /// Requires admitted Source Identity. Does not mutate the model.
    init(
        coreIdentity: GenerationEngine3CoreArtworkIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    ) throws {
        guard let sourceIdentity = coreIdentity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .missingRequiredFacet,
                detail: "Region Construction Decision context requires admitted Source Identity."
            )
        }

        self.artworkIdentity = coreIdentity.artworkIdentity
        self.runIdentity = coreIdentity.runIdentity
        self.sourceIdentity = sourceIdentity
        self.configurationIdentity = configurationIdentity
        self.authoringPassIdentity = authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
    }

    /// Creates a Region Construction Decision context from Authoring Decision / Artwork Representation context.
    ///
    /// Reuses CAM identity and Artwork Representation pass lineage. Does not copy
    /// Authoring Decisions, Artwork Plan, or perform construction.
    init(
        authoringContext: GenerationEngine3AuthoringDecisionContext,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity
    ) {
        self.artworkIdentity = authoringContext.artworkIdentity
        self.runIdentity = authoringContext.runIdentity
        self.sourceIdentity = authoringContext.sourceIdentity
        self.configurationIdentity = authoringContext.configurationIdentity
        self.authoringPassIdentity = authoringContext.authoringPassIdentity
        self.constructionPassIdentity = constructionPassIdentity
    }

    /// Whether this context is owned by the given Generation Run.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        runIdentity == candidate
    }

    /// Whether this context is linked to the given admitted source.
    func isLinked(to candidate: GenerationEngine3SourceIdentity) -> Bool {
        sourceIdentity == candidate
    }

    /// Whether this context preserves lineage to the given Artwork Authoring pass.
    func preservesArtworkRepresentationLineage(
        of candidate: GenerationEngine3ArtworkAuthoringPassIdentity
    ) -> Bool {
        authoringPassIdentity == candidate
    }

    /// Whether this context belongs to the given construction pass.
    func belongs(to candidate: GenerationEngine3RegionConstructionPassIdentity) -> Bool {
        constructionPassIdentity == candidate
    }
}
