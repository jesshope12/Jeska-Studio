//
//  GenerationEngine3ArtworkFacetTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 strongly typed Artwork Facets.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkFacetTests: XCTestCase {

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Default construction

    func testFacetsDefaultToAbsentPresence() {
        let facets = GenerationEngine3CanonicalArtworkFacets()

        XCTAssertEqual(facets.sourceIdentity.presence, .absent)
        XCTAssertEqual(facets.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(facets.artisticIntent.presence, .absent)
        XCTAssertEqual(facets.artworkPlan.presence, .absent)
        XCTAssertEqual(facets.paletteDesign.presence, .absent)
        XCTAssertEqual(facets.region.presence, .absent)
        XCTAssertEqual(facets.geometry.presence, .absent)
        XCTAssertEqual(facets.paintabilityFindings.presence, .absent)
        XCTAssertEqual(facets.annotation.presence, .absent)
        XCTAssertEqual(facets.quality.presence, .absent)
        XCTAssertEqual(facets.publication.presence, .absent)
    }

    func testIndividualFacetDefaultConstruction() {
        XCTAssertEqual(GenerationEngine3SceneUnderstandingFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3ArtisticIntentFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3ArtworkPlanFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3RegionFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3QualityFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3AnnotationFacet().presence, .absent)
        XCTAssertEqual(GenerationEngine3PublicationFacet().presence, .absent)
    }

    // MARK: - Facet creation

    func testFacetCreationPreservesExplicitPresence() {
        let scene = GenerationEngine3SceneUnderstandingFacet(presence: .current)
        let plan = GenerationEngine3ArtworkPlanFacet(presence: .provisional)
        let region = GenerationEngine3RegionFacet(presence: .invalidatedByReentry)
        let quality = GenerationEngine3QualityFacet(presence: .supersededWithinRun)

        XCTAssertEqual(scene.presence, .current)
        XCTAssertEqual(plan.presence, .provisional)
        XCTAssertEqual(region.presence, .invalidatedByReentry)
        XCTAssertEqual(quality.presence, .supersededWithinRun)
    }

    // MARK: - Ownership

    func testFacetOwnershipMatchesArchitecture() {
        XCTAssertEqual(GenerationEngine3SourceIdentityFacet.owningDomain, .import)
        XCTAssertEqual(GenerationEngine3SourceIdentityFacet.slot, .sourceIdentity)

        XCTAssertEqual(GenerationEngine3SceneUnderstandingFacet.owningDomain, .sceneUnderstanding)
        XCTAssertEqual(GenerationEngine3SceneUnderstandingFacet.slot, .sceneUnderstanding)

        XCTAssertEqual(GenerationEngine3ArtisticIntentFacet.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticIntentFacet.slot, .artisticIntent)

        XCTAssertEqual(GenerationEngine3ArtworkPlanFacet.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3ArtworkPlanFacet.slot, .artworkPlan)

        XCTAssertEqual(GenerationEngine3PaletteDesignFacet.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3PaletteDesignFacet.slot, .paletteDesign)

        XCTAssertEqual(GenerationEngine3RegionFacet.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionFacet.slot, .regionDesign)

        XCTAssertEqual(GenerationEngine3GeometryFacet.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3GeometryFacet.slot, .geometry)

        XCTAssertEqual(GenerationEngine3PaintabilityFindingsFacet.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityFindingsFacet.slot, .paintabilityFindings)

        XCTAssertEqual(GenerationEngine3AnnotationFacet.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationFacet.slot, .labelPlan)

        XCTAssertEqual(GenerationEngine3QualityFacet.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityFacet.slot, .qualityRecord)

        XCTAssertEqual(GenerationEngine3PublicationFacet.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationFacet.slot, .publicationReadiness)
    }

    // MARK: - Codable

    func testFacetCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3SceneUnderstandingFacet(presence: .current)),
            GenerationEngine3SceneUnderstandingFacet(presence: .current)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtisticIntentFacet(presence: .provisional)),
            GenerationEngine3ArtisticIntentFacet(presence: .provisional)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtworkPlanFacet(presence: .absent)),
            GenerationEngine3ArtworkPlanFacet(presence: .absent)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3RegionFacet(presence: .current)),
            GenerationEngine3RegionFacet(presence: .current)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3QualityFacet(presence: .current)),
            GenerationEngine3QualityFacet(presence: .current)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3AnnotationFacet(presence: .provisional)),
            GenerationEngine3AnnotationFacet(presence: .provisional)
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PublicationFacet(presence: .absent)),
            GenerationEngine3PublicationFacet(presence: .absent)
        )
    }

    func testFacetCatalogueCodableRoundTrip() throws {
        let original = GenerationEngine3CanonicalArtworkFacets(
            sceneUnderstanding: GenerationEngine3SceneUnderstandingFacet(presence: .current),
            artworkPlan: GenerationEngine3ArtworkPlanFacet(presence: .provisional),
            region: GenerationEngine3RegionFacet(presence: .current),
            quality: GenerationEngine3QualityFacet(presence: .current),
            publication: GenerationEngine3PublicationFacet(presence: .absent)
        )
        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.sceneUnderstanding.presence, .current)
        XCTAssertEqual(decoded.artworkPlan.presence, .provisional)
        XCTAssertEqual(decoded.region.presence, .current)
        XCTAssertEqual(decoded.quality.presence, .current)
        XCTAssertEqual(decoded.annotation.presence, .absent)
    }

    func testFacetPresenceCodableRoundTrip() throws {
        for presence in GenerationEngine3FacetPresence.allCases {
            XCTAssertEqual(try roundTrip(presence), presence)
        }
    }

    // MARK: - Canonical Artwork Model integration

    func testCanonicalArtworkModelOwnsTypedFacets() {
        let model = GenerationEngine3CanonicalArtworkModel(
            identity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
                runIdentity: GenerationEngine3RunIdentity("run-1"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-1")
            )
        )

        XCTAssertEqual(model.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(model.artisticIntent.presence, .absent)
        XCTAssertEqual(model.artworkPlan.presence, .absent)
        XCTAssertEqual(model.region.presence, .absent)
        XCTAssertEqual(model.quality.presence, .absent)
        XCTAssertEqual(model.annotation.presence, .absent)
        XCTAssertEqual(model.publication.presence, .absent)

        XCTAssertEqual(
            type(of: model.sceneUnderstanding).owningDomain,
            .sceneUnderstanding
        )
        XCTAssertEqual(
            type(of: model.artworkPlan).owningDomain,
            .artworkPlanning
        )
        XCTAssertEqual(
            type(of: model.region).owningDomain,
            .regionConstruction
        )
        XCTAssertEqual(
            type(of: model.quality).owningDomain,
            .qualityValidation
        )
        XCTAssertEqual(
            type(of: model.annotation).owningDomain,
            .labelPlanning
        )
        XCTAssertEqual(
            type(of: model.publication).owningDomain,
            .publication
        )
    }

    func testModelCodableRoundTripPreservesTypedFacets() throws {
        let model = GenerationEngine3CanonicalArtworkModel(
            identity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-facet"),
                runIdentity: GenerationEngine3RunIdentity("run-facet"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-facet")
            )
        )

        let decoded = try roundTrip(model)

        XCTAssertEqual(decoded.facets, model.facets)
        XCTAssertEqual(decoded.sceneUnderstanding, GenerationEngine3SceneUnderstandingFacet())
        XCTAssertEqual(decoded.region, GenerationEngine3RegionFacet())
        XCTAssertEqual(decoded.quality, GenerationEngine3QualityFacet())
        XCTAssertEqual(decoded.publication, GenerationEngine3PublicationFacet())
    }

    func testRunOwnedModelExposesTypedFacets() {
        let run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-facets"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-facets")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-facets"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-facets")
            )
        )

        XCTAssertEqual(run.canonicalArtwork.facets.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.region.presence, .absent)
        XCTAssertEqual(
            type(of: run.canonicalArtwork.artisticIntent).slot,
            .artisticIntent
        )
    }
}
