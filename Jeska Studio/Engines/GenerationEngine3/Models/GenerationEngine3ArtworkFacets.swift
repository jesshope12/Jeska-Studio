//
//  GenerationEngine3ArtworkFacets.swift
//  Jeska Studio
//
//  Generation Engine 3 — strongly typed Canonical Artwork Model facets.
//
//  State containers and ownership boundaries only. No facet content, no
//  subsystem behaviour, and no business logic.
//

import Foundation

// MARK: - Source Identity

/// Source Identity facet — provenance / admission surface (Import).
///
/// Identity linkage lives on the Canonical Artwork Model / run provenance.
/// This facet holds presence state only until Import populates admission meaning.
nonisolated struct GenerationEngine3SourceIdentityFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .sourceIdentity
    static let owningDomain: GenerationEngine3Domain = .import

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Scene Understanding

/// Scene Understanding facet — observational evidence surface.
nonisolated struct GenerationEngine3SceneUnderstandingFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .sceneUnderstanding
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Artistic Intent

/// Artistic Intent facet — interpretation decisions (Artistic Interpretation).
nonisolated struct GenerationEngine3ArtisticIntentFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .artisticIntent
    static let owningDomain: GenerationEngine3Domain = .artisticInterpretation

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Artwork Plan

/// Artwork Plan facet — generation blueprint before region authorship.
nonisolated struct GenerationEngine3ArtworkPlanFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .artworkPlan
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Palette Design

/// Palette Design facet — authored colour set and numbering identity.
///
/// Strategy authored by Artwork Planning; realisation by Region Construction.
/// Primary ownership marker remains Artwork Planning for this state container.
nonisolated struct GenerationEngine3PaletteDesignFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .paletteDesign
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Region

/// Region Design facet — paintable regions and relationships (Region Model host).
nonisolated struct GenerationEngine3RegionFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .regionDesign
    static let owningDomain: GenerationEngine3Domain = .regionConstruction

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Geometry

/// Geometry facet — authoritative paintable shapes and boundaries.
///
/// Initial geometry from Region Construction; refined thereafter by Geometry Refinement.
/// Primary ownership marker remains Geometry Refinement for this state container.
nonisolated struct GenerationEngine3GeometryFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .geometry
    static let owningDomain: GenerationEngine3Domain = .geometryRefinement

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Paintability Findings

/// Paintability Findings facet — structured fairness / readability evaluation.
nonisolated struct GenerationEngine3PaintabilityFindingsFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .paintabilityFindings
    static let owningDomain: GenerationEngine3Domain = .paintabilityEvaluation

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Annotation

/// Annotation / Label Plan facet — number placement and guidance layout.
nonisolated struct GenerationEngine3AnnotationFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .labelPlan
    static let owningDomain: GenerationEngine3Domain = .labelPlanning

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Quality

/// Quality Record facet — judged authorship quality against the Artwork Quality Model.
nonisolated struct GenerationEngine3QualityFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .qualityRecord
    static let owningDomain: GenerationEngine3Domain = .qualityValidation

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Publication

/// Publication Readiness facet — finished publication readiness for downstream Export.
///
/// Owned by Publication. Presence here is not package bytes, not lifecycle
/// `.published`, and not commercial / store publication.
nonisolated struct GenerationEngine3PublicationFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .publicationReadiness
    static let owningDomain: GenerationEngine3Domain = .publication

    var presence: GenerationEngine3FacetPresence

    init(presence: GenerationEngine3FacetPresence = .absent) {
        self.presence = presence
    }
}

// MARK: - Facet catalogue

/// Strongly typed facet catalogue owned by one Canonical Artwork Model.
///
/// Every architectural facet is present as a state container. Default construction
/// leaves all facets `absent` — no authored content is invented.
nonisolated struct GenerationEngine3CanonicalArtworkFacets: Sendable, Hashable, Codable {
    var sourceIdentity: GenerationEngine3SourceIdentityFacet
    var sceneUnderstanding: GenerationEngine3SceneUnderstandingFacet
    var artisticIntent: GenerationEngine3ArtisticIntentFacet
    var artworkPlan: GenerationEngine3ArtworkPlanFacet
    var paletteDesign: GenerationEngine3PaletteDesignFacet
    var region: GenerationEngine3RegionFacet
    var geometry: GenerationEngine3GeometryFacet
    var paintabilityFindings: GenerationEngine3PaintabilityFindingsFacet
    var annotation: GenerationEngine3AnnotationFacet
    var quality: GenerationEngine3QualityFacet
    var publication: GenerationEngine3PublicationFacet

    init(
        sourceIdentity: GenerationEngine3SourceIdentityFacet = GenerationEngine3SourceIdentityFacet(),
        sceneUnderstanding: GenerationEngine3SceneUnderstandingFacet = GenerationEngine3SceneUnderstandingFacet(),
        artisticIntent: GenerationEngine3ArtisticIntentFacet = GenerationEngine3ArtisticIntentFacet(),
        artworkPlan: GenerationEngine3ArtworkPlanFacet = GenerationEngine3ArtworkPlanFacet(),
        paletteDesign: GenerationEngine3PaletteDesignFacet = GenerationEngine3PaletteDesignFacet(),
        region: GenerationEngine3RegionFacet = GenerationEngine3RegionFacet(),
        geometry: GenerationEngine3GeometryFacet = GenerationEngine3GeometryFacet(),
        paintabilityFindings: GenerationEngine3PaintabilityFindingsFacet = GenerationEngine3PaintabilityFindingsFacet(),
        annotation: GenerationEngine3AnnotationFacet = GenerationEngine3AnnotationFacet(),
        quality: GenerationEngine3QualityFacet = GenerationEngine3QualityFacet(),
        publication: GenerationEngine3PublicationFacet = GenerationEngine3PublicationFacet()
    ) {
        self.sourceIdentity = sourceIdentity
        self.sceneUnderstanding = sceneUnderstanding
        self.artisticIntent = artisticIntent
        self.artworkPlan = artworkPlan
        self.paletteDesign = paletteDesign
        self.region = region
        self.geometry = geometry
        self.paintabilityFindings = paintabilityFindings
        self.annotation = annotation
        self.quality = quality
        self.publication = publication
    }
}
