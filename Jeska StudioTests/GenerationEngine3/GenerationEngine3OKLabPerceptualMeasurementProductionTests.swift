//
//  GenerationEngine3OKLabPerceptualMeasurementProductionTests.swift
//  Jeska StudioTests
//
//  E3.74L.13G — Studio production integration of unified OKLab perceptual
//  measurements. The Studio Engine 3 path measures the admitted decoded
//  source after exact raster measurement and before palette materialisation.
//  Palette, regions, evidence, publication and export stay unchanged.
//

import Darwin
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3OKLabPerceptualMeasurementProductionTests: XCTestCase {
    func testProductionPathInvokesPerceptualMeasurementAfterRasterAndBeforePalette() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-order",
            artworkTitle: "OKLab Perceptual Order",
            observation: observation
        )

        let order = observation.stageOrder
        let raster = try XCTUnwrap(order.firstIndex(of: "raster"))
        let rasterMeasurement = try XCTUnwrap(order.firstIndex(of: "rasterMeasurement"))
        let perceptual = try XCTUnwrap(order.firstIndex(of: "oklabPerceptualMeasurement"))
        let palette = try XCTUnwrap(order.firstIndex(of: "palette"))
        let regions = try XCTUnwrap(order.firstIndex(of: "regions"))
        XCTAssertLessThan(raster, rasterMeasurement)
        XCTAssertLessThan(rasterMeasurement, perceptual)
        XCTAssertLessThan(perceptual, palette)
        XCTAssertLessThan(palette, regions)
        XCTAssertNil(observation.record.failureStage)
        XCTAssertEqual(result.perceptualMeasurements.pixelCount, 25)
        XCTAssertEqual(result.perceptualMeasurements.oklabField.samples.count, 25)
        XCTAssertEqual(result.perceptualMeasurements.oklabField.storageByteCount, 25 * 24)
        XCTAssertGreaterThan(result.perceptualMeasurements.deltaEOK.totalPairCount, 0)
        XCTAssertEqual(
            result.perceptualMeasurements.deltaEOK.totalPairCount,
            result.perceptualMeasurements.absoluteDeltaL.totalPairCount
        )

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("GenerationEngine3OKLabPerceptualMeasurementPass.measure"))
        let rasterRange = try XCTUnwrap(source.range(of: "GenerationEngine3RasterMeasurementPass.measure"))
        let perceptualRange = try XCTUnwrap(
            source.range(of: "GenerationEngine3OKLabPerceptualMeasurementPass.measure")
        )
        let paletteRange = try XCTUnwrap(
            source.range(of: "GenerationEngine3PhysicalPaletteMaterializer.materialize")
        )
        XCTAssertLessThan(rasterRange.lowerBound, perceptualRange.lowerBound)
        XCTAssertLessThan(perceptualRange.lowerBound, paletteRange.lowerBound)
    }

    func testProductionResultRetainsValidatedPerceptualAuthority() throws {
        let artworkIdentifier = "studio-oklab-perceptual-lineage"
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: "OKLab Perceptual Lineage"
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)
        let measurements = result.perceptualMeasurements

        try measurements.validate(against: payload.decodedSource)
        try measurements.oklabField.validate(against: payload.decodedSource)
        try measurements.differenceMeasurements.validate(against: measurements.oklabField)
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
        XCTAssertEqual(measurements.lineage.runIdentity, result.rasterMeasurements.lineage.runIdentity)
        XCTAssertEqual(
            measurements.lineage.configurationIdentity,
            result.rasterMeasurements.lineage.configurationIdentity
        )
        XCTAssertEqual(
            measurements.lineage.sourceIdentity,
            result.rasterMeasurements.lineage.sourceIdentity
        )
        XCTAssertEqual(
            measurements.lineage.oklabPassIdentity,
            GenerationEngine3OKLabRasterMeasurementPassIdentity(
                "studio-v3-oklab-raster:\(artworkIdentifier)"
            )
        )
        XCTAssertEqual(
            measurements.lineage.differencePassIdentity,
            GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                "studio-v3-oklab-difference:\(artworkIdentifier)"
            )
        )
        XCTAssertEqual(measurements.lineage.oklabMeasurementPolicy, .oklabRasterMeasurementV1)
        XCTAssertEqual(measurements.lineage.differenceMeasurementPolicy, .oklabDifferenceMeasurementV1)
        XCTAssertEqual(measurements.lineage.measurementPolicy, .oklabPerceptualMeasurementV1)
        XCTAssertEqual(measurements.measurementPolicy, .oklabPerceptualMeasurementV1)
        XCTAssertEqual(measurements.deltaEOK, measurements.differenceMeasurements.deltaEOK)
        XCTAssertEqual(measurements.absoluteDeltaL, measurements.differenceMeasurements.absoluteDeltaL)

        let remeasured = try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
            decodedSource: payload.decodedSource,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            oklabPassIdentity: measurements.lineage.oklabPassIdentity,
            differencePassIdentity: measurements.lineage.differencePassIdentity
        )
        XCTAssertEqual(measurements, remeasured)
        XCTAssertEqual(measurements.oklabField.samples, remeasured.oklabField.samples)
        XCTAssertEqual(
            try measurements.oklabField.sample(x: 0, y: 0),
            try GenerationEngine3OKLabMath.convert(
                canonicalNonlinearSRGB: try payload.decodedSource.raster.pixel(x: 0, y: 0)
            )
        )
    }

    func testLineageMismatchFailsClosed() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-mismatch",
            artworkTitle: "OKLab Perceptual Mismatch"
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)
        try result.perceptualMeasurements.validate(against: payload.decodedSource)

        let otherURL = try writeAlternateFixturePNG()
        defer { try? FileManager.default.removeItem(at: otherURL) }
        let otherSource = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: otherURL,
            sourceIdentityToken: "oklab-perceptual-other-source"
        )

        XCTAssertThrowsError(
            try result.perceptualMeasurements.validate(against: otherSource)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPerceptualMeasurementFailurePreventsPaletteMaterialisation() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-failure",
            artworkTitle: "OKLab Perceptual Failure"
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)

        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: payload.decodedSource,
                runIdentity: payload.runIdentity,
                configurationIdentity: payload.configurationIdentity,
                oklabPassIdentity: result.perceptualMeasurements.lineage.oklabPassIdentity,
                differencePassIdentity: result.perceptualMeasurements.lineage.differencePassIdentity,
                measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy(
                    identifier: "ge3.oklab-perceptual-measurement.unapproved"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }

        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: payload.decodedSource,
                runIdentity: payload.runIdentity,
                configurationIdentity: payload.configurationIdentity,
                oklabPassIdentity: result.perceptualMeasurements.lineage.oklabPassIdentity,
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }

        let invalid = try makeInvalidPixelAuthority()
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: invalid,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual-failure"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity(
                    "config-oklab-perceptual-failure"
                ),
                oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity(
                    "pass-oklab-raster-failure"
                ),
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                    "pass-oklab-difference-failure"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }

        let invalidURL = try GenerationEngine3StudioTestFixtures.writeInvalidPNGNamedFile()
        defer { try? FileManager.default.removeItem(at: invalidURL) }
        let observation = GenerationEngine3StudioPipelineObservation()
        XCTAssertThrowsError(
            try GenerationEngine3StudioService().generate(
                sourceURL: invalidURL,
                artworkIdentifier: "studio-oklab-perceptual-decode-failure",
                artworkTitle: "OKLab Perceptual Decode Failure",
                observation: observation
            )
        ) { error in
            XCTAssertNotNil(error as? GenerationEngine3ContractError)
        }
        XCTAssertNotNil(observation.record.failureStage)
        XCTAssertFalse(observation.stageOrder.contains("oklabPerceptualMeasurement"))
        XCTAssertFalse(observation.stageOrder.contains("palette"))
        XCTAssertFalse(observation.stageOrder.contains("publication"))
        XCTAssertFalse(observation.stageOrder.contains("export"))
        XCTAssertEqual(observation.record.publicationResult, "not reached")
        XCTAssertEqual(observation.record.exportAssemblyResult, "not reached")

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("try runStage(\"oklabPerceptualMeasurement\""))
        XCTAssertTrue(source.contains("try GenerationEngine3OKLabPerceptualMeasurementPass.measure"))
        XCTAssertTrue(source.contains("try measurements.validate(against: decodedSource)"))
        XCTAssertTrue(source.contains("throw error"))
        let perceptualRange = try XCTUnwrap(source.range(of: "\"oklabPerceptualMeasurement\""))
        let paletteRange = try XCTUnwrap(source.range(of: "\"palette\""))
        XCTAssertLessThan(perceptualRange.lowerBound, paletteRange.lowerBound)
    }

    func testRepeatedGenerationProducesDeterministicPerceptualMeasurements() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-determinism",
            artworkTitle: "OKLab Perceptual Determinism"
        )
        let second = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-determinism",
            artworkTitle: "OKLab Perceptual Determinism"
        )

        XCTAssertEqual(first.perceptualMeasurements, second.perceptualMeasurements)
        XCTAssertEqual(first.rasterMeasurements, second.rasterMeasurements)
        XCTAssertEqual(
            first.perceptualMeasurements.oklabField.samples.map(\.L.bitPattern),
            second.perceptualMeasurements.oklabField.samples.map(\.L.bitPattern)
        )
        XCTAssertEqual(
            first.perceptualMeasurements.deltaEOK.mean?.bitPattern,
            second.perceptualMeasurements.deltaEOK.mean?.bitPattern
        )
    }

    func testExactRasterMeasurementsAndPhysicalOutputsRemainUnchanged() throws {
        let artworkIdentifier = "studio-oklab-perceptual-physical"
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let observation = GenerationEngine3StudioPipelineObservation()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: artworkIdentifier,
            artworkTitle: "OKLab Perceptual Physical",
            observation: observation
        )
        let payload = try XCTUnwrap(result.publicationExportContract.physicalPayload)

        try result.rasterMeasurements.validate(against: payload.decodedSource)
        XCTAssertEqual(result.rasterMeasurements.lineage.measurementPolicy, .rasterMeasurementV1)
        XCTAssertEqual(
            result.rasterMeasurements.lineage.passIdentity,
            GenerationEngine3RasterMeasurementPassIdentity(
                "studio-v3-raster-measurement:\(artworkIdentifier)"
            )
        )

        let remasuredRaster = try GenerationEngine3RasterMeasurementPass.measure(
            decodedSource: payload.decodedSource,
            runIdentity: payload.runIdentity,
            configurationIdentity: payload.configurationIdentity,
            passIdentity: result.rasterMeasurements.lineage.passIdentity
        )
        XCTAssertEqual(result.rasterMeasurements, remasuredRaster)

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

    func testPublicationAndExportDoNotConsumePerceptualMeasurements() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let first = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-export",
            artworkTitle: "OKLab Perceptual Export"
        )
        let second = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-oklab-perceptual-export",
            artworkTitle: "OKLab Perceptual Export"
        )

        XCTAssertEqual(first.packageContents.manifest, second.packageContents.manifest)
        XCTAssertEqual(first.packageContents.metadata, second.packageContents.metadata)
        XCTAssertEqual(first.packageContents.palette, second.packageContents.palette)
        XCTAssertEqual(first.packageContents.geometryData, second.packageContents.geometryData)
        XCTAssertEqual(first.packageContents.previewData, second.packageContents.previewData)
        XCTAssertEqual(first.packageContents.lineArtData, second.packageContents.lineArtData)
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
        XCTAssertEqual(first.perceptualMeasurements, second.perceptualMeasurements)

        let source = try readUTF8(serviceSourceURL())
        XCTAssertTrue(source.contains("perceptualMeasurements: perceptualMeasurements"))
        XCTAssertTrue(source.contains("rasterMeasurements: rasterMeasurements"))
        XCTAssertFalse(source.contains("physicalPublication: perceptualMeasurements"))
        XCTAssertFalse(source.contains("colourAddressedEvidence: perceptualMeasurements"))
        XCTAssertFalse(source.contains("physicalPalette: perceptualMeasurements"))
        XCTAssertFalse(source.contains("from: perceptualMeasurements"))
        XCTAssertFalse(source.contains("palette: perceptualMeasurements"))
        XCTAssertFalse(source.contains("decodedSource: perceptualMeasurements"))

        let paletteSource = try readUTF8(
            engineSourceURL("PhysicalPalette/GenerationEngine3PhysicalPaletteMaterializer.swift")
        )
        let regionSource = try readUTF8(
            engineSourceURL("PhysicalRegions/GenerationEngine3PhysicalRegionMaterializer.swift")
        )
        let publicationSource = try readUTF8(
            engineSourceURL("Publication/GenerationEngine3PhysicalPublication.swift")
        )
        let previewSource = try readUTF8(previewSourceURL())
        XCTAssertFalse(paletteSource.contains("GenerationEngine3OKLabPerceptualMeasurements"))
        XCTAssertFalse(regionSource.contains("GenerationEngine3OKLabPerceptualMeasurements"))
        XCTAssertFalse(publicationSource.contains("GenerationEngine3OKLabPerceptualMeasurements"))
        XCTAssertFalse(previewSource.contains("GenerationEngine3OKLabPerceptualMeasurements"))
        XCTAssertFalse(publicationSource.contains("perceptualMeasurements"))
    }

    func testProductionIntegrationDoesNotDuplicateOKLabStorageOrChangeAcceptedContracts() throws {
        let service = try readUTF8(serviceSourceURL())
        XCTAssertTrue(service.contains("GenerationEngine3OKLabPerceptualMeasurementPass.measure"))
        XCTAssertFalse(service.contains("[GenerationEngine3OKLab]("))
        XCTAssertFalse(service.contains("oklabField.samples"))
        XCTAssertFalse(service.contains("4096"))
        XCTAssertFalse(service.contains("maximumOKLab"))

        let kernel = try readUTF8(
            engineSourceURL("Numerics/GenerationEngine3OKLabMath.swift")
        )
        XCTAssertTrue(kernel.contains("0x1.a649c610130b1p-2"))
        let raster = try readUTF8(
            engineSourceURL("VisualAnalysis/GenerationEngine3OKLabRasterMeasurement.swift")
        )
        XCTAssertTrue(raster.contains("ge3.oklab-raster-measurement.v1"))
        XCTAssertFalse(raster.contains("deltaEOK"))
        let difference = try readUTF8(
            engineSourceURL("VisualAnalysis/GenerationEngine3OKLabDifferenceMeasurement.swift")
        )
        XCTAssertTrue(difference.contains("ge3.oklab-difference-measurement.v1"))
        let unified = try readUTF8(
            engineSourceURL("VisualAnalysis/GenerationEngine3OKLabPerceptualMeasurement.swift")
        )
        XCTAssertTrue(unified.contains("ge3.oklab-perceptual-measurement.v1"))
        let exact = try readUTF8(
            engineSourceURL("VisualAnalysis/GenerationEngine3RasterMeasurement.swift")
        )
        XCTAssertTrue(exact.contains("ge3.raster-measurement.v1"))
        XCTAssertTrue(exact.contains("No perceptual"))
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

    private func makeInvalidPixelAuthority() throws -> GenerationEngine3DecodedSourceAuthority {
        let valid = try GenerationEngine3PhysicalRGB(
            red: Float(18) / 255,
            green: Float(52) / 255,
            blue: Float(86) / 255
        )
        let invalid = GenerationEngine3PhysicalRGB(
            observationalRed: .nan,
            green: 0,
            blue: 0
        )
        let raster = try GenerationEngine3PhysicalRaster(
            width: 2,
            height: 1,
            pixels: [valid, invalid]
        )
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let sourceIdentity = GenerationEngine3SourceIdentity("oklab-perceptual-invalid-pixel")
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
            decoderImplementationIdentity: "test-oklab-perceptual-production-fixture",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: 2,
                decodedHeight: 1,
                decodedPixelCount: 2,
                canonicalRasterBytes: 24,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
    }

    private func serviceSourceURL() throws -> URL {
        try existingSourceURL("Jeska Studio/Services/GenerationEngine3StudioService.swift")
    }

    private func previewSourceURL() throws -> URL {
        try existingSourceURL("Jeska Studio/Services/GenerationEngine3StudioPreviewRenderer.swift")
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
