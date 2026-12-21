//
//  GenerationEngine3StudioServiceTests.swift
//  Jeska StudioTests
//
//  S1.0 — Studio Engine 3 service uses E3.64–E3.71 production APIs.
//  Does not import the E3.72 test-only sequencer.
//

import Darwin
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StudioServiceTests: XCTestCase {
    func testValidSourceProducesPhysicalOutputPublicationAndExportAssembly() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-service-fixture",
            artworkTitle: "Studio Engine 3 Fixture"
        )

        XCTAssertGreaterThan(result.physicalColourCount, 0)
        XCTAssertGreaterThan(result.physicalRegionCount, 0)
        XCTAssertEqual(result.physicalColourCount, result.packageContents.palette.colours.count)
        XCTAssertEqual(result.physicalRegionCount, result.packageContents.metadata.regionCount)
        XCTAssertEqual(
            result.publicationExportContract.publication.publicationState,
            .publicationReady
        )
        XCTAssertTrue(result.publicationExportContract.isExportEligible)
        XCTAssertNotNil(result.publicationExportContract.physicalPayload)
        XCTAssertFalse(result.packageContents.geometryData.isEmpty)
        XCTAssertFalse(result.packageContents.previewData.isEmpty)
        XCTAssertFalse(result.packageContents.lineArtData.isEmpty)
        XCTAssertGreaterThan(result.previewImage.width, 0)
        XCTAssertGreaterThan(result.previewImage.height, 0)

        let mapped = try GenerationEngine3ArtworkRuntimeMapper.map(result.packageContents)
        XCTAssertEqual(result.runtimeAssets, mapped)
        XCTAssertFalse(result.packageContents.geometryData.isEmpty)
    }

    func testQualityValidArtworkReachesPublication() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-service-quality",
            artworkTitle: "Quality Valid Fixture"
        )

        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)
        XCTAssertEqual(payload.physicalQuality.outcome, .valid)
        XCTAssertEqual(
            result.publicationExportContract.publication.publicationState,
            .publicationReady
        )
        XCTAssertEqual(
            payload.publicationPassIdentity,
            result.publicationExportContract.publication.context.publicationPassIdentity
        )
        XCTAssertEqual(
            payload.runIdentity,
            result.publicationExportContract.publication.context.runIdentity
        )
        XCTAssertEqual(
            payload.configurationIdentity,
            result.publicationExportContract.publication.context.configurationIdentity
        )
        XCTAssertEqual(
            payload.sourceIdentity,
            result.publicationExportContract.publication.context.sourceIdentity
        )
    }

    func testSettingsAreNotInputsToPhysicalGeneration() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-service-settings",
            artworkTitle: "Settings A"
        )
        let second = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-service-settings",
            artworkTitle: "Settings B"
        )

        XCTAssertEqual(first.physicalColourCount, second.physicalColourCount)
        XCTAssertEqual(first.physicalRegionCount, second.physicalRegionCount)
        XCTAssertEqual(
            first.packageContents.palette.colours.map(\.displayNumber),
            second.packageContents.palette.colours.map(\.displayNumber)
        )
    }

    func testInvalidSourceFailsClosedWithoutLegacyExportResult() {
        let fileURL: URL
        do {
            fileURL = try GenerationEngine3StudioTestFixtures.writeInvalidPNGNamedFile()
        } catch {
            XCTFail("Could not write invalid fixture: \(error)")
            return
        }
        defer { try? FileManager.default.removeItem(at: fileURL) }

        XCTAssertThrowsError(
            try GenerationEngine3StudioService().generate(
                sourceURL: fileURL,
                artworkIdentifier: "studio-service-invalid",
                artworkTitle: "Invalid"
            )
        ) { error in
            XCTAssertNotNil(error as? GenerationEngine3ContractError)
        }
    }

    func testServiceSourceDoesNotUseLegacyEncoderOrTestSequencer() throws {
        let source = try readUTF8(serviceSourceURL())
        XCTAssertFalse(source.contains("ArtworkRuntimeAssetEncoder.encode"))
        XCTAssertFalse(source.contains("ExportEngine()"))
        XCTAssertFalse(source.contains("KMeansColourQuantisationEngine"))
        XCTAssertFalse(source.contains("PlaceholderGenerationV2Pipeline"))
        XCTAssertFalse(source.contains("GenerationEngine3PhysicalEndToEndSupport"))
        XCTAssertTrue(source.contains("GenerationEngine3RuntimeComposer.compose"))
        XCTAssertTrue(source.contains("colourAddressedEvidence: colourAddressedEvidence"))
        XCTAssertTrue(source.contains("GenerationEngine3RasterMeasurementPass.measure"))
        XCTAssertTrue(source.contains("measurements.validate(against: decodedSource)"))
        XCTAssertTrue(source.contains("GenerationEngine3OKLabPerceptualMeasurementPass.measure"))
        XCTAssertFalse(source.contains("writePhysicalColourCitationIndex"))
        XCTAssertTrue(source.contains("GenerationEngine3PhysicalExport.assemble"))
        XCTAssertTrue(source.contains("DEVELOPMENT SAFETY GUARD — NOT A PRODUCTION LIMIT."))
        for stage in [
            "source admission",
            "raster",
            "rasterMeasurement",
            "oklabPerceptualMeasurement",
            "palette",
            "regions",
            "colourCitations",
            "colourAddressedEvidence",
            "geometry",
            "annotations",
            "quality",
            "publication",
            "export"
        ] {
            XCTAssertTrue(
                source.contains("\"\(stage)\""),
                "DEBUG stage logging must wrap \(stage)"
            )
        }
        XCTAssertTrue(source.contains("GenerationEngine3StudioStageLog.start()"))
        XCTAssertTrue(source.contains("publicationSubstage"))
        XCTAssertTrue(source.contains("regionSubstage"))
        XCTAssertTrue(source.contains("geometrySubstage"))
    }

    func testColourCitationAndEvidenceIndexesAreBuiltAfterRegions() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-colour-addressed-evidence",
            artworkTitle: "Colour Addressed Evidence",
            observation: observation
        )

        let order = observation.stageOrder
        let regions = try XCTUnwrap(order.firstIndex(of: "regions"))
        let citations = try XCTUnwrap(order.firstIndex(of: "colourCitations"))
        let evidence = try XCTUnwrap(order.firstIndex(of: "colourAddressedEvidence"))
        let geometry = try XCTUnwrap(order.firstIndex(of: "geometry"))
        XCTAssertLessThan(regions, citations)
        XCTAssertLessThan(citations, evidence)
        XCTAssertLessThan(evidence, geometry)
        XCTAssertNil(observation.record.failureStage)
        XCTAssertNotNil(result.publicationExportContract.physicalPayload)
        XCTAssertEqual(
            result.publicationExportContract.publication.publicationState,
            .publicationReady
        )
    }

    func testPipelineFailureDoesNotRecordColourEvidenceOrGeometry() {
        let fileURL: URL
        do {
            fileURL = try GenerationEngine3StudioTestFixtures.writeInvalidPNGNamedFile()
        } catch {
            XCTFail("Could not write invalid fixture: \(error)")
            return
        }
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        XCTAssertThrowsError(
            try GenerationEngine3StudioService().generate(
                sourceURL: fileURL,
                artworkIdentifier: "studio-service-invalid-stages",
                artworkTitle: "Invalid",
                observation: observation
            )
        ) { error in
            XCTAssertNotNil(error as? GenerationEngine3ContractError)
        }
        XCTAssertFalse(observation.stageOrder.contains("colourCitations"))
        XCTAssertFalse(observation.stageOrder.contains("colourAddressedEvidence"))
        XCTAssertFalse(observation.stageOrder.contains("geometry"))
        XCTAssertFalse(observation.stageOrder.contains("publication"))
    }

    func testCitationBuilderFailurePreservesSceneUnderstandingError() throws {
        let passes = try GenerationEngine3PhysicalEvidenceInputFixtures.passes(
            runIdentity: GenerationEngine3RunIdentity("studio-citation-run"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("studio-citation-config"),
            sourceIdentity: GenerationEngine3SourceIdentity("studio-citation-source")
        )
        let brokenRegions = GenerationEngine3PhysicalRegions(
            policy: passes.regions.policy,
            passIdentity: passes.regions.passIdentity,
            runIdentity: GenerationEngine3RunIdentity("other-run"),
            configurationIdentity: passes.regions.configurationIdentity,
            lineage: passes.regions.lineage,
            regions: passes.regions.regions,
            labelMap: passes.regions.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalColourCitationBuilder.build(
                palette: passes.palette,
                regions: brokenRegions
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
            XCTAssertEqual(
                contract?.detail,
                "Physical region run identity does not match the physical palette."
            )
        }
    }

    func testEvidenceBuilderFailurePreservesVisualAnalysisError() throws {
        let passes = try GenerationEngine3PhysicalEvidenceInputFixtures.passes(
            runIdentity: GenerationEngine3RunIdentity("studio-evidence-run"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("studio-evidence-config"),
            sourceIdentity: GenerationEngine3SourceIdentity("studio-evidence-source")
        )
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: passes.palette,
            regions: passes.regions
        )
        let context = GenerationEngine3ColourAddressedEvidenceContext(
            analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                "studio-v3-colour-addressed:studio-evidence"
            ),
            sourceIdentity: passes.palette.rasterBinding.sourceIdentity,
            runIdentity: GenerationEngine3RunIdentity("other-run"),
            configurationIdentity: passes.palette.configurationIdentity,
            palettePassIdentity: passes.palette.passIdentity,
            regionPassIdentity: passes.regions.passIdentity
        )

        XCTAssertThrowsError(
            try GenerationEngine3ColourAddressedEvidenceBuilder.build(
                records: [],
                context: context,
                raster: passes.raster,
                palette: passes.palette,
                regions: passes.regions,
                citationIndex: citationIndex
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
            XCTAssertEqual(
                contract?.detail,
                "Colour-addressed evidence run identity does not match the physical passes."
            )
        }
    }

    private func serviceSourceURL() throws -> URL {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent(
                "Jeska Studio/Services/GenerationEngine3StudioService.swift"
            )
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path), url.path)
        return url
    }

    /// Uncoordinated read. `String(contentsOf:)` uses file coordination and
    /// deadlocks the sandboxed test host when this source file is presented.
    private func readUTF8(_ url: URL) throws -> String {
        let fd = open(url.path, O_RDONLY)
        guard fd >= 0 else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        defer { close(fd) }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while true {
            let count = read(fd, &buffer, buffer.count)
            if count == 0 { break }
            guard count > 0 else {
                throw CocoaError(.fileReadUnknown)
            }
            data.append(buffer, count: count)
        }
        guard let source = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
        return source
    }
}
