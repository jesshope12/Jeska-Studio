//
//  GenerationEngine3PhysicalExportIntegrationTests.swift
//  Jeska StudioTests
//
//  Focused physical Export Integration suite (E3.71).
//  Export serialises admitted physical Publication. It does not generate
//  physical data, recalculate labels, or fall back to legacy ExportEngine.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalExportIntegrationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    private let previewBytes = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    private let lineArtBytes = Data([0x89, 0x50, 0x4E, 0x47, 0x0A, 0x0D])

    // MARK: - A. Valid complete physical Publication

    func testValidCompletePhysicalPublicationExportsSuccessfully() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let contract = try admit(publication, physical: request(from: artwork, publication: publication))
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )

        XCTAssertEqual(result.contents.palette.colours.count, artwork.palette.colourCount)
        XCTAssertFalse(result.contents.geometryData.isEmpty)
        XCTAssertEqual(result.contents.previewData, previewBytes)
        XCTAssertEqual(result.contents.lineArtData, lineArtBytes)
        XCTAssertNil(result.writeResult)
    }

    // MARK: - B. Missing physical Publication payload

    func testMissingPhysicalPublicationPayloadFailsClosed() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let semantic = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication
        )
        let contract = try XCTUnwrap(semantic.contract)
        XCTAssertNil(contract.physicalPayload)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: presentation()
            )
        ) { error in
            let exportError = error as? GenerationEngine3PhysicalExportError
            XCTAssertEqual(exportError?.reason, .missingPhysicalPayload)
        }
    }

    // MARK: - C. Invalid E3.69 quality

    func testInvalidPhysicalQualityFailsClosed() throws {
        var artwork = try makeArtwork()
        artwork.quality = GenerationEngine3PhysicalQualityValidationResult(
            outcome: .invalid,
            policy: artwork.quality.policy,
            passIdentity: artwork.quality.passIdentity,
            runIdentity: artwork.quality.runIdentity,
            configurationIdentity: artwork.quality.configurationIdentity,
            lineage: artwork.quality.lineage,
            measurements: artwork.quality.measurements,
            failures: artwork.quality.failures,
            failureTallies: artwork.quality.failureTallies
        )
        let contract = try physicallyBoundContract(from: artwork)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: presentation()
            )
        ) { error in
            XCTAssertEqual(
                (error as? GenerationEngine3PhysicalExportError)?.reason,
                .invalidPhysicalQuality
            )
        }
    }

    // MARK: - D. Quality lineage mismatch

    func testQualityLineageMismatchFailsClosed() throws {
        var artwork = try makeArtwork()
        let lineage = artwork.quality.lineage
        artwork.quality = GenerationEngine3PhysicalQualityValidationResult(
            outcome: .valid,
            policy: artwork.quality.policy,
            passIdentity: artwork.quality.passIdentity,
            runIdentity: artwork.quality.runIdentity,
            configurationIdentity: artwork.quality.configurationIdentity,
            lineage: GenerationEngine3PhysicalQualityLineage(
                sourceIdentity: lineage.sourceIdentity,
                rasterPolicy: lineage.rasterPolicy,
                palettePolicy: lineage.palettePolicy,
                palettePassIdentity: GenerationEngine3PhysicalPalettePassIdentity(
                    "pass-from-another-artwork"
                ),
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
            ),
            measurements: artwork.quality.measurements,
            failures: artwork.quality.failures,
            failureTallies: artwork.quality.failureTallies
        )
        let contract = try physicallyBoundContract(from: artwork)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: presentation()
            )
        ) { error in
            XCTAssertEqual(
                (error as? GenerationEngine3PhysicalExportError)?.reason,
                .qualityLineageMismatch
            )
        }
    }

    // MARK: - E / F. Palette source and paint numbers

    func testExportedPaletteComesFromPhysicalPaletteWithAuthoritativePaintNumbers() throws {
        let artwork = try makeHoleArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )

        let expected = artwork.palette.colours.sorted { $0.paintNumber < $1.paintNumber }
        XCTAssertEqual(result.contents.palette.colours.count, expected.count)
        for (exported, colour) in zip(result.contents.palette.colours, expected) {
            XCTAssertEqual(exported.displayNumber, colour.paintNumber)
            XCTAssertEqual(exported.id, "paint-\(colour.paintNumber)")
            XCTAssertEqual(exported.redBits, colour.identity.redBits)
            XCTAssertEqual(exported.greenBits, colour.identity.greenBits)
            XCTAssertEqual(exported.blueBits, colour.identity.blueBits)
            XCTAssertEqual(
                exported.red,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.red)
            )
            XCTAssertEqual(
                exported.green,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.green)
            )
            XCTAssertEqual(
                exported.blue,
                GenerationEngine3PhysicalExportColourProjection.displayByte(from: colour.rgb.blue)
            )
        }
        XCTAssertEqual(
            result.contents.palette.colours.map(\.displayNumber),
            expected.map(\.paintNumber)
        )
    }

    // MARK: - G / H. Geometry source and holes

    func testExportedGeometryComesFromPhysicalGeometryAndPreservesHoles() throws {
        let artwork = try makeHoleArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )
        let decoded = try PhysicalGeometryBinaryCodec.decode(result.contents.geometryData)

        XCTAssertEqual(decoded.formatVersion, PhysicalGeometryBinaryCodec.formatVersion)
        XCTAssertEqual(Int(decoded.width), artwork.regions.labelMap.width)
        XCTAssertEqual(Int(decoded.height), artwork.regions.labelMap.height)
        XCTAssertEqual(decoded.labelMap, artwork.regions.labelMap.rowMajorLabels)
        XCTAssertEqual(decoded.regions.count, artwork.regions.regionCount)

        let outer = try XCTUnwrap(artwork.regions.region(x: 0, y: 0))
        let hole = try XCTUnwrap(artwork.regions.region(x: 1, y: 1))
        XCTAssertNotEqual(outer.identity, hole.identity)

        let outerGeometry = try XCTUnwrap(
            artwork.geometries.geometry(regionIdentity: outer.identity)
        )
        XCTAssertEqual(outerGeometry.holeContours.count, 1)

        let exportedOuter = try XCTUnwrap(
            decoded.regions.first { $0.regionID == outer.label }
        )
        XCTAssertEqual(exportedOuter.paintNumber, UInt32(outer.paintNumber))
        XCTAssertEqual(exportedOuter.contours.count, outerGeometry.contours.count)
        XCTAssertEqual(
            exportedOuter.contours.filter { $0.kind == .hole }.count,
            1
        )
        XCTAssertEqual(
            exportedOuter.contours.map(\.kind),
            outerGeometry.contours.map { contour in
                contour.kind == .hole
                    ? PhysicalGeometryBinaryDecodedContour.Kind.hole
                    : PhysicalGeometryBinaryDecodedContour.Kind.outer
            }
        )
        for (exportedContour, contour) in zip(exportedOuter.contours, outerGeometry.contours) {
            XCTAssertEqual(exportedContour.vertices.count, contour.vertices.count)
            for (exportedVertex, vertex) in zip(exportedContour.vertices, contour.vertices) {
                XCTAssertEqual(Int(exportedVertex.x), vertex.x)
                XCTAssertEqual(Int(exportedVertex.y), vertex.y)
            }
        }
    }

    // MARK: - I. Annotation source

    func testExportedLabelPositionsComeFromPhysicalAnnotations() throws {
        let artwork = try makeArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )
        let decoded = try PhysicalGeometryBinaryCodec.decode(result.contents.geometryData)
        let region = try XCTUnwrap(artwork.regions.regions.first)
        let annotation = try XCTUnwrap(
            artwork.annotations.annotation(regionIdentity: region.identity)
        )
        let exported = try XCTUnwrap(
            decoded.regions.first { $0.regionID == region.label }
        )
        XCTAssertEqual(exported.labelX, annotation.position.x)
        XCTAssertEqual(exported.labelY, annotation.position.y)
        XCTAssertEqual(Int(exported.paintNumber), annotation.paintNumber)
    }

    // MARK: - J. No label recalculation

    func testExportUsesAnnotationWhenCentroidChanges() throws {
        var artwork = try makeArtwork()
        let region = try XCTUnwrap(artwork.regions.regions.first)
        let annotation = try XCTUnwrap(
            artwork.annotations.annotation(regionIdentity: region.identity)
        )
        let mutatedCentroid = GenerationEngine3PhysicalRegionCentroid(
            sumX: 99,
            sumY: 99,
            pixelCount: region.centroid.pixelCount
        )
        XCTAssertNotEqual(mutatedCentroid.x, annotation.position.x)
        XCTAssertNotEqual(mutatedCentroid.y, annotation.position.y)

        let mutatedRegion = GenerationEngine3PhysicalRegion(
            identity: region.identity,
            label: region.label,
            colourIdentity: region.colourIdentity,
            paintNumber: region.paintNumber,
            pixelCount: region.pixelCount,
            bounds: region.bounds,
            centroid: mutatedCentroid,
            spans: region.spans,
            rasterWidth: region.rasterWidth,
            rasterHeight: region.rasterHeight,
            lineage: region.lineage
        )
        artwork.regions = GenerationEngine3PhysicalRegions(
            policy: artwork.regions.policy,
            passIdentity: artwork.regions.passIdentity,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            lineage: artwork.regions.lineage,
            regions: [mutatedRegion],
            labelMap: artwork.regions.labelMap
        )
        let contract = try physicallyBoundContract(from: artwork)
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )
        let decoded = try PhysicalGeometryBinaryCodec.decode(result.contents.geometryData)
        let exported = try XCTUnwrap(decoded.regions.first)
        XCTAssertEqual(exported.labelX, annotation.position.x)
        XCTAssertEqual(exported.labelY, annotation.position.y)
        XCTAssertEqual(exported.centroidX, mutatedCentroid.x)
        XCTAssertEqual(exported.centroidY, mutatedCentroid.y)
        XCTAssertNotEqual(exported.labelX, exported.centroidX)
        XCTAssertNotEqual(exported.labelY, exported.centroidY)
    }

    // MARK: - K. No legacy fallback

    func testMissingPhysicalAuthorityDoesNotInvokeLegacyExport() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let semantic = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication
        )
        let contract = try XCTUnwrap(semantic.contract)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalExport.assemble(
                contract: contract,
                presentation: presentation()
            )
        ) { error in
            let exportError = try? XCTUnwrap(error as? GenerationEngine3PhysicalExportError)
            XCTAssertEqual(exportError?.reason, .missingPhysicalPayload)
            XCTAssertTrue(
                exportError?.detail.contains("ExportEngine") == true
            )
            XCTAssertTrue(
                exportError?.detail.contains("PaintableRegion") == true
            )
        }
    }

    // MARK: - L. Manifest / metadata lineage

    func testManifestAndMetadataPreservePublicationLineage() throws {
        let artwork = try makeArtwork()
        let publication = try makePublication(for: artwork)
        let contract = try admit(
            publication,
            physical: request(from: artwork, publication: publication)
        )
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation(title: "Physical Export Fixture")
        )

        XCTAssertEqual(
            result.contents.manifest.packageIdentifier,
            publication.context.artworkIdentity.provenanceString
        )
        XCTAssertEqual(
            result.contents.manifest.formatVersion,
            JeskaPackageContentsBuilder.formatVersion
        )
        let lineage = try XCTUnwrap(result.contents.metadata.physicalLineage)
        XCTAssertEqual(lineage.generationEngine, "generation-engine-3")
        XCTAssertEqual(lineage.exportSchema, "ge3.physical-export.v1")
        XCTAssertEqual(lineage.artworkIdentity, publication.context.artworkIdentity)
        XCTAssertEqual(lineage.sourceIdentity, artwork.authority.sourceIdentity)
        XCTAssertEqual(lineage.runIdentity, artwork.regions.runIdentity)
        XCTAssertEqual(lineage.configurationIdentity, artwork.regions.configurationIdentity)
        XCTAssertEqual(
            lineage.publicationPassIdentity,
            publication.context.publicationPassIdentity
        )
        XCTAssertEqual(lineage.rasterPolicy, "ge3.physical-raster.v1")
        XCTAssertEqual(lineage.palettePolicy, "ge3.physical-palette.v1")
        XCTAssertEqual(lineage.regionPolicy, "ge3.physical-regions.v1")
        XCTAssertEqual(lineage.geometryPolicy, "ge3.physical-geometry.v1")
        XCTAssertEqual(lineage.annotationPolicy, "ge3.physical-annotation.v1")
        XCTAssertEqual(lineage.qualityPolicy, "ge3.physical-quality.v1")
        XCTAssertEqual(result.contents.metadata.title, "Physical Export Fixture")
        XCTAssertEqual(
            result.contents.metadata.exportVersion,
            JeskaArtworkPhysicalLineage.exportSchemaIdentity
        )
    }

    // MARK: - M. Determinism

    func testIdenticalPhysicalPublicationExportsDeterministically() throws {
        let artwork = try makeHoleArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let first = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )
        let second = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )

        XCTAssertEqual(first.contents.geometryData, second.contents.geometryData)
        XCTAssertEqual(first.contents.palette, second.contents.palette)
        XCTAssertEqual(first.contents.manifest, second.contents.manifest)
        XCTAssertEqual(first.contents.metadata, second.contents.metadata)
        XCTAssertEqual(first.contents.previewData, second.contents.previewData)
        XCTAssertEqual(first.contents.lineArtData, second.contents.lineArtData)

        let paletteBytes = try PackageJSONEncoder.encode(
            first.contents.palette,
            file: .palette
        )
        let paletteBytesAgain = try PackageJSONEncoder.encode(
            second.contents.palette,
            file: .palette
        )
        XCTAssertEqual(paletteBytes, paletteBytesAgain)
    }

    // MARK: - N / O. Round-trip and package completeness

    func testWrittenPackageRoundTripsPhysicalContentAndContainsRequiredFiles() throws {
        let artwork = try makeHoleArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let packageURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("e3-71-physical-export.jeska", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: packageURL) }

        let result = try GenerationEngine3PhysicalExport.export(
            contract: contract,
            presentation: presentation(title: "Hole Artwork"),
            to: packageURL
        )
        XCTAssertEqual(result.writeResult?.packageURL, packageURL)

        let required = JeskaPackageFile.allCases.map(\.fileName)
        for fileName in required {
            let fileURL = packageURL.appendingPathComponent(fileName)
            XCTAssertTrue(
                FileManager.default.fileExists(atPath: fileURL.path),
                "Missing required package file \(fileName)"
            )
        }

        let palette = try JSONDecoder().decode(
            JeskaPackagePalette.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("palette.json"))
        )
        XCTAssertEqual(palette.colours.map(\.displayNumber), [1, 2])
        XCTAssertEqual(
            palette.colours.map(\.redBits),
            artwork.palette.colours.sorted { $0.paintNumber < $1.paintNumber }.map { $0.identity.redBits }
        )

        let geometry = try PhysicalGeometryBinaryCodec.decode(
            Data(contentsOf: packageURL.appendingPathComponent("geometry.bin"))
        )
        XCTAssertEqual(geometry.formatVersion, 3)
        XCTAssertEqual(geometry.regions.count, 2)
        XCTAssertTrue(geometry.regions.contains { region in
            region.contours.contains { $0.kind == .hole }
        })
        XCTAssertEqual(geometry.labelMap, artwork.regions.labelMap.rowMajorLabels)

        let metadata = try JSONDecoder().decode(
            JeskaArtworkMetadata.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("metadata.json"))
        )
        XCTAssertEqual(metadata.physicalLineage?.sourceIdentity, artwork.authority.sourceIdentity)
        XCTAssertEqual(metadata.physicalLineage?.exportSchema, "ge3.physical-export.v1")

        let manifest = try JSONDecoder().decode(
            JeskaPackageManifest.self,
            from: Data(contentsOf: packageURL.appendingPathComponent("manifest.json"))
        )
        XCTAssertEqual(Set(manifest.files), Set(required))
    }

    // MARK: - P. Binary format

    func testGeometryBinaryUsesExplicitLittleEndianVersionThreeLayout() throws {
        let artwork = try makeArtwork()
        let contract = try physicallyAdmittedContract(from: artwork)
        let result = try GenerationEngine3PhysicalExport.assemble(
            contract: contract,
            presentation: presentation()
        )
        let data = result.contents.geometryData
        XCTAssertEqual(Data(data.prefix(4)), GeometryBinaryEncoder.magic)
        XCTAssertEqual(readUInt32(data, at: 4), GeometryBinaryEncoder.physicalFormatVersion)
        XCTAssertEqual(readUInt32(data, at: 8), 2)
        XCTAssertEqual(readUInt32(data, at: 12), 2)
        XCTAssertEqual(readUInt32(data, at: 16), 1)
        XCTAssertEqual(
            try PublishedGeometryHeaderReader.regionCount(from: data),
            1
        )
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

    private func presentation(title: String = "Physical Export") -> GenerationEngine3PhysicalExportPresentation {
        GenerationEngine3PhysicalExportPresentation(
            previewData: previewBytes,
            lineArtData: lineArtBytes,
            artworkTitle: title
        )
    }

    private func physicallyAdmittedContract(from artwork: Artwork) throws -> GenerationEngine3PublicationExportContract {
        let publication = try makePublication(for: artwork)
        return try admit(publication, physical: request(from: artwork, publication: publication))
    }

    /// Binds a payload onto a contract without re-running Publication admission.
    /// Used to test Export's own fail-closed gate.
    private func physicallyBoundContract(from artwork: Artwork) throws -> GenerationEngine3PublicationExportContract {
        let publication = try makePublication(for: artwork)
        let source = GenerationEngine3PublicationExportSource(publication: publication)
        let payload = GenerationEngine3PhysicalPublicationPayload(
            decodedSource: artwork.authority,
            physicalPalette: artwork.palette,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            physicalQuality: artwork.quality,
            publicationPassIdentity: publication.context.publicationPassIdentity
        )
        return GenerationEngine3PublicationExportContract(
            source: source,
            physicalPayload: payload
        )
    }

    private func admit(
        _ publication: GenerationEngine3Publication,
        physical: GenerationEngine3PhysicalPublicationRequest
    ) throws -> GenerationEngine3PublicationExportContract {
        let result = GenerationEngine3PublicationExportAdmissionPolicy.admit(
            publication: publication,
            physical: physical
        )
        return try XCTUnwrap(result.contract)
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

    private func makePublication(for artwork: Artwork) throws -> GenerationEngine3Publication {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-physical-export"),
            runIdentity: artwork.regions.runIdentity,
            sourceIdentity: artwork.authority.sourceIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-physical-export"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-physical-export"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-physical-export"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-physical-export"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-physical-export"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-physical-export"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-physical-export")
        )
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3PublicationDecision(
                identifier: GenerationEngine3PublicationDecisionIdentifier("pub-decision-physical-export"),
                category: .confidence,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "physical-export-integration"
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
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        return try makeArtwork(
            pixels: Array(repeating: red, count: 4),
            width: 2,
            height: 2,
            sourceIdentity: GenerationEngine3SourceIdentity("source-physical-export-solid")
        )
    }

    private func makeHoleArtwork() throws -> Artwork {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        return try makeArtwork(
            pixels: [
                red, red, red,
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 3,
            sourceIdentity: GenerationEngine3SourceIdentity("source-physical-export-hole")
        )
    }

    private func makeArtwork(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> Artwork {
        let runIdentity = GenerationEngine3RunIdentity("run-physical-export")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-physical-export")
        let authority = try makeAuthority(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-export")
        )
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-for-export")
        )
        let regions = validatedRegions.regions
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: validatedRegions,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-for-export")
        )
        let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass-physical-annotation-for-export")
        )
        let quality = GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: authority,
            physicalPalette: palette,
            physicalRegions: regions,
            physicalGeometries: geometries,
            physicalAnnotations: annotations,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalQualityPassIdentity("pass-physical-quality-for-export")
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
            decoderImplementationIdentity: "test-physical-export-fixture",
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

    private func readUInt32(_ data: Data, at offset: Int) -> UInt32 {
        var value: UInt32 = 0
        withUnsafeMutableBytes(of: &value) { destination in
            data.copyBytes(to: destination, from: offset..<(offset + 4))
        }
        return UInt32(littleEndian: value)
    }
}
