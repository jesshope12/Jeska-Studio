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
///
/// Citation records may be stored here because Scene Understanding owns this
/// facet. `presence` remains the observational stage. Stored records are not
/// a palette-coverage proof. That proof is `GenerationEngine3PhysicalColourCitationIndex`,
/// which is created only against a physical palette and is not serialized.
nonisolated struct GenerationEngine3SceneUnderstandingFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .sceneUnderstanding
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    var presence: GenerationEngine3FacetPresence

    /// Structural physical colour citation records. Empty until a pass is stored.
    ///
    /// One record per cited colour when published from a palette-validated index.
    /// Decoding restores these records and does not restore palette coverage.
    /// No roles, observations, or copied region geometry.
    private(set) var citations: [GenerationEngine3PhysicalColourCitation]

    /// In-memory mark that `citations` were published from a palette-validated index.
    ///
    /// Not serialized. A decoded facet keeps its records and leaves this false,
    /// so restored data cannot masquerade as coverage proven against a palette.
    private let publishedFromPaletteValidatedIndex: Bool

    init(
        presence: GenerationEngine3FacetPresence = .absent,
        citations: [GenerationEngine3PhysicalColourCitation] = [],
        publishedFromPaletteValidatedIndex: Bool = false
    ) {
        self.presence = presence
        self.citations = citations
        self.publishedFromPaletteValidatedIndex = publishedFromPaletteValidatedIndex
    }

    /// Whether this in-memory value was published from a palette-validated index.
    ///
    /// Independent of observational `presence`. False for a decoded facet, even
    /// when structural citation records are present. False when no citation pass
    /// has been published.
    var isCitationIndex: Bool {
        publishedFromPaletteValidatedIndex
            && !citations.isEmpty
            && Self.citationsAreStructurallyConsistent(citations)
    }

    /// Structural order and shared lineage. Empty is consistent and proves nothing.
    ///
    /// This does not consult a physical palette and is not coverage.
    private static func citationsAreStructurallyConsistent(
        _ citations: [GenerationEngine3PhysicalColourCitation]
    ) -> Bool {
        guard !citations.isEmpty else { return true }
        let identities = citations.map(\.colourIdentity)
        guard identities == identities.sorted() else { return false }
        guard Set(identities).count == identities.count else { return false }
        let first = citations[0]
        return citations.allSatisfy { citation in
            citation.palettePassIdentity == first.palettePassIdentity
                && citation.regionPassIdentity == first.regionPassIdentity
                && citation.sourceIdentity == first.sourceIdentity
                && citation.runIdentity == first.runIdentity
                && citation.configurationIdentity == first.configurationIdentity
        }
    }

    private enum CodingKeys: String, CodingKey {
        case presence
        case citations
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        presence = try container.decode(GenerationEngine3FacetPresence.self, forKey: .presence)
        let decodedCitations = try container.decodeIfPresent(
            [GenerationEngine3PhysicalColourCitation].self,
            forKey: .citations
        ) ?? []
        guard Self.citationsAreStructurallyConsistent(decodedCitations) else {
            throw DecodingError.dataCorruptedError(
                forKey: .citations,
                in: container,
                debugDescription: "Physical colour citation records are not a deterministic structural list."
            )
        }
        citations = decodedCitations
        publishedFromPaletteValidatedIndex = false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(presence, forKey: .presence)
        try container.encode(citations, forKey: .citations)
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
///
/// The strategy stage is `presence == .provisional` together with Planning
/// Decisions of category `.palette`. Those decisions are colour-economy,
/// harmony, and numbering posture. They are not a physical palette, not
/// paint colours, and not realised region–colour assignments.
nonisolated struct GenerationEngine3PaletteDesignFacet: Sendable, Hashable, Codable {
    static let slot: GenerationEngine3FacetSlot = .paletteDesign
    static let owningDomain: GenerationEngine3Domain = .artworkPlanning

    var presence: GenerationEngine3FacetPresence

    /// Plan-level Palette Strategy decisions.
    ///
    /// Empty until Artwork Planning records the strategy stage. Every stored
    /// decision is category `.palette`. Region Construction realisation is a
    /// later write and is not stored here.
    private(set) var strategyDecisions: [GenerationEngine3PlanningDecision]

    init(
        presence: GenerationEngine3FacetPresence = .absent,
        strategyDecisions: [GenerationEngine3PlanningDecision] = []
    ) {
        self.presence = presence
        self.strategyDecisions = strategyDecisions
    }

    /// Whether Artwork Planning has written Palette Strategy and realisation
    /// has not replaced it.
    var isStrategyStage: Bool {
        presence == .provisional
            && !strategyDecisions.isEmpty
            && strategyDecisions.allSatisfy { $0.category == .palette }
    }

    /// Strategy-stage facet for already-validated `.palette` Planning Decisions.
    ///
    /// Fail-closed when the decisions are empty, mixed-category, missing
    /// Artistic Intent lineage, or do not share one planning context.
    static func strategyStage(
        decisions: [GenerationEngine3PlanningDecision]
    ) throws -> GenerationEngine3PaletteDesignFacet {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Palette Design strategy stage requires at least one palette strategy decision."
            )
        }

        let context = decisions[0].context
        var seen: Set<GenerationEngine3PlanningDecisionIdentifier> = []
        for decision in decisions {
            guard decision.category == .palette else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Palette Design strategy stage requires Planning Decision category palette; found \(decision.category.rawValue)."
                )
            }
            guard decision.sourceFindingIdentifier != nil else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Palette Design strategy stage requires Artistic Intent lineage via sourceFindingIdentifier."
                )
            }
            guard decision.context == context else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Palette Design strategy decisions must share one Planning Decision context."
                )
            }
            guard seen.insert(decision.identifier).inserted else {
                throw GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Palette Design strategy stage requires unique Planning Decision identifiers."
                )
            }
        }

        return GenerationEngine3PaletteDesignFacet(
            presence: .provisional,
            strategyDecisions: decisions
        )
    }

    private enum CodingKeys: String, CodingKey {
        case presence
        case strategyDecisions
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        presence = try container.decode(GenerationEngine3FacetPresence.self, forKey: .presence)
        strategyDecisions = try container.decodeIfPresent(
            [GenerationEngine3PlanningDecision].self,
            forKey: .strategyDecisions
        ) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(presence, forKey: .presence)
        try container.encode(strategyDecisions, forKey: .strategyDecisions)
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
