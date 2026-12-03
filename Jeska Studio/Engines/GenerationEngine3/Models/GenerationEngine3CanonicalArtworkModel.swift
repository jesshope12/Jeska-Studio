//
//  GenerationEngine3CanonicalArtworkModel.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model core.
//
//  Single authoritative authored representation for one authoring run.
//  Owns identity, lifecycle, provenance linkage, and strongly typed facets.
//  Mutation and lifecycle evolution are gated by policy. Does not perform
//  subsystem work or populate facet content.
//

import Foundation

/// The Canonical Artwork Model — single authored truth for one Generation Run.
///
/// One run owns exactly one model evolution. Identity is immutable except for
/// lawful one-time source binding. Authored lifecycle and facet presence evolve
/// only through fail-closed mutation policy.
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

    /// Palette Design facet (strategy owned by Artwork Planning).
    var paletteDesign: GenerationEngine3PaletteDesignFacet { facets.paletteDesign }

    /// Region Design facet / Region Model host (owned by Region Construction).
    var region: GenerationEngine3RegionFacet { facets.region }

    /// Quality Record facet (owned by Quality Validation).
    var quality: GenerationEngine3QualityFacet { facets.quality }

    /// Annotation / Label Plan facet (owned by Label Planning).
    var annotation: GenerationEngine3AnnotationFacet { facets.annotation }

    /// Publication Readiness facet (owned by Publication).
    ///
    /// Marks finished publication-readiness presence for downstream Export.
    /// Not package bytes, not lifecycle `.published`, and not commercial release.
    var publication: GenerationEngine3PublicationFacet { facets.publication }

    // MARK: - Lifecycle mutation

    /// Applies a policy-validated lifecycle transition.
    ///
    /// Forward progress advances exactly one stage. Intentional re-entry may
    /// return to an earlier stage and invalidates dependent facet presence.
    /// Does not execute domain work.
    mutating func transitionLifecycle(to stage: GenerationEngine3LifecycleStage) throws {
        let from = lifecycleStage
        try GenerationEngine3LifecycleTransitionPolicy.validate(from: from, to: stage)

        let identityBefore = identity
        let provenanceBefore = provenanceLinkage

        lifecycleStage = stage

        if GenerationEngine3LifecycleTransitionPolicy.isReentry(from: from, to: stage) {
            try invalidateFacetsAfterReentry(to: stage)
        }

        try GenerationEngine3IdentityPreservationPolicy.validate(before: identityBefore, after: identity)
        guard provenanceLinkage == provenanceBefore else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Lifecycle transition must preserve provenance linkage."
            )
        }
    }

    // MARK: - Facet presence mutation

    /// Applies a policy-validated facet presence transition under ownership rules.
    ///
    /// State container update only. Does not populate facet content or perform
    /// subsystem behaviour.
    mutating func transitionFacetPresence(
        _ slot: GenerationEngine3FacetSlot,
        to presence: GenerationEngine3FacetPresence,
        by domain: GenerationEngine3Domain
    ) throws {
        try GenerationEngine3FacetOwnershipPolicy.validateWrite(slot: slot, by: domain)

        let from = facetPresence(for: slot)
        try GenerationEngine3FacetPresenceTransitionPolicy.validate(from: from, to: presence)

        let identityBefore = identity
        let provenanceBefore = provenanceLinkage
        let lifecycleBefore = lifecycleStage

        setFacetPresence(presence, for: slot)

        try GenerationEngine3IdentityPreservationPolicy.validate(before: identityBefore, after: identity)
        guard provenanceLinkage == provenanceBefore else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .illegalMutation,
                detail: "Facet presence transition must preserve provenance linkage."
            )
        }
        guard lifecycleStage == lifecycleBefore else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .illegalMutation,
                detail: "Facet presence transition must not alter lifecycle stage."
            )
        }
    }

    // MARK: - Palette Design strategy

    /// Writes the Palette Design strategy stage from `.palette` Planning Decisions.
    ///
    /// Artwork Planning only. Sets presence to `.provisional` and stores the
    /// decisions on the existing Palette Design facet. Does not realise
    /// region–colour assignments, write other facets, or change lifecycle.
    mutating func writePaletteDesignStrategy(
        _ decisions: [GenerationEngine3PlanningDecision],
        by domain: GenerationEngine3Domain
    ) throws {
        try GenerationEngine3FacetOwnershipPolicy.validateWrite(slot: .paletteDesign, by: domain)

        let from = facetPresence(for: .paletteDesign)
        guard from == .absent || from == .provisional || from == .invalidatedByReentry else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .illegalMutation,
                detail: "Palette Design strategy stage cannot replace a realised Palette Design facet."
            )
        }
        try GenerationEngine3FacetPresenceTransitionPolicy.validate(from: from, to: .provisional)

        let proposed = try GenerationEngine3PaletteDesignFacet.strategyStage(decisions: decisions)
        for decision in proposed.strategyDecisions {
            guard decision.context.runIdentity == identity.runIdentity,
                  decision.context.artworkIdentity == identity.artworkIdentity
            else {
                throw GenerationEngine3ContractError(
                    domain: domain,
                    kind: .ownershipViolation,
                    detail: "Palette Design strategy lineage does not match Canonical Artwork Model identity."
                )
            }
            guard let sourceIdentity = identity.sourceIdentity,
                  decision.context.sourceIdentity == sourceIdentity
            else {
                throw GenerationEngine3ContractError(
                    domain: domain,
                    kind: .missingRequiredFacet,
                    detail: "Palette Design strategy stage requires admitted Source Identity."
                )
            }
        }

        facets.paletteDesign = proposed
    }

    // MARK: - Physical colour citation index

    /// Writes a palette-validated physical colour citation index onto Scene Understanding.
    ///
    /// Scene Understanding only. `configurationIdentity` is the publication
    /// context supplied by the owning run. It is checked here and is not copied
    /// onto the model. Preserves observational presence and does not write
    /// Palette Design. Fail-closed when citation records are already stored.
    mutating func writePhysicalColourCitationIndex(
        _ index: GenerationEngine3PhysicalColourCitationIndex,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        by domain: GenerationEngine3Domain
    ) throws {
        try GenerationEngine3FacetOwnershipPolicy.validateWrite(slot: .sceneUnderstanding, by: domain)
        guard domain == .sceneUnderstanding else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .ownershipViolation,
                detail: "Physical colour citation index is owned by Scene Understanding."
            )
        }
        guard facets.sceneUnderstanding.citations.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation index is already published."
            )
        }
        guard let sourceIdentity = identity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .missingRequiredFacet,
                detail: "Physical colour citation index requires admitted Source Identity."
            )
        }

        for citation in index.citations {
            guard citation.configurationIdentity == configurationIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation configuration identity does not match the publication configuration context."
                )
            }
            guard citation.runIdentity == identity.runIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation run identity does not match Canonical Artwork Model identity."
                )
            }
            guard citation.sourceIdentity == sourceIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation source identity does not match Canonical Artwork Model identity."
                )
            }
        }

        let published = GenerationEngine3SceneUnderstandingFacet(
            presence: facets.sceneUnderstanding.presence,
            citations: index.citations,
            publishedFromPaletteValidatedIndex: true
        )
        guard published.isCitationIndex else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation index failed validation and was not published."
            )
        }
        facets.sceneUnderstanding = published
    }

    /// Promotes restored citation records after they match a fresh builder index.
    ///
    /// Scene Understanding only. The records already stored on the facet are the
    /// saved citations. `restoredCitations` must be those records. The builder
    /// rechecks the rematerialised palette and regions. Exact equality is
    /// required. This does not sort, fill, deduplicate, or replace the saved
    /// records, and it does not set the in-memory validation mark unless every
    /// check succeeds. An already validated facet is refused.
    mutating func revalidatePhysicalColourCitations(
        _ restoredCitations: [GenerationEngine3PhysicalColourCitation],
        palette: GenerationEngine3PhysicalPalette,
        regions: GenerationEngine3PhysicalRegions,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        by domain: GenerationEngine3Domain
    ) throws {
        try GenerationEngine3FacetOwnershipPolicy.validateWrite(slot: .sceneUnderstanding, by: domain)
        guard domain == .sceneUnderstanding else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Physical colour citation revalidation is owned by Scene Understanding."
            )
        }
        guard !facets.sceneUnderstanding.isCitationIndex else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation index is already validated and cannot be replaced."
            )
        }
        guard !facets.sceneUnderstanding.citations.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation revalidation requires restored citation records."
            )
        }
        guard restoredCitations == facets.sceneUnderstanding.citations else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation revalidation does not replace restored citation records."
            )
        }
        guard let sourceIdentity = identity.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .missingRequiredFacet,
                detail: "Physical colour citation revalidation requires admitted Source Identity."
            )
        }

        let rebuilt = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: palette,
            regions: regions
        )
        guard restoredCitations == rebuilt.citations else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Restored physical colour citations do not match the physical evidence."
            )
        }
        for citation in restoredCitations {
            guard citation.configurationIdentity == configurationIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation configuration identity does not match the publication configuration context."
                )
            }
            guard citation.runIdentity == identity.runIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation run identity does not match Canonical Artwork Model identity."
                )
            }
            guard citation.sourceIdentity == sourceIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Physical colour citation source identity does not match Canonical Artwork Model identity."
                )
            }
        }

        let promoted = GenerationEngine3SceneUnderstandingFacet(
            presence: facets.sceneUnderstanding.presence,
            citations: facets.sceneUnderstanding.citations,
            publishedFromPaletteValidatedIndex: true
        )
        guard promoted.isCitationIndex,
              promoted.citations == restoredCitations
        else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Physical colour citation revalidation failed and was not promoted."
            )
        }
        facets.sceneUnderstanding = promoted
    }

    // MARK: - Source binding

    /// Binds admitted Source Identity into model identity and provenance linkage.
    ///
    /// Lawful once while unbound. Does not write Source Identity facet content.
    /// Does not replace an existing source identity.
    mutating func bindSourceIdentity(_ sourceIdentity: GenerationEngine3SourceIdentity) throws {
        let proposed = identity.binding(sourceIdentity: sourceIdentity)
        try GenerationEngine3IdentityPreservationPolicy.validate(before: identity, after: proposed)

        identity = proposed
        provenanceLinkage = GenerationEngine3SourceIdentityLinkage(sourceIdentity)
    }

    /// Binds admitted source-identity linkage into model identity and provenance.
    mutating func bindSourceIdentityLinkage(_ linkage: GenerationEngine3SourceIdentityLinkage) throws {
        try bindSourceIdentity(linkage.sourceIdentity)
    }

    /// Whether this model is owned by the given Generation Run identity.
    func isOwnedBy(runIdentity candidate: GenerationEngine3RunIdentity) -> Bool {
        identity.isOwnedBy(runIdentity: candidate)
    }

    /// Current presence for a facet slot.
    func facetPresence(for slot: GenerationEngine3FacetSlot) -> GenerationEngine3FacetPresence {
        switch slot {
        case .sourceIdentity: return facets.sourceIdentity.presence
        case .sceneUnderstanding: return facets.sceneUnderstanding.presence
        case .artisticIntent: return facets.artisticIntent.presence
        case .artworkPlan: return facets.artworkPlan.presence
        case .paletteDesign: return facets.paletteDesign.presence
        case .regionDesign: return facets.region.presence
        case .geometry: return facets.geometry.presence
        case .paintabilityFindings: return facets.paintabilityFindings.presence
        case .labelPlan: return facets.annotation.presence
        case .qualityRecord: return facets.quality.presence
        case .publicationReadiness: return facets.publication.presence
        }
    }

    // MARK: - Private mutation primitives

    private mutating func setFacetPresence(
        _ presence: GenerationEngine3FacetPresence,
        for slot: GenerationEngine3FacetSlot
    ) {
        switch slot {
        case .sourceIdentity:
            facets.sourceIdentity.presence = presence
        case .sceneUnderstanding:
            facets.sceneUnderstanding.presence = presence
        case .artisticIntent:
            facets.artisticIntent.presence = presence
        case .artworkPlan:
            facets.artworkPlan.presence = presence
        case .paletteDesign:
            facets.paletteDesign.presence = presence
        case .regionDesign:
            facets.region.presence = presence
        case .geometry:
            facets.geometry.presence = presence
        case .paintabilityFindings:
            facets.paintabilityFindings.presence = presence
        case .labelPlan:
            facets.annotation.presence = presence
        case .qualityRecord:
            facets.quality.presence = presence
        case .publicationReadiness:
            facets.publication.presence = presence
        }
    }

    /// Invalidates dependent facet presence after intentional lifecycle re-entry.
    private mutating func invalidateFacetsAfterReentry(to stage: GenerationEngine3LifecycleStage) throws {
        let slots = GenerationEngine3LifecycleFacetIntroduction.slotsIntroducedAfter(stage)
        for slot in slots {
            let from = facetPresence(for: slot)
            switch from {
            case .absent:
                continue
            case .provisional, .current, .supersededWithinRun:
                try GenerationEngine3FacetPresenceTransitionPolicy.validate(
                    from: from,
                    to: .invalidatedByReentry
                )
                setFacetPresence(.invalidatedByReentry, for: slot)
            case .invalidatedByReentry:
                continue
            }
        }
    }
}
