//
//  GenerationEngine3RasterMeasurementProductionTests.swift
//  Jeska StudioTests
//
//  E3.74L.10B — production integration of canonical raster measurements.
//  The Studio Engine 3 path measures the admitted decoded source before
//  physical palette and region materialisation. Palette, regions, evidence,
//  and export contracts stay unchanged.
//

import Darwin
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RasterMeasurementProductionTests: XCTestCase {
    func testProductionPathInvokesRasterMeasurementBeforePalette() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-order",
            artworkTitle: "Raster Measurement Order",
            observation: observation
        )

        let order = observation.stageOrder
        let raster = try XCTUnwrap(order.firstIndex(of: "raster"))
        let measurement = try XCTUnwrap(order.firstIndex(of: "rasterMeasurement"))
        let palette = try XCTUnwrap(order.firstIndex(of: "palette"))
        let regions = try XCTUnwrap(order.firstIndex(of: "regions"))
        XCTAssertLessThan(raster, measurement)
        XCTAssertLessThan(measurement, palette)
        XCTAssertLessThan(palette, regions)
        XCTAssertNil(observation.record.failureStage)
        XCTAssertGreaterThan(result.rasterMeasurements.uniqueColourCount, 0)

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("GenerationEngine3RasterMeasurementPass.measure"))
        XCTAssertTrue(source.contains("try measurements.validate(against: decodedSource)"))
        let measureRange = try XCTUnwrap(source.range(of: "GenerationEngine3RasterMeasurementPass.measure"))
        let paletteRange = try XCTUnwrap(
            source.range(of: "GenerationEngine3PhysicalPaletteMaterializer.materialize")
        )
        XCTAssertLessThan(measureRange.lowerBound, paletteRange.lowerBound)
    }

    func testProductionMeasurementsCorrespondToTheAdmittedSource() throws {
        let artworkIdentifier = "studio-raster-measurement-lineage"
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: "Raster Measurement Lineage"
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)
        let measurements = result.rasterMeasurements

        try measurements.validate(against: payload.decodedSource)
        XCTAssertEqual(measurements.lineage.sourceIdentity, payload.decodedSource.sourceIdentity)
        XCTAssertEqual(measurements.lineage.rasterPolicy, payload.decodedSource.interpretationPolicy)
        XCTAssertEqual(
            measurements.lineage.decoderImplementationIdentity,
            payload.decodedSource.decoderImplementationIdentity
        )
        XCTAssertEqual(
            measurements.lineage.sourceColourInterpretation,
            payload.decodedSource.sourceColourInterpretation
        )
        XCTAssertEqual(measurements.lineage.width, payload.decodedSource.raster.width)
        XCTAssertEqual(measurements.lineage.height, payload.decodedSource.raster.height)
        XCTAssertEqual(measurements.lineage.pixelCount, payload.decodedSource.raster.pixelCount)
        XCTAssertEqual(
            measurements.lineage.encodedByteCount,
            payload.decodedSource.encodedSourceSnapshot.encodedByteCount
        )
        XCTAssertEqual(measurements.lineage.runIdentity, payload.runIdentity)
        XCTAssertEqual(measurements.lineage.configurationIdentity, payload.configurationIdentity)
        XCTAssertEqual(
            measurements.lineage.passIdentity,
            GenerationEngine3RasterMeasurementPassIdentity(
                "studio-v3-raster-measurement:\(artworkIdentifier)"
            )
        )
        XCTAssertEqual(measurements.lineage.measurementPolicy, .rasterMeasurementV1)

        let remasured = try GenerationEngine3RasterMeasurementPass.measure(
            decodedSource: payload.decodedSource,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            passIdentity: measurements.lineage.passIdentity
        )
        XCTAssertEqual(measurements, remasured)
        XCTAssertEqual(
            measurements.colourFrequencies.reduce(UInt64(0)) { $0 + $1.sampleCount },
            UInt64(payload.decodedSource.raster.pixelCount)
        )
    }

    func testLineageMismatchFailsClosed() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-mismatch",
            artworkTitle: "Raster Measurement Mismatch"
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)
        try result.rasterMeasurements.validate(against: payload.decodedSource)

        let otherURL = try writeAlternateFixturePNG()
        defer { try? FileManager.default.removeItem(at: otherURL) }
        let otherSource = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: otherURL,
            sourceIdentityToken: "raster-measurement-other-source"
        )

        XCTAssertThrowsError(
            try result.rasterMeasurements.validate(against: otherSource)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertEqual(
                contract?.detail,
                "Raster measurement lineage does not match the decoded source."
            )
        }

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("try measurements.validate(against: decodedSource)"))
    }

    func testMeasurementFailurePreventsSuccessfulPublication() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeInvalidPNGNamedFile()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        XCTAssertThrowsError(
            try GenerationEngine3StudioService().generate(
                sourceURL: fileURL,
                artworkIdentifier: "studio-raster-measurement-failure",
                artworkTitle: "Raster Measurement Failure",
                observation: observation
            )
        ) { error in
            XCTAssertNotNil(error as? GenerationEngine3ContractError)
        }

        XCTAssertNotNil(observation.record.failureStage)
        XCTAssertFalse(observation.stageOrder.contains("rasterMeasurement"))
        XCTAssertFalse(observation.stageOrder.contains("palette"))
        XCTAssertFalse(observation.stageOrder.contains("publication"))
        XCTAssertFalse(observation.stageOrder.contains("export"))
        XCTAssertEqual(observation.record.publicationResult, "not reached")
        XCTAssertEqual(observation.record.exportAssemblyResult, "not reached")

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("try runStage(\"rasterMeasurement\""))
        XCTAssertTrue(source.contains("try GenerationEngine3RasterMeasurementPass.measure"))
        XCTAssertTrue(source.contains("throw error"))
        let measurementRange = try XCTUnwrap(source.range(of: "\"rasterMeasurement\""))
        let publicationRange = try XCTUnwrap(source.range(of: "\"publication\""))
        XCTAssertLessThan(measurementRange.lowerBound, publicationRange.lowerBound)

        let validURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: validURL) }
        let decodedSource = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: validURL,
            sourceIdentityToken: "raster-measurement-policy-failure"
        )
        XCTAssertThrowsError(
            try GenerationEngine3RasterMeasurementPass.measure(
                decodedSource: decodedSource,
                runIdentity: GenerationEngine3RunIdentity("run-raster-measurement-failure"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity(
                    "config-raster-measurement-failure"
                ),
                passIdentity: GenerationEngine3RasterMeasurementPassIdentity(
                    "pass-raster-measurement-failure"
                ),
                measurementPolicy: GenerationEngine3RasterMeasurementPolicy(
                    identifier: "ge3.raster-measurement.unapproved"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testRepeatedGenerationProducesDeterministicMeasurements() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-determinism",
            artworkTitle: "Raster Measurement Determinism"
        )
        let second = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-determinism",
            artworkTitle: "Raster Measurement Determinism"
        )

        XCTAssertEqual(first.rasterMeasurements, second.rasterMeasurements)
        XCTAssertEqual(
            first.rasterMeasurements.colourFrequencies,
            second.rasterMeasurements.colourFrequencies
        )
        XCTAssertEqual(
            first.rasterMeasurements.neighbourVariation,
            second.rasterMeasurements.neighbourVariation
        )
        XCTAssertEqual(
            first.rasterMeasurements.observationalAreas,
            second.rasterMeasurements.observationalAreas
        )
    }

    func testPhysicalPaletteAndRegionOutputsRemainUnchanged() throws {
        let artworkIdentifier = "studio-raster-measurement-physical"
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: "Raster Measurement Physical",
            observation: observation
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)

        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: payload.decodedSource,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity(
                "studio-v3-physical-palette:\(artworkIdentifier)"
            )
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: payload.decodedSource,
            physicalPalette: palette,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity(
                "studio-v3-physical-region:\(artworkIdentifier)"
            )
        ).regions

        XCTAssertEqual(palette, payload.physicalPalette)
        XCTAssertEqual(regions, payload.physicalRegions)
        XCTAssertEqual(result.physicalColourCount, palette.colourCount)
        XCTAssertEqual(result.physicalRegionCount, regions.regionCount)
        XCTAssertEqual(observation.record.paletteCount, palette.colourCount)
        XCTAssertEqual(observation.record.regionCount, regions.regionCount)
        XCTAssertEqual(
            result.packageContents.palette.colours.map(\.displayNumber),
            palette.colours.map(\.paintNumber)
        )
        XCTAssertEqual(result.packageContents.metadata.regionCount, regions.regionCount)
        XCTAssertEqual(result.packageContents.metadata.colourCount, palette.colourCount)
    }

    func testExportOutputRemainsUnchangedAcrossRepeatedGeneration() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-export",
            artworkTitle: "Raster Measurement Export"
        )
        let second = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-raster-measurement-export",
            artworkTitle: "Raster Measurement Export"
        )

        XCTAssertEqual(first.packageContents.manifest, second.packageContents.manifest)
        XCTAssertEqual(first.packageContents.metadata, second.packageContents.metadata)
        XCTAssertEqual(first.packageContents.palette, second.packageContents.palette)
        XCTAssertEqual(first.packageContents.geometryData, second.packageContents.geometryData)
        XCTAssertEqual(first.packageContents.previewData, second.packageContents.previewData)
        XCTAssertEqual(first.packageContents.lineArtData, second.packageContents.lineArtData)
        XCTAssertEqual(first.physicalColourCount, second.physicalColourCount)
        XCTAssertEqual(first.physicalRegionCount, second.physicalRegionCount)
        XCTAssertEqual(
            first.publicationExportContract.publication.publicationState,
            .publicationReady
        )
        XCTAssertTrue(first.publicationExportContract.isExportEligible)
        XCTAssertEqual(
            first.publicationExportContract.physicalPayload?.physicalPalette,
            second.publicationExportContract.physicalPayload?.physicalPalette
        )
        XCTAssertEqual(
            first.publicationExportContract.physicalPayload?.physicalRegions,
            second.publicationExportContract.physicalPayload?.physicalRegions
        )
    }

    func testDownstreamPhysicalStagesDoNotReceiveRasterMeasurements() throws {
        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("rasterMeasurements: rasterMeasurements"))
        XCTAssertTrue(source.contains("colourAddressedEvidence: colourAddressedEvidence"))
        XCTAssertFalse(source.contains("rasterMeasurements: rasterMeasurements,"))
        XCTAssertFalse(source.contains("colourAddressedEvidence: rasterMeasurements"))
        XCTAssertFalse(source.contains("physicalPalette: rasterMeasurements"))
        XCTAssertFalse(source.contains("from: rasterMeasurements"))

        let paletteSource = try readUTF8(
            engineSourceURL("PhysicalPalette/GenerationEngine3PhysicalPaletteMaterializer.swift")
        )
        let regionSource = try readUTF8(
            engineSourceURL("PhysicalRegions/GenerationEngine3PhysicalRegionMaterializer.swift")
        )
        let evidenceSource = try readUTF8(
            engineSourceURL("VisualAnalysis/GenerationEngine3ColourAddressedEvidence.swift")
        )
        XCTAssertFalse(paletteSource.contains("GenerationEngine3RasterMeasurements"))
        XCTAssertFalse(regionSource.contains("GenerationEngine3RasterMeasurements"))
        XCTAssertFalse(evidenceSource.contains("GenerationEngine3RasterMeasurements"))
        XCTAssertEqual(
            GenerationEngine3ColourAddressedFeatureRegistry.entries.map(\.feature.featureIdentifier),
            ["regionPixelCount", "regionBoundingBoxWidth", "regionBoundingBoxHeight"]
        )
    }

    // MARK: - Fixtures

    private func writeAlternateFixturePNG() throws -> URL {
        try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
    }

    private func serviceSourceURL() throws -> URL {
        try existingSourceURL(
            "Jeska Studio/Services/GenerationEngine3StudioService.swift"
        )
    }

    private func engineSourceURL(_ relativePath: String) throws -> URL {
        try existingSourceURL("Jeska Studio/Engines/GenerationEngine3/\(relativePath)")
    }

    private func existingSourceURL(_ relativePath: String) throws -> URL {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent(relativePath)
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
