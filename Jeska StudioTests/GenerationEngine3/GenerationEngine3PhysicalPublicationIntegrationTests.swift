//
//  GenerationEngine3PhysicalPublicationIntegrationTests.swift
//  Jeska StudioTests
//
//  Focused physical Publication Integration suite (E3.70).
//  Publication assembles and admits existing physical authorities.
//  It does not generate, repair, export, or promote legacy output.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalPublicationIntegrationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Fully valid physical artwork

    func testFullyValidPhysicalArtworkIsAdmitted() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        let contract = try XCTUnwrap(result.contract)
        let payload = try XCTUnwrap(contract.physicalPayload)

        XCTAssertTrue(result.isAdmitted)
        XCTAssertTrue(contract.isPhysicallyAdmitted)
        XCTAssertEqual(contract.publicationState, .publicationReady)
        XCTAssertEqual(payload.decodedSource, artwork.authority)
        XCTAssertEqual(payload.physicalPalette, artwork.palette)
        XCTAssertEqual(payload.physicalRegions, artwork.regions)
        XCTAssertEqual(payload.physicalGeometries, artwork.geometries)
        XCTAssertEqual(payload.physicalAnnotations, artwork.annotations)
        XCTAssertEqual(payload.physicalQuality.outcome, .valid)
        XCTAssertEqual(payload.publicationPassIdentity, publication.context.publicationPassIdentity)
        XCTAssertEqual(contract.publication, publication)
    }

    // MARK: - B–G. Missing physical authorities

    func testMissingPhysicalRasterFailsClosed() throws {
        try assertMissing({ $0.authority = nil }, .missingPhysicalRaster)
    }

    func testMissingPhysicalPaletteFailsClosed() throws {
        try assertMissing({ $0.palette = nil }, .missingPhysicalPalette)
    }

    func testMissingPhysicalRegionsFailsClosed() throws {
        try assertMissing({ $0.regions = nil }, .missingPhysicalRegions)
    }

    func testMissingPhysicalGeometryFailsClosed() throws {
        try assertMissing({ $0.geometries = nil }, .missingPhysicalGeometry)
    }

    func testMissingPhysicalAnnotationsFailsClosed() throws {
        try assertMissing({ $0.annotations = nil }, .missingPhysicalAnnotations)
    }

    func testMissingPhysicalQualityResultFailsClosed() throws {
        try assertMissing({ $0.quality = nil }, .missingPhysicalQualityResult)
    }

    // MARK: - H. Invalid physical quality

    func testInvalidPhysicalQualityResultFailsClosed() throws {
        var artwork = try makeArtwork()
        let originalPalette = artwork.palette
        artwork.palette = GenerationEngine3PhysicalPalette(
            policy: originalPalette.policy,
            passIdentity: originalPalette.passIdentity,
            runIdentity: originalPalette.runIdentity,
            configurationIdentity: originalPalette.configurationIdentity,
            rasterBinding: originalPalette.rasterBinding,
            colours: []
        )
        let invalidQuality = validate(artwork)
        XCTAssertEqual(invalidQuality.outcome, .invalid)

        artwork.palette = originalPalette
        artwork.quality = invalidQuality

        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .invalidPhysicalQualityResult)
        XCTAssertEqual(result.error?.domain, .publication)
        XCTAssertNil(result.contract)
    }

    // MARK: - I. Quality lineage mismatch

    func testQualityLineageMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        let lineage = artwork.quality.lineage
        let mismatchedLineage = GenerationEngine3PhysicalQualityLineage(
            sourceIdentity: lineage.sourceIdentity,
            rasterPolicy: lineage.rasterPolicy,
            palettePolicy: lineage.palettePolicy,
            palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-from-another-artwork"),
            regionPolicy: lineage.regionPolicy,
            regionPassIdentity: lineage.regionPassIdentity,
            geometryPolicy: lineage.geometryPolicy,
            geometryPassIdentity: lineage.geometryPassIdentity,
            annotationPolicy: lineage.annotationPolicy,
            annotationPassIdentity: lineage.annotationPassIdentity,
            decoderImplementationIdentity: lineage.decoderImplementationIdentity,
            sourceColourInterpretation: lineage.sourceColourInterpretation,
            width: lineage.width,
            height: lineage.height,
            pixelCount: lineage.pixelCount,
            encodedByteCount: lineage.encodedByteCount
        )
        artwork.quality = GenerationEngine3PhysicalQualityValidationResult(
            outcome: .valid,
            policy: artwork.quality.policy,
            passIdentity: artwork.quality.passIdentity,
            runIdentity: artwork.quality.runIdentity,
            configurationIdentity: artwork.quality.configurationIdentity,
            lineage: mismatchedLineage,
            measurements: artwork.quality.measurements,
            failures: artwork.quality.failures,
            failureTallies: artwork.quality.failureTallies
        )

        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .qualityLineageMismatch)
    }

    // MARK: - J. Source/run/configuration mismatch

    func testSourceRunConfigurationMismatchFailsClosed() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(
            for: artwork,
            runIdentity: GenerationEngine3RunIdentity("run-does-not-match-physical")
        )
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .runIdentityMismatch)
    }

    // MARK: - K. Unknown physical policy

    func testUnknownPhysicalPolicyFailsClosed() throws {
        var artwork = try makeArtwork()
        artwork.palette = GenerationEngine3PhysicalPalette(
            policy: GenerationEngine3PhysicalPalettePolicy(identifier: "ge3.physical-palette.unknown"),
            passIdentity: artwork.palette.passIdentity,
            runIdentity: artwork.palette.runIdentity,
            configurationIdentity: artwork.palette.configurationIdentity,
            rasterBinding: artwork.palette.rasterBinding,
            colours: artwork.palette.colours
        )
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .unknownPhysicalPolicy)
    }

    // MARK: - L. Region/geometry mismatch

    func testRegionGeometryMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        let geometry = try XCTUnwrap(artwork.geometries.geometries.first)
        let foreignRegion = GenerationEngine3PhysicalRegionIdentity(
            regionPolicyIdentifier: artwork.regions.policy.identifier,
            colourIdentity: geometry.regionIdentity.colourIdentity,
            seedPixelIndex: 99_999
        )
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [
                GenerationEngine3PhysicalGeometry(
                    identity: geometry.identity,
                    regionIdentity: foreignRegion,
                    regionLabel: geometry.regionLabel,
                    contours: geometry.contours,
                    bounds: geometry.bounds,
                    rasterWidth: geometry.rasterWidth,
                    rasterHeight: geometry.rasterHeight,
                    lineage: geometry.lineage,
                    validity: geometry.validity
                )
            ]
        )
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .regionGeometryMismatch)
    }

    // MARK: - M. Region/annotation mismatch

    func testRegionAnnotationMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        let annotation = try XCTUnwrap(artwork.annotations.annotations.first)
        let foreignRegion = GenerationEngine3PhysicalRegionIdentity(
            regionPolicyIdentifier: artwork.regions.policy.identifier,
            colourIdentity: annotation.regionIdentity.colourIdentity,
            seedPixelIndex: 88_888
        )
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: [
                GenerationEngine3PhysicalAnnotation(
                    identity: annotation.identity,
                    regionIdentity: foreignRegion,
                    regionLabel: annotation.regionLabel,
                    geometryIdentity: annotation.geometryIdentity,
                    paintNumber: annotation.paintNumber,
                    position: annotation.position,
                    placementMethod: annotation.placementMethod,
                    rasterWidth: annotation.rasterWidth,
                    rasterHeight: annotation.rasterHeight,
                    lineage: annotation.lineage,
                    validity: annotation.validity
                )
            ]
        )
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .regionAnnotationMismatch)
    }

    // MARK: - N. Annotation/paint mismatch

    func testAnnotationPaintMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        let annotation = try XCTUnwrap(artwork.annotations.annotations.first)
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: [
                GenerationEngine3PhysicalAnnotation(
                    identity: annotation.identity,
                    regionIdentity: annotation.regionIdentity,
                    regionLabel: annotation.regionLabel,
                    geometryIdentity: annotation.geometryIdentity,
                    paintNumber: annotation.paintNumber + 7,
                    position: annotation.position,
                    placementMethod: annotation.placementMethod,
                    rasterWidth: annotation.rasterWidth,
                    rasterHeight: annotation.rasterHeight,
                    lineage: annotation.lineage,
                    validity: annotation.validity
                )
            ]
        )
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .annotationPaintMismatch)
    }

    // MARK: - O. Cardinality mismatch

    func testCardinalityMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: []
        )
        let publication = try makePublication(for: artwork)
        let result = admit(publication, physical: request(from: artwork, publication: publication))
        XCTAssertEqual(result.error?.physicalPublicationReason, .cardinalityMismatch)
    }

    // MARK: - P. Publication identity invalid

    func testInvalidPublicationIdentityFailsClosed() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        var physical = request(from: artwork, publication: publication)
        physical = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: physical.decodedSource,
            physicalPalette: physical.physicalPalette,
            physicalRegions: physical.physicalRegions,
            physicalGeometries: physical.physicalGeometries,
            physicalAnnotations: physical.physicalAnnotations,
            physicalQuality: physical.physicalQuality,
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("")
        )
        let result = admit(publication, physical: physical)
        XCTAssertEqual(result.error?.physicalPublicationReason, .invalidPublicationIdentity)
    }

    func testMismatchedPublicationPassIdentityFailsClosed() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        var physical = request(from: artwork, publication: publication)
        physical = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: physical.decodedSource,
            physicalPalette: physical.physicalPalette,
            physicalRegions: physical.physicalRegions,
            physicalGeometries: physical.physicalGeometries,
            physicalAnnotations: physical.physicalAnnotations,
            physicalQuality: physical.physicalQuality,
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("other-publication-pass")
        )
        let result = admit(publication, physical: physical)
        XCTAssertEqual(result.error?.physicalPublicationReason, .invalidPublicationIdentity)
    }

    // MARK: - Q. Non-mutation

    func testValidCompletePayloadRemainsImmutable() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let beforeAuthority = artwork.authority
        let beforePalette = artwork.palette
        let beforeRegions = artwork.regions
        let beforeGeometries = artwork.geometries
        let beforeAnnotations = artwork.annotations
        let beforeQuality = artwork.quality
        let beforePublication = publication

        let contract = try XCTUnwrap(
            admit(publication, physical: request(from: artwork, publication: publication)).contract
        )

        XCTAssertEqual(artwork.authority, beforeAuthority)
        XCTAssertEqual(artwork.palette, beforePalette)
        XCTAssertEqual(artwork.regions, beforeRegions)
        XCTAssertEqual(artwork.geometries, beforeGeometries)
        XCTAssertEqual(artwork.annotations, beforeAnnotations)
        XCTAssertEqual(artwork.quality, beforeQuality)
        XCTAssertEqual(publication, beforePublication)
        XCTAssertEqual(contract.physicalPayload?.decodedSource, beforeAuthority)
        XCTAssertEqual(contract.physicalPayload?.physicalPalette, beforePalette)
        XCTAssertEqual(contract.publication, beforePublication)
    }

    // MARK: - R. Determinism

    func testSamePhysicalInputsProduceIdenticalPublicationRepresentation() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let physical = request(from: artwork, publication: publication)
        let first = try XCTUnwrap(admit(publication, physical: physical).contract)
        let second = try XCTUnwrap(admit(publication, physical: physical).contract)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.physicalPayload, second.physicalPayload)
        XCTAssertEqual(first.publication, second.publication)
    }

    // MARK: - S. Legacy fallback prohibited

    func testIncompletePhysicalPayloadIsNotFilledFromLegacyData() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let physical = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: artwork.authority,
            physicalPalette: nil,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            physicalQuality: artwork.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
        let result = admit(publication, physical: physical)
        XCTAssertEqual(result.error?.physicalPublicationReason, .missingPhysicalPalette)
        XCTAssertTrue(result.error?.detail.contains("Legacy palette") == true)
        XCTAssertNil(result.contract?.physicalPayload)
    }

    func testSemanticAdmissionDoesNotInventPhysicalPayload() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let semantic = GenerationEngine3PublicationExportAdmissionPolicy.admit(publication: publication)
        let contract = try XCTUnwrap(semantic.contract)
        XCTAssertNil(contract.physicalPayload)
        XCTAssertFalse(contract.isPhysicallyAdmitted)
        let encoded = try JSONEncoder().encode(contract)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("PaletteAssignmentResult"))
        XCTAssertFalse(json.contains("PaintableRegion"))
        XCTAssertFalse(json.contains("RegionLabelMap"))
        XCTAssertFalse(json.contains("geometry.bin"))
    }

    // MARK: - T. Existing Runtime Composition regression

    func testExistingRuntimeCompositionRemainsValidWithoutPhysicalPayload() throws {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "runtime-composition-fixture",
            sourceKind: .rasterImage,
            suitability: .suitable
        )
        let run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("runtime-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("runtime-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("runtime-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("runtime-posture")
            )
        )
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: descriptor.derivedSourceIdentity,
            sourceReference: descriptor.sourceReference
        )
        let passes = GenerationEngine3RuntimePassIdentities(
            observation: GenerationEngine3ObservationPassIdentity("runtime-observe"),
            visualEvidence: GenerationEngine3VisualEvidencePassIdentity("runtime-visual"),
            artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity("runtime-interpret"),
            artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity("runtime-plan"),
            artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity("runtime-author"),
            regionConstruction: GenerationEngine3RegionConstructionPassIdentity("runtime-construct"),
            geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity("runtime-refine"),
            paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity("runtime-evaluate"),
            qualityValidation: GenerationEngine3QualityValidationPassIdentity("runtime-validate"),
            annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("runtime-annotate"),
            publication: GenerationEngine3PublicationPassIdentity("runtime-publish")
        )

        let composed = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes
        )
        XCTAssertEqual(composed.publication.publication.publicationState, .publicationReady)
        XCTAssertTrue(composed.publicationExportContract.isExportEligible)
        XCTAssertNil(composed.physicalPublicationPayload)
        XCTAssertNil(composed.publicationExportContract.physicalPayload)
        XCTAssertNotEqual(composed.run.lifecycleStage, .published)
    }

    // MARK: - Helpers

    private struct Artwork {
        var authority: GenerationEngine3DecodedSourceAuthority
        var palette: GenerationEngine3PhysicalPalette
        var regions: GenerationEngine3PhysicalRegions
        var geometries: GenerationEngine3PhysicalGeometries
        var annotations: GenerationEngine3PhysicalAnnotations
        var quality: GenerationEngine3PhysicalQualityValidationResult
    }

    private struct OptionalArtwork {
        var authority: GenerationEngine3DecodedSourceAuthority?
        var palette: GenerationEngine3PhysicalPalette?
        var regions: GenerationEngine3PhysicalRegions?
        var geometries: GenerationEngine3PhysicalGeometries?
        var annotations: GenerationEngine3PhysicalAnnotations?
        var quality: GenerationEngine3PhysicalQualityValidationResult?
    }

    private func assertMissing(
        _ mutate: (inout OptionalArtwork) -> Void,
        _ reason: GenerationEngine3PhysicalPublicationFailureReason
    ) throws {
        let artwork = try makeArtwork()
        var optional = OptionalArtwork(
            authority: artwork.authority,
            palette: artwork.palette,
            regions: artwork.regions,
            geometries: artwork.geometries,
            annotations: artwork.annotations,
            quality: artwork.quality
        )
        mutate(&optional)
        let publication = try makePublication(for: artwork)
        let physical = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: optional.authority,
            physicalPalette: optional.palette,
            physicalRegions: optional.regions,
            physicalGeometries: optional.geometries,
            physicalAnnotations: optional.annotations,
            physicalQuality: optional.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
        let result = admit(publication, physical: physical)
        XCTAssertEqual(result.error?.physicalPublicationReason, reason)
        XCTAssertEqual(result.error?.domain, .publication)
        XCTAssertNil(result.contract)
    }

    private func admit(
        _ publication: GenerationEngine3Publication,
        physical: GenerationEngine3PhysicalPublicationRequest
    ) -> GenerationEngine3PublicationExportAdmissionResult {
        GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: physical
        )
    }

    private func request(
        from artwork: Artwork,
        publication: GenerationEngine3Publication
    ) -> GenerationEngine3PhysicalPublicationRequest {
        GenerationEngine3PhysicalPublicationRequest(
            decodedSource: artwork.authority,
            physicalPalette: artwork.palette,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            physicalQuality: artwork.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
    }

    private func makePublication(
        for artwork: Artwork,
        runIdentity: GenerationEngine3RunIdentity? = nil
    ) throws -> GenerationEngine3Publication {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-physical-publication"),
            runIdentity: runIdentity ?? artwork.regions.runIdentity,
            sourceIdentity: artwork.authority.sourceIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-physical-publication"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-physical-publication"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-physical-publication"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-physical-publication"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-physical-publication"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-physical-publication"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-physical-publication")
        )
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3PublicationDecision(
                identifier: GenerationEngine3PublicationDecisionIdentifier("pub-decision-physical"),
                category: .confidence,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "physical-publication-integration"
            )
        )
        return try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )
    }

    private func makeArtwork() throws -> Artwork {
        let pixels = try Array(
            repeating: GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0),
            count: 4
        )
        let sourceIdentity = GenerationEngine3SourceIdentity("source-physical-publication-default")
        let runIdentity = GenerationEngine3RunIdentity("run-physical-publication-default")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-physical-publication-default")
        let authority = try makeAuthority(
            pixels: pixels,
            width: 2,
            height: 2,
            sourceIdentity: sourceIdentity
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-publication")
        )
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-for-publication")
        )
        let regions = validatedRegions.regions
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: validatedRegions,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-for-publication")
        )
        let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass-physical-annotation-for-publication")
        )
        let quality = GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: authority,
            physicalPalette: palette,
            physicalRegions: regions,
            physicalGeometries: geometries,
            physicalAnnotations: annotations,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalQualityPassIdentity("pass-physical-quality-for-publication")
        )
        XCTAssertEqual(quality.outcome, .valid)
        return Artwork(
            authority: authority,
            palette: palette,
            regions: regions,
            geometries: geometries,
            annotations: annotations,
            quality: quality
        )
    }

    private func validate(_ artwork: Artwork) -> GenerationEngine3PhysicalQualityValidationResult {
        GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: artwork.authority,
            physicalPalette: artwork.palette,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            passIdentity: artwork.quality.passIdentity
        )
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let raster = try GenerationEngine3PhysicalRaster(
            width: width,
            height: height,
            pixels: pixels
        )
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let encodedBytes = try Data(contentsOf: url)
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: sourceIdentity,
            sourceReference: reference,
            encodedBytes: encodedBytes,
            container: .png
        )
        return try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: snapshot,
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "test-physical-publication-fixture",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: width,
                decodedHeight: height,
                decodedPixelCount: pixels.count,
                canonicalRasterBytes: pixels.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
    }
}
