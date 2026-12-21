//
//  GenerationEngine3OKLabPerceptualMeasurementTests.swift
//  Jeska StudioTests
//
//  E3.74L.13E — unified perceptual measurement authority.
//  These tests compose the accepted OKLab field and difference summaries.
//  They do not integrate with Studio production generation.
//

import Darwin
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3OKLabPerceptualMeasurementTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testOnePixelRasterPublishesEmptyDifferenceSummaries() throws {
        let source = try makeAuthority(pixels: [rgba(255, 0, 0)], width: 1, height: 1)
        let result = try measure(source)
        XCTAssertEqual(result.width, 1)
        XCTAssertEqual(result.height, 1)
        XCTAssertEqual(result.pixelCount, 1)
        XCTAssertEqual(result.oklabField.pixelCount, 1)
        XCTAssertEqual(result.oklabField.samples.count, 1)
        XCTAssertNil(result.deltaEOK.minimum)
        XCTAssertNil(result.absoluteDeltaL.mean)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 0)
        try result.validate(against: source)
        try assertMatchesIndependentComponents(result, source: source)
    }

    func testOneByNRasterPreservesHorizontalSummariesAndField() throws {
        let pixels = [rgba(0, 0, 0), rgba(80, 0, 0), rgba(160, 0, 0), rgba(255, 0, 0)]
        let source = try makeAuthority(pixels: pixels, width: 4, height: 1)
        let result = try measure(source)
        XCTAssertEqual(result.width, 4)
        XCTAssertEqual(result.height, 1)
        XCTAssertEqual(result.pixelCount, 4)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 3)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 0)
        try assertMatchesIndependentComponents(result, source: source)
    }

    func testNByOneRasterPreservesVerticalSummariesAndField() throws {
        let pixels = [rgba(0, 0, 0), rgba(0, 80, 0), rgba(0, 160, 0), rgba(0, 255, 0)]
        let source = try makeAuthority(pixels: pixels, width: 1, height: 4)
        let result = try measure(source)
        XCTAssertEqual(result.width, 1)
        XCTAssertEqual(result.height, 4)
        XCTAssertEqual(result.pixelCount, 4)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 0)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 3)
        try assertMatchesIndependentComponents(result, source: source)
    }

    func testRectangularRasterPreservesDimensionsPixelCountAndComponents() throws {
        let pixels = [
            rgba(255, 0, 0), rgba(0, 255, 0), rgba(0, 0, 255),
            rgba(255, 255, 0), rgba(0, 255, 255), rgba(255, 0, 255)
        ]
        let source = try makeAuthority(pixels: pixels, width: 3, height: 2)
        let result = try measure(source)
        XCTAssertEqual(result.lineage.width, source.raster.width)
        XCTAssertEqual(result.lineage.height, source.raster.height)
        XCTAssertEqual(result.pixelCount, 6)
        XCTAssertEqual(result.oklabField.storageByteCount, 6 * 24)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 4)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 3)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 7)
        try assertMatchesIndependentComponents(result, source: source)
        XCTAssertEqual(
            try result.oklabField.sample(x: 2, y: 1),
            try GenerationEngine3OKLabMath.convert(
                canonicalNonlinearSRGB: try source.raster.pixel(x: 2, y: 1)
            )
        )
    }

    func testRepeatedConstructionIsDeterministic() throws {
        let source = try makeAuthority(
            pixels: [rgba(1, 2, 3), rgba(4, 5, 6), rgba(1, 2, 3), rgba(7, 8, 9)],
            width: 2,
            height: 2
        )
        let first = try measure(source)
        let second = try measure(source)
        XCTAssertEqual(first, second)
        XCTAssertEqual(
            first.oklabField.samples.map(\.L.bitPattern),
            second.oklabField.samples.map(\.L.bitPattern)
        )
        XCTAssertEqual(first.deltaEOK.mean?.bitPattern, second.deltaEOK.mean?.bitPattern)
        try first.validate(against: source)
    }

    func testMeasurementLeavesSourceRasterUnchanged() throws {
        let source = try makeAuthority(
            pixels: [rgba(255, 0, 0), rgba(0, 0, 255), rgba(255, 0, 0), rgba(0, 255, 0)],
            width: 2,
            height: 2
        )
        let beforePixels = source.raster.pixels
        _ = try measure(source)
        XCTAssertEqual(source.raster.pixels, beforePixels)
        XCTAssertEqual(source.raster.width, 2)
        XCTAssertEqual(source.raster.height, 2)
    }

    func testLineageValidationAcceptsMatchingSourceAndRejectsMismatch() throws {
        let source = try makeAuthority(
            pixels: [rgba(0, 0, 0), rgba(255, 255, 255)],
            width: 2,
            height: 1,
            sourceIdentityToken: "oklab-perceptual-a"
        )
        let result = try measure(source)
        try result.validate(against: source)
        XCTAssertEqual(result.lineage.sourceIdentity, source.sourceIdentity)
        XCTAssertEqual(result.lineage.rasterPolicy, source.interpretationPolicy)
        XCTAssertEqual(
            result.lineage.decoderImplementationIdentity,
            source.decoderImplementationIdentity
        )
        XCTAssertEqual(
            result.lineage.sourceColourInterpretation,
            source.sourceColourInterpretation
        )
        XCTAssertEqual(result.lineage.runIdentity, GenerationEngine3RunIdentity("run-oklab-perceptual"))
        XCTAssertEqual(
            result.lineage.configurationIdentity,
            GenerationEngine3ConfigurationIdentity("config-oklab-perceptual")
        )
        XCTAssertEqual(
            result.lineage.oklabPassIdentity,
            GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster")
        )
        XCTAssertEqual(
            result.lineage.differencePassIdentity,
            GenerationEngine3OKLabDifferenceMeasurementPassIdentity("pass-oklab-difference")
        )
        XCTAssertEqual(result.lineage.oklabMeasurementPolicy.identifier, "ge3.oklab-raster-measurement.v1")
        XCTAssertEqual(
            result.lineage.differenceMeasurementPolicy.identifier,
            "ge3.oklab-difference-measurement.v1"
        )
        XCTAssertEqual(result.lineage.measurementPolicy.identifier, "ge3.oklab-perceptual-measurement.v1")
        XCTAssertEqual(result.lineage.encodedByteCount, source.encodedSourceSnapshot.encodedByteCount)
        XCTAssertEqual(result.lineage.pixelCount, 2)

        let other = try makeAuthority(
            pixels: [rgba(0, 0, 0), rgba(255, 255, 255)],
            width: 2,
            height: 1,
            sourceIdentityToken: "oklab-perceptual-b"
        )
        XCTAssertEqual(other.raster.width, source.raster.width)
        XCTAssertEqual(other.raster.height, source.raster.height)
        XCTAssertNotEqual(other.sourceIdentity, source.sourceIdentity)
        XCTAssertThrowsError(try result.validate(against: other)) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.domain, .visualAnalysis)
        }
    }

    func testSharedIdentityMismatchesAreRejectedEvenWhenDimensionsMatch() throws {
        let source = try makeAuthority(
            pixels: [rgba(12, 34, 56), rgba(78, 90, 12)],
            width: 2,
            height: 1
        )
        let result = try measure(source)
        let field = result.oklabField

        let otherRunField = try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual-other"),
            configurationIdentity: field.lineage.configurationIdentity,
            passIdentity: field.lineage.passIdentity
        )
        let otherRunDifferences = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: otherRunField,
            runIdentity: otherRunField.lineage.runIdentity,
            configurationIdentity: otherRunField.lineage.configurationIdentity,
            passIdentity: result.differenceMeasurements.lineage.passIdentity
        )
        XCTAssertEqual(otherRunField.width, field.width)
        XCTAssertEqual(otherRunField.height, field.height)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurements(
                measurementPolicy: .oklabPerceptualMeasurementV1,
                oklabField: field,
                differenceMeasurements: otherRunDifferences
            )
        )

        let otherConfigurationField = try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: field.lineage.runIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual-other"),
            passIdentity: field.lineage.passIdentity
        )
        let otherConfigurationDifferences = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: otherConfigurationField,
            runIdentity: otherConfigurationField.lineage.runIdentity,
            configurationIdentity: otherConfigurationField.lineage.configurationIdentity,
            passIdentity: result.differenceMeasurements.lineage.passIdentity
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurements(
                measurementPolicy: .oklabPerceptualMeasurementV1,
                oklabField: field,
                differenceMeasurements: otherConfigurationDifferences
            )
        )

        let otherPassField = try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: field.lineage.runIdentity,
            configurationIdentity: field.lineage.configurationIdentity,
            passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster-other")
        )
        let otherPassDifferences = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: otherPassField,
            runIdentity: otherPassField.lineage.runIdentity,
            configurationIdentity: otherPassField.lineage.configurationIdentity,
            passIdentity: result.differenceMeasurements.lineage.passIdentity
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurements(
                measurementPolicy: .oklabPerceptualMeasurementV1,
                oklabField: field,
                differenceMeasurements: otherPassDifferences
            )
        )
    }

    func testDifferentSamplesWithCopiedLineageFailUnifiedConstruction() throws {
        let source = try makeAuthority(
            pixels: [rgba(10, 20, 30), rgba(40, 50, 60)],
            width: 2,
            height: 1
        )
        let result = try measure(source)
        let altered = try GenerationEngine3OKLabRasterMeasurements(
            lineage: result.oklabField.lineage,
            samples: [
                result.oklabField.samples[0],
                try GenerationEngine3OKLab(L: 0.9, a: 0, b: 0)
            ]
        )
        XCTAssertEqual(altered.lineage, result.oklabField.lineage)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurements(
                measurementPolicy: .oklabPerceptualMeasurementV1,
                oklabField: altered,
                differenceMeasurements: result.differenceMeasurements
            )
        )
    }

    func testUnapprovedPoliciesAndEmptyDifferencePassIdentityAreRejected() throws {
        let source = try makeAuthority(pixels: [rgba(1, 2, 3)], width: 1, height: 1)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
                oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                    "pass-oklab-difference"
                ),
                measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy(
                    identifier: "ge3.oklab-perceptual-measurement.invalid"
                )
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
                oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                    "pass-oklab-difference"
                ),
                oklabMeasurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy(
                    identifier: "ge3.oklab-raster-measurement.invalid"
                )
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
                oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                    "pass-oklab-difference"
                ),
                differenceMeasurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy(
                    identifier: "ge3.oklab-difference-measurement.invalid"
                )
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
                oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
                differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("")
            )
        )

        let result = try measure(source)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabPerceptualMeasurements(
                measurementPolicy: GenerationEngine3OKLabPerceptualMeasurementPolicy(
                    identifier: "ge3.oklab-perceptual-measurement.invalid"
                ),
                oklabField: result.oklabField,
                differenceMeasurements: result.differenceMeasurements
            )
        )
    }

    func testConversionFailureFailsClosedWithoutPublishingAResult() throws {
        let valid = try rgb(18, 52, 86)
        let invalid = GenerationEngine3PhysicalRGB(
            observationalRed: .nan,
            green: 0,
            blue: 0
        )
        let source = try makeAuthority(
            physicalPixels: [valid, invalid],
            width: 2,
            height: 1
        )
        XCTAssertThrowsError(try measure(source)) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.domain, .visualAnalysis)
        }
    }

    func testUnifiedResultOwnsTheSoleOKLabFieldWithoutDuplicateBuffers() throws {
        let source = try readUTF8(measurementSourceURL())
        XCTAssertTrue(source.contains("let oklabField: GenerationEngine3OKLabRasterMeasurements"))
        XCTAssertTrue(
            source.contains("let differenceMeasurements: GenerationEngine3OKLabDifferenceMeasurements")
        )
        XCTAssertTrue(source.contains("GenerationEngine3OKLabRasterMeasurementPass.measure"))
        XCTAssertTrue(source.contains("oklabField.validate(against: decodedSource)"))
        XCTAssertTrue(source.contains("GenerationEngine3OKLabDifferenceMeasurementPass.measure"))
        XCTAssertTrue(source.contains("differenceMeasurements.validate(against: oklabField)"))
        XCTAssertTrue(source.contains("measurements.validate(against: decodedSource)"))
        XCTAssertFalse(source.contains("[GenerationEngine3OKLab]("))
        XCTAssertFalse(source.contains("[GenerationEngine3OKLab](repeating:"))
        XCTAssertFalse(source.contains("samples.map"))
        XCTAssertFalse(source.contains("[Double](repeating:"))
        XCTAssertFalse(source.contains("deltaEOKValues"))
        XCTAssertFalse(source.contains("absoluteDeltaLValues"))
        XCTAssertFalse(source.contains("SHA256"))
        XCTAssertFalse(source.contains("CryptoKit"))
        XCTAssertFalse(source.contains("fingerprint"))

        let studio = try readUTF8(studioServiceURL())
        XCTAssertTrue(studio.contains("GenerationEngine3OKLabPerceptualMeasurementPass.measure"))
        XCTAssertFalse(studio.contains("oklabField.samples"))
        XCTAssertFalse(studio.contains("[GenerationEngine3OKLab]("))
        XCTAssertFalse(studio.contains("ge3.oklab-perceptual-measurement.v1"))

        let kernel = try readUTF8(kernelSourceURL())
        XCTAssertTrue(kernel.contains("0x1.a649c610130b1p-2"))
        let raster = try readUTF8(rasterSourceURL())
        XCTAssertTrue(raster.contains("ge3.oklab-raster-measurement.v1"))
        XCTAssertFalse(raster.contains("deltaEOK"))
        let difference = try readUTF8(differenceSourceURL())
        XCTAssertTrue(difference.contains("ge3.oklab-difference-measurement.v1"))
        XCTAssertTrue(difference.contains("complete upstream lineage"))
    }

    func testOwnedFieldSharesAcceptedComponentContracts() throws {
        let source = try makeAuthority(
            pixels: [rgba(9, 8, 7), rgba(6, 5, 4), rgba(3, 2, 1), rgba(0, 1, 2)],
            width: 2,
            height: 2
        )
        let result = try measure(source)
        try result.oklabField.validate(against: source)
        try result.differenceMeasurements.validate(against: result.oklabField)
        XCTAssertEqual(result.deltaEOK, result.differenceMeasurements.deltaEOK)
        XCTAssertEqual(result.absoluteDeltaL, result.differenceMeasurements.absoluteDeltaL)
        XCTAssertEqual(result.oklabField.lineage.sourceIdentity, result.differenceMeasurements.lineage.sourceIdentity)
        XCTAssertEqual(result.lineage.sourceIdentity, result.oklabField.lineage.sourceIdentity)
        XCTAssertEqual(result.measurementPolicy, result.lineage.measurementPolicy)
    }

    // MARK: - Helpers

    private func measure(
        _ source: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3OKLabPerceptualMeasurements {
        try GenerationEngine3OKLabPerceptualMeasurementPass.measure(
            decodedSource: source,
            runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
            oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
            differencePassIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity(
                "pass-oklab-difference"
            )
        )
    }

    private func assertMatchesIndependentComponents(
        _ result: GenerationEngine3OKLabPerceptualMeasurements,
        source: GenerationEngine3DecodedSourceAuthority,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let field = try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: GenerationEngine3RunIdentity("run-oklab-perceptual"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-perceptual"),
            passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster")
        )
        let differences = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: field,
            runIdentity: field.lineage.runIdentity,
            configurationIdentity: field.lineage.configurationIdentity,
            passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("pass-oklab-difference")
        )
        XCTAssertEqual(result.oklabField, field, file: file, line: line)
        XCTAssertEqual(result.differenceMeasurements, differences, file: file, line: line)
        XCTAssertEqual(result.oklabField.samples, field.samples, file: file, line: line)
        try field.validate(against: source)
        try differences.validate(against: field)
        try result.validate(against: source)
    }

    private func makeAuthority(
        pixels: [(UInt8, UInt8, UInt8, UInt8)],
        width: Int,
        height: Int,
        sourceIdentityToken: String = "oklab-perceptual-measurement"
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let bytes = pixels.flatMap { [$0.0, $0.1, $0.2, $0.3] }
        let url = try Support.writeUntaggedPNG(
            width: width,
            height: height,
            pixelsRGBA: bytes,
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        return try Support.makeAuthority(fileURL: url, sourceIdentityToken: sourceIdentityToken)
    }

    private func makeAuthority(
        physicalPixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let raster = try GenerationEngine3PhysicalRaster(
            width: width,
            height: height,
            pixels: physicalPixels
        )
        let url = try Support.writeUntaggedPNG(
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
            decoderImplementationIdentity: "test-oklab-perceptual-fixture",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: width,
                decodedHeight: height,
                decodedPixelCount: physicalPixels.count,
                canonicalRasterBytes: physicalPixels.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
    }

    private func rgb(_ red: UInt8, _ green: UInt8, _ blue: UInt8) throws -> GenerationEngine3PhysicalRGB {
        try GenerationEngine3PhysicalRGB(
            red: Float(red) / 255,
            green: Float(green) / 255,
            blue: Float(blue) / 255
        )
    }

    private func rgba(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> (UInt8, UInt8, UInt8, UInt8) {
        (red, green, blue, 255)
    }

    private func measurementSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabPerceptualMeasurement.swift"
        )
    }

    private func rasterSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabRasterMeasurement.swift"
        )
    }

    private func differenceSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabDifferenceMeasurement.swift"
        )
    }

    private func kernelSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/Numerics/GenerationEngine3OKLabMath.swift"
        )
    }

    private func studioServiceURL() -> URL {
        workspaceRoot().appendingPathComponent("Jeska Studio/Services/GenerationEngine3StudioService.swift")
    }

    private func workspaceRoot() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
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
