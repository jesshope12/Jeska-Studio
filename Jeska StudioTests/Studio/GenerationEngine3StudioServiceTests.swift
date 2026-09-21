//
//  GenerationEngine3StudioServiceTests.swift
//  Jeska StudioTests
//
//  S1.0 — Studio Engine 3 service uses E3.64–E3.71 production APIs.
//  Does not import the E3.72 test-only sequencer.
//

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
        let source = try String(contentsOf: serviceSourceURL(), encoding: .utf8)
        XCTAssertFalse(source.contains("ArtworkRuntimeAssetEncoder.encode"))
        XCTAssertFalse(source.contains("ExportEngine()"))
        XCTAssertFalse(source.contains("KMeansColourQuantisationEngine"))
        XCTAssertFalse(source.contains("PlaceholderGenerationV2Pipeline"))
        XCTAssertFalse(source.contains("GenerationEngine3PhysicalEndToEndSupport"))
        XCTAssertTrue(source.contains("GenerationEngine3RuntimeComposer.compose"))
        XCTAssertTrue(source.contains("GenerationEngine3PhysicalExport.assemble"))
        XCTAssertTrue(source.contains("DEVELOPMENT SAFETY GUARD — NOT A PRODUCTION LIMIT."))
        for stage in [
            "source admission",
            "raster",
            "palette",
            "regions",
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
}
