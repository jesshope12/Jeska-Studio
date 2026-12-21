//
//  GenerationEngine3OKLabRasterMeasurementTests.swift
//  Jeska StudioTests
//
//  E3.74L.13C — immutable full-raster OKLab measurement field.
//  These tests convert decoded rasters. They do not compute ΔE_OK or
//  integrate the field into Studio production.
//

import Darwin
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3OKLabRasterMeasurementTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testOnePixelRasterStoresOneSample() throws {
        let source = try makeAuthority(pixels: [rgba(255, 0, 0)], width: 1, height: 1)
        let measurements = try measure(source)
        XCTAssertEqual(measurements.width, 1)
        XCTAssertEqual(measurements.height, 1)
        XCTAssertEqual(measurements.pixelCount, 1)
        XCTAssertEqual(measurements.samples.count, 1)
        XCTAssertEqual(measurements.storageByteCount, 24)
        XCTAssertEqual(
            try measurements.sample(x: 0, y: 0),
            try GenerationEngine3OKLabMath.convert(canonicalNonlinearSRGB: source.raster.pixels[0])
        )
    }

    func testOneByNRasterPreservesRowMajorOrder() throws {
        let pixels = [rgba(0, 0, 0), rgba(80, 0, 0), rgba(160, 0, 0), rgba(255, 0, 0)]
        let source = try makeAuthority(pixels: pixels, width: 4, height: 1)
        let measurements = try measure(source)
        XCTAssertEqual(measurements.width, 4)
        XCTAssertEqual(measurements.height, 1)
        XCTAssertEqual(measurements.pixelCount, 4)
        try assertMatchesIndividualConversions(measurements, source: source)
        XCTAssertNotEqual(measurements.samples[0], measurements.samples[3])
    }

    func testNByOneRasterPreservesRowMajorOrder() throws {
        let pixels = [rgba(0, 0, 0), rgba(0, 80, 0), rgba(0, 160, 0), rgba(0, 255, 0)]
        let source = try makeAuthority(pixels: pixels, width: 1, height: 4)
        let measurements = try measure(source)
        XCTAssertEqual(measurements.width, 1)
        XCTAssertEqual(measurements.height, 4)
        XCTAssertEqual(measurements.pixelCount, 4)
        try assertMatchesIndividualConversions(measurements, source: source)
        XCTAssertEqual(try measurements.sample(x: 0, y: 2), measurements.samples[2])
    }

    func testMultipleRowAndColumnRasterPreservesDimensionsAndOrder() throws {
        let pixels = [
            rgba(255, 0, 0), rgba(0, 255, 0), rgba(0, 0, 255),
            rgba(255, 255, 0), rgba(0, 255, 255), rgba(255, 0, 255)
        ]
        let source = try makeAuthority(pixels: pixels, width: 3, height: 2)
        let measurements = try measure(source)
        XCTAssertEqual(measurements.lineage.width, source.raster.width)
        XCTAssertEqual(measurements.lineage.height, source.raster.height)
        XCTAssertEqual(measurements.pixelCount, 6)
        XCTAssertEqual(measurements.samples.count, source.raster.pixelCount)
        XCTAssertEqual(measurements.storageByteCount, 6 * 24)
        try assertMatchesIndividualConversions(measurements, source: source)
        XCTAssertEqual(
            try measurements.sample(x: 2, y: 1),
            try GenerationEngine3OKLabMath.convert(canonicalNonlinearSRGB: try source.raster.pixel(x: 2, y: 1))
        )
        XCTAssertEqual(try measurements.sample(at: 5), measurements.samples[5])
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
        XCTAssertEqual(first.samples.map(\.L.bitPattern), second.samples.map(\.L.bitPattern))
        XCTAssertEqual(first.samples.map(\.a.bitPattern), second.samples.map(\.a.bitPattern))
        XCTAssertEqual(first.samples.map(\.b.bitPattern), second.samples.map(\.b.bitPattern))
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
        let source = try makeAuthority(pixels: [rgba(0, 0, 0), rgba(255, 255, 255)], width: 2, height: 1)
        let measurements = try measure(source)
        try measurements.validate(against: source)
        XCTAssertEqual(measurements.lineage.sourceIdentity, source.sourceIdentity)
        XCTAssertEqual(measurements.lineage.rasterPolicy, source.interpretationPolicy)
        XCTAssertEqual(
            measurements.lineage.decoderImplementationIdentity,
            source.decoderImplementationIdentity
        )
        XCTAssertEqual(
            measurements.lineage.sourceColourInterpretation,
            source.sourceColourInterpretation
        )
        XCTAssertEqual(measurements.lineage.encodedByteCount, source.encodedSourceSnapshot.encodedByteCount)
        XCTAssertEqual(measurements.lineage.measurementPolicy.identifier, "ge3.oklab-raster-measurement.v1")
        XCTAssertEqual(measurements.lineage.pixelCount, 2)

        let other = try makeAuthority(pixels: [rgba(0, 0, 0)], width: 1, height: 1)
        XCTAssertThrowsError(try measurements.validate(against: other)) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.domain, .visualAnalysis)
        }
    }

    func testInvalidDimensionsAndIncompleteStorageAreRejected() throws {
        let source = try makeAuthority(pixels: [rgba(18, 52, 86)], width: 1, height: 1)
        let measurements = try measure(source)
        let sample = measurements.samples[0]

        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(width: 0, height: 1)
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(width: 1, height: 0)
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(width: -1, height: 4)
        )

        let empty = lineage(
            from: measurements.lineage,
            width: 0,
            height: 1,
            pixelCount: 0
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(lineage: empty, samples: [])
        )

        let mismatchedCount = lineage(
            from: measurements.lineage,
            width: 2,
            height: 2,
            pixelCount: 3
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(
                lineage: mismatchedCount,
                samples: [sample, sample, sample]
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(
                lineage: measurements.lineage,
                samples: []
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(
                lineage: measurements.lineage,
                samples: [sample, sample]
            )
        )
    }

    func testCheckedMultiplicationAndAllocationOverflowAreRejected() throws {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements.checkedPixelCount(
                width: Int.max,
                height: 2
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements.checkedStorageByteCount(
                pixelCount: Int.max
            )
        )
        XCTAssertEqual(
            try GenerationEngine3OKLabRasterMeasurements.checkedStorageByteCount(pixelCount: 1),
            24
        )

        let source = try makeAuthority(pixels: [rgba(0, 0, 0)], width: 1, height: 1)
        let measurements = try measure(source)
        let overflowPixels = lineage(
            from: measurements.lineage,
            width: Int.max,
            height: 2,
            pixelCount: Int.max
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(
                lineage: overflowPixels,
                samples: measurements.samples
            )
        )

        let overflowBytes = lineage(
            from: measurements.lineage,
            width: Int.max,
            height: 1,
            pixelCount: Int.max
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurements(
                lineage: overflowBytes,
                samples: measurements.samples
            )
        )
    }

    func testConversionFailureFailsClosed() throws {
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

    func testWhiteSampleRemainsUnclampedAndMatchesKernel() throws {
        let source = try makeAuthority(pixels: [rgba(255, 255, 255)], width: 1, height: 1)
        let measurements = try measure(source)
        let expected = try GenerationEngine3OKLabMath.convert(
            canonicalNonlinearSRGB: source.raster.pixels[0]
        )
        XCTAssertEqual(measurements.samples[0], expected)
        XCTAssertEqual(measurements.samples[0].L.bitPattern, expected.L.bitPattern)
        XCTAssertGreaterThan(measurements.samples[0].L, 1)
    }

    func testPassDoesNotAllocateASecondFullSizeWorkingBuffer() throws {
        let source = try readUTF8(measurementSourceURL())
        XCTAssertTrue(source.contains("samples.reserveCapacity(pixelCount)"))
        XCTAssertTrue(source.contains("for pixel in pixels"))
        XCTAssertTrue(source.contains("GenerationEngine3OKLabMath.convert(canonicalNonlinearSRGB: pixel)"))
        XCTAssertFalse(source.contains("pixels.map"))
        XCTAssertFalse(source.contains("[GenerationEngine3OKLab](repeating:"))
        XCTAssertEqual(MemoryLayout<GenerationEngine3OKLab>.stride, 24)
        XCTAssertEqual(GenerationEngine3OKLabRasterMeasurements.bytesPerSample, 24)

        let studio = try readUTF8(studioServiceURL())
        XCTAssertFalse(studio.contains("GenerationEngine3OKLabRasterMeasurementPass.measure"))
        XCTAssertFalse(studio.contains("GenerationEngine3OKLabRasterMeasurements("))
        XCTAssertFalse(studio.contains("ge3.oklab-raster-measurement.v1"))
    }

    func testWrongPolicyIsRejected() throws {
        let source = try makeAuthority(pixels: [rgba(1, 2, 3)], width: 1, height: 1)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabRasterMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-oklab-raster"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-raster"),
                passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster"),
                measurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy(
                    identifier: "ge3.oklab-raster-measurement.invalid"
                )
            )
        )
    }

    // MARK: - Helpers

    private func measure(
        _ source: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3OKLabRasterMeasurements {
        try GenerationEngine3OKLabRasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: GenerationEngine3RunIdentity("run-oklab-raster"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-oklab-raster"),
            passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity("pass-oklab-raster")
        )
    }

    private func assertMatchesIndividualConversions(
        _ measurements: GenerationEngine3OKLabRasterMeasurements,
        source: GenerationEngine3DecodedSourceAuthority,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        XCTAssertEqual(measurements.samples.count, source.raster.pixelCount, file: file, line: line)
        for y in 0..<source.raster.height {
            for x in 0..<source.raster.width {
                let index = (y * source.raster.width) + x
                let expected = try GenerationEngine3OKLabMath.convert(
                    canonicalNonlinearSRGB: try source.raster.pixel(x: x, y: y)
                )
                XCTAssertEqual(measurements.samples[index], expected, file: file, line: line)
                XCTAssertEqual(
                    try measurements.sample(x: x, y: y),
                    expected,
                    file: file,
                    line: line
                )
            }
        }
    }

    private func makeAuthority(
        pixels: [(UInt8, UInt8, UInt8, UInt8)],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let bytes = pixels.flatMap { [$0.0, $0.1, $0.2, $0.3] }
        let url = try Support.writeUntaggedPNG(
            width: width,
            height: height,
            pixelsRGBA: bytes,
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        return try Support.makeAuthority(fileURL: url, sourceIdentityToken: "oklab-raster-measurement")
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
        let sourceIdentity = GenerationEngine3SourceIdentity("oklab-raster-invalid-pixel")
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
            decoderImplementationIdentity: "test-oklab-raster-fixture",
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

    private func lineage(
        from lineage: GenerationEngine3OKLabRasterMeasurementLineage,
        width: Int,
        height: Int,
        pixelCount: Int
    ) -> GenerationEngine3OKLabRasterMeasurementLineage {
        GenerationEngine3OKLabRasterMeasurementLineage(
            sourceIdentity: lineage.sourceIdentity,
            rasterPolicy: lineage.rasterPolicy,
            decoderImplementationIdentity: lineage.decoderImplementationIdentity,
            sourceColourInterpretation: lineage.sourceColourInterpretation,
            runIdentity: lineage.runIdentity,
            configurationIdentity: lineage.configurationIdentity,
            passIdentity: lineage.passIdentity,
            measurementPolicy: lineage.measurementPolicy,
            width: width,
            height: height,
            pixelCount: pixelCount,
            encodedByteCount: lineage.encodedByteCount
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
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent(
                "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabRasterMeasurement.swift"
            )
    }

    private func studioServiceURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Jeska Studio/Services/GenerationEngine3StudioService.swift")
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
