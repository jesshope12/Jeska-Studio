//
//  GenerationEngine3ProductionRasterInputAuditTests.swift
//  Jeska StudioTests
//
//  Test-only evidence for the production 8-bit import representation and
//  the canonical Float32 raster actually stored after interpretation.
//  Does not change physical raster mathematics or raster identity.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ProductionRasterInputAuditTests: XCTestCase {
    func testProductionEightBitImportStoresCanonicalFloat32AfterKernel() throws {
        var pixels: [UInt8] = []
        pixels.reserveCapacity(256 * 4)
        for channel in 0...255 {
            let sample = UInt8(channel)
            pixels.append(contentsOf: [sample, sample, sample, 255])
        }

        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 256,
            height: 1,
            pixelsRGBA: pixels,
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }

        let authority = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(fileURL: url)
        XCTAssertEqual(authority.raster.width, 256)
        XCTAssertEqual(authority.raster.height, 1)

        var storedMatchesFloatSampleOver255 = 0
        var storedMatchesFloatOfDoubleSampleOver255 = 0
        var storedDiffersFromBoth = 0
        var report = "channel production_encoded_bits float32_promoted_encoded_bits stored_red_bits stored_equals_float_c_over_255 stored_equals_float_of_double_c_over_255 production_decode_bits\n"

        for channel in 0...255 {
            let pixel = try authority.raster.pixel(x: channel, y: 0)
            XCTAssertEqual(pixel.red.bitPattern, pixel.green.bitPattern)
            XCTAssertEqual(pixel.red.bitPattern, pixel.blue.bitPattern)

            let productionEncoded = Double(channel) / 255.0
            let promotedEncoded = Double(Float(channel) / 255.0)
            let floatSampleOver255 = Float(channel) / 255
            let floatOfDouble = Float(productionEncoded)
            let stored = pixel.red
            let equalsPromoted = stored.bitPattern == floatSampleOver255.bitPattern
            let equalsFloatOfDouble = stored.bitPattern == floatOfDouble.bitPattern
            if equalsPromoted { storedMatchesFloatSampleOver255 += 1 }
            if equalsFloatOfDouble { storedMatchesFloatOfDoubleSampleOver255 += 1 }
            if !equalsPromoted && !equalsFloatOfDouble { storedDiffersFromBoth += 1 }

            let productionLinear = GenerationEngine3PhysicalRasterMath.decodeTransfer(productionEncoded)
            report += String(
                format: "%d %016llx %016llx %08x %d %d %016llx\n",
                channel,
                productionEncoded.bitPattern,
                promotedEncoded.bitPattern,
                stored.bitPattern,
                equalsPromoted ? 1 : 0,
                equalsFloatOfDouble ? 1 : 0,
                productionLinear.bitPattern
            )
        }

        let output = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("jeska-e374l12a-canonical-raster.txt")
        try report.write(to: output, atomically: true, encoding: .utf8)

        print("canonical_raster_report=\(output.path)")
        print("stored_matches_Float(channel)/255=\(storedMatchesFloatSampleOver255)")
        print("stored_matches_Float(Double(channel)/255)=\(storedMatchesFloatOfDoubleSampleOver255)")
        print("stored_differs_from_both=\(storedDiffersFromBoth)")

        XCTAssertEqual(authority.raster.pixelCount, 256)
        XCTAssertEqual(storedMatchesFloatSampleOver255, 256)
        XCTAssertEqual(storedMatchesFloatOfDoubleSampleOver255, 256)
        XCTAssertEqual(storedDiffersFromBoth, 0)
    }

    func testOpaqueEightBitRGBCanonicalStorageMatchesIndependentChannels() throws {
        let samples: [(UInt8, UInt8, UInt8)] = [
            (0, 0, 0),
            (1, 2, 3),
            (10, 11, 128),
            (254, 1, 255),
            (255, 255, 255)
        ]
        var pixels: [UInt8] = []
        for sample in samples {
            pixels.append(contentsOf: [sample.0, sample.1, sample.2, 255])
        }
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: samples.count,
            height: 1,
            pixelsRGBA: pixels,
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }

        let authority = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(fileURL: url)
        for (index, sample) in samples.enumerated() {
            let pixel = try authority.raster.pixel(x: index, y: 0)
            XCTAssertEqual(pixel.red.bitPattern, (Float(sample.0) / 255).bitPattern)
            XCTAssertEqual(pixel.green.bitPattern, (Float(sample.1) / 255).bitPattern)
            XCTAssertEqual(pixel.blue.bitPattern, (Float(sample.2) / 255).bitPattern)
            XCTAssertEqual(Double(pixel.red).bitPattern, (Double(Float(sample.0) / 255.0)).bitPattern)
            XCTAssertEqual(Double(pixel.green).bitPattern, (Double(Float(sample.1) / 255.0)).bitPattern)
            XCTAssertEqual(Double(pixel.blue).bitPattern, (Double(Float(sample.2) / 255.0)).bitPattern)
        }
    }

    func testProductionDecodeTransferChannelBits() throws {
        var report = "channel production_encoded_bits production_decode_bits\n"
        for channel in 0...255 {
            let encoded = Double(channel) / 255.0
            let linear = GenerationEngine3PhysicalRasterMath.decodeTransfer(encoded)
            report += String(
                format: "%d %016llx %016llx\n",
                channel,
                encoded.bitPattern,
                linear.bitPattern
            )
            if channel == 0 {
                XCTAssertEqual(encoded.bitPattern, 0)
                XCTAssertEqual(linear.bitPattern, 0)
            } else {
                XCTAssertGreaterThan(linear, 0)
                XCTAssertTrue(linear.isFinite)
            }
        }
        let output = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("jeska-e374l12a-production-decode.txt")
        try report.write(to: output, atomically: true, encoding: .utf8)
        print("production_decode_report=\(output.path)")
    }
}
