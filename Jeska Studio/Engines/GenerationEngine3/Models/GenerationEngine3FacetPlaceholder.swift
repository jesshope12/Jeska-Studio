//
//  GenerationEngine3FacetPlaceholder.swift
//  Jeska Studio
//
//  Generation Engine 3 — architectural facet slot placeholders for the
//  Canonical Artwork Model. Shape and ownership only; no facet content.
//

import Foundation

/// Named architectural facet slots of the Canonical Artwork Model.
///
/// Slot identities preserve the facet catalogue shape. They do not carry
/// authored meaning — facet content belongs to later facet sprints.
nonisolated enum GenerationEngine3FacetSlot: String, Sendable, CaseIterable, Hashable, Codable {
    case sourceIdentity
    case sceneUnderstanding
    case artisticIntent
    case artworkPlan
    case paletteDesign
    case regionDesign
    case geometry
    case paintabilityFindings
    case labelPlan
    case qualityRecord
    case publicationReadiness
}

/// Placeholder reference for one architectural facet slot.
///
/// Preserves ownership shape without facet content, mutation rules,
/// validation, or subsystem behaviour. Presence of a placeholder does not
/// mean authored meaning has been written.
nonisolated struct GenerationEngine3FacetPlaceholder: Sendable, Hashable, Codable {
    /// Facet slot this placeholder represents.
    let slot: GenerationEngine3FacetSlot

    /// Primary writing domain for this facet under architecture ownership rules.
    let owningDomain: GenerationEngine3Domain

    init(slot: GenerationEngine3FacetSlot, owningDomain: GenerationEngine3Domain) {
        self.slot = slot
        self.owningDomain = owningDomain
    }
}

/// Catalogue of architectural facet placeholders for one Canonical Artwork Model.
///
/// Holds shape-preserving references for every facet in the architecture
/// catalogue. Named accessors expose sprint-critical surfaces (Artwork Plan,
/// Region Model, Annotation, Quality Record, Publication) without inventing
/// facet content.
nonisolated struct GenerationEngine3CanonicalArtworkFacetPlaceholders: Sendable, Hashable, Codable {
    let sourceIdentity: GenerationEngine3FacetPlaceholder
    let sceneUnderstanding: GenerationEngine3FacetPlaceholder
    let artisticIntent: GenerationEngine3FacetPlaceholder
    let artworkPlan: GenerationEngine3FacetPlaceholder
    let paletteDesign: GenerationEngine3FacetPlaceholder
    let regionDesign: GenerationEngine3FacetPlaceholder
    let geometry: GenerationEngine3FacetPlaceholder
    let paintabilityFindings: GenerationEngine3FacetPlaceholder
    let labelPlan: GenerationEngine3FacetPlaceholder
    let qualityRecord: GenerationEngine3FacetPlaceholder
    let publicationReadiness: GenerationEngine3FacetPlaceholder

    /// Region Model architectural surface (hosted by Region Design).
    var regionModel: GenerationEngine3FacetPlaceholder { regionDesign }

    /// Annotation / Label Plan architectural surface.
    var annotation: GenerationEngine3FacetPlaceholder { labelPlan }

    /// Publication readiness / publication architectural surface.
    var publication: GenerationEngine3FacetPlaceholder { publicationReadiness }

    /// Builds the full architectural placeholder catalogue with owning domains.
    static func architecturalDefaults() -> GenerationEngine3CanonicalArtworkFacetPlaceholders {
        GenerationEngine3CanonicalArtworkFacetPlaceholders(
            sourceIdentity: GenerationEngine3FacetPlaceholder(
                slot: .sourceIdentity,
                owningDomain: .import
            ),
            sceneUnderstanding: GenerationEngine3FacetPlaceholder(
                slot: .sceneUnderstanding,
                owningDomain: .sceneUnderstanding
            ),
            artisticIntent: GenerationEngine3FacetPlaceholder(
                slot: .artisticIntent,
                owningDomain: .artisticInterpretation
            ),
            artworkPlan: GenerationEngine3FacetPlaceholder(
                slot: .artworkPlan,
                owningDomain: .artworkPlanning
            ),
            paletteDesign: GenerationEngine3FacetPlaceholder(
                slot: .paletteDesign,
                owningDomain: .artworkPlanning
            ),
            regionDesign: GenerationEngine3FacetPlaceholder(
                slot: .regionDesign,
                owningDomain: .regionConstruction
            ),
            geometry: GenerationEngine3FacetPlaceholder(
                slot: .geometry,
                owningDomain: .geometryRefinement
            ),
            paintabilityFindings: GenerationEngine3FacetPlaceholder(
                slot: .paintabilityFindings,
                owningDomain: .paintabilityEvaluation
            ),
            labelPlan: GenerationEngine3FacetPlaceholder(
                slot: .labelPlan,
                owningDomain: .labelPlanning
            ),
            qualityRecord: GenerationEngine3FacetPlaceholder(
                slot: .qualityRecord,
                owningDomain: .qualityValidation
            ),
            publicationReadiness: GenerationEngine3FacetPlaceholder(
                slot: .publicationReadiness,
                owningDomain: .publication
            )
        )
    }

    /// All placeholders in architectural facet-catalogue order.
    var all: [GenerationEngine3FacetPlaceholder] {
        [
            sourceIdentity,
            sceneUnderstanding,
            artisticIntent,
            artworkPlan,
            paletteDesign,
            regionDesign,
            geometry,
            paintabilityFindings,
            labelPlan,
            qualityRecord,
            publicationReadiness,
        ]
    }

    /// Placeholder owned by the given domain, if this catalogue assigns one.
    func placeholder(ownedBy domain: GenerationEngine3Domain) -> GenerationEngine3FacetPlaceholder? {
        all.first { $0.owningDomain == domain }
    }

    /// Placeholder for the given facet slot.
    func placeholder(for slot: GenerationEngine3FacetSlot) -> GenerationEngine3FacetPlaceholder {
        switch slot {
        case .sourceIdentity: return sourceIdentity
        case .sceneUnderstanding: return sceneUnderstanding
        case .artisticIntent: return artisticIntent
        case .artworkPlan: return artworkPlan
        case .paletteDesign: return paletteDesign
        case .regionDesign: return regionDesign
        case .geometry: return geometry
        case .paintabilityFindings: return paintabilityFindings
        case .labelPlan: return labelPlan
        case .qualityRecord: return qualityRecord
        case .publicationReadiness: return publicationReadiness
        }
    }
}
