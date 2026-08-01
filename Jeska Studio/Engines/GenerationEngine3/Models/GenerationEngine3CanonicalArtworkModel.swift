//
//  GenerationEngine3CanonicalArtworkModel.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model core.
//
//  Single authoritative authored representation for one authoring run.
//  Owns identity, lifecycle, provenance linkage, and strongly typed facets.
//  Does not own generation behaviour, facet content population, graph structure,
//  mutation rules, or validation logic.
//

import Foundation

/// The Canonical Artwork Model — single authored truth for one Generation Run.
///
/// One run owns exactly one model evolution. Identity is stable; authored
/// lifecycle and provenance linkage may advance under controlled mutation.
/// Facets are strongly typed ownership boundaries; content remains absent until
/// owning domains write meaning in later sprints.
nonisolated struct GenerationEngine3CanonicalArtworkModel: Sendable, Hashable, Codable {
    /// Core Artwork Identity for this model evolution.
    private(set) var identity: GenerationEngine3CoreArtworkIdentity

    /// Architecture lifecycle stage recorded for this model.
    private(set) var lifecycleStage: GenerationEngine3LifecycleStage

    /// Provenance linkage to admitted Source Identity, when present.
    private(set) var provenanceLinkage: GenerationEngine3SourceIdentityLinkage?

    /// Strongly typed architectural facets owned by this model.
    private(set) var facets: GenerationEngine3CanonicalArtworkFacets

    /// Creates a Canonical Artwork Model for the given core identity.
    ///
    /// Starts in the architectural `sourced` lifecycle stage with empty
    /// provenance linkage and absent facets. Performs no admission, facet
    /// writing, or generation work.
    init(identity: GenerationEngine3CoreArtworkIdentity) {
        self.identity = identity
        self.lifecycleStage = .sourced
        self.provenanceLinkage = identity.sourceIdentity.map(GenerationEngine3SourceIdentityLinkage.init)
        self.facets = GenerationEngine3CanonicalArtworkFacets()
    }

    /// Creates a model from a Generation Run’s ownership relationships.
    init(run: GenerationEngine3Run) {
        self.init(identity: run.coreArtworkIdentity)
    }

    // MARK: - Named facet surfaces

    /// Scene Understanding facet (owned by Scene Understanding).
    var sceneUnderstanding: GenerationEngine3SceneUnderstandingFacet { facets.sceneUnderstanding }

    /// Artistic Intent facet (owned by Artistic Interpretation).
    var artisticIntent: GenerationEngine3ArtisticIntentFacet { facets.artisticIntent }

    /// Artwork Plan facet (owned by Artwork Planning).
    var artworkPlan: GenerationEngine3ArtworkPlanFacet { facets.artworkPlan }

    /// Region Design facet / Region Model host (owned by Region Construction).
    var region: GenerationEngine3RegionFacet { facets.region }

    /// Quality Record facet (owned by Quality Validation).
    var quality: GenerationEngine3QualityFacet { facets.quality }

    /// Annotation / Label Plan facet (owned by Label Planning).
    var annotation: GenerationEngine3AnnotationFacet { facets.annotation }

    /// Publication Readiness facet (owned by Publication / Export).
    var publication: GenerationEngine3PublicationFacet { facets.publication }

    // MARK: - Controlled state

    /// Records an architecture lifecycle stage for this model.
    ///
    /// Storage only. Does not validate facet completeness or execute domain work.
    mutating func updateLifecycle(to stage: GenerationEngine3LifecycleStage) {
        lifecycleStage = stage
    }

    /// Binds admitted Source Identity into model identity and provenance linkage.
    ///
    /// Provenance / identity storage only. Does not write Source Identity facet content.
    mutating func bindSourceIdentity(_ sourceIdentity: GenerationEngine3SourceIdentity) {
        identity = identity.binding(sourceIdentity: sourceIdentity)
        provenanceLinkage = GenerationEngine3SourceIdentityLinkage(sourceIdentity)
    }

    /// Binds admitted source-identity linkage into model identity and provenance.
    mutating func bindSourceIdentityLinkage(_ linkage: GenerationEngine3SourceIdentityLinkage) {
        bindSourceIdentity(linkage.sourceIdentity)
    }

    /// Whether this model is owned by the given Generation Run identity.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        identity.isOwnedBy(runIdentity: candidate)
    }
}
