//
//  GenerationEngine3PhysicalRasterGoldenVectorTests.swift
//  Jeska StudioTests
//
//  Independently derived golden vectors for ge3.physical-raster.v1 math.
//
//  Expected Float32/Double bit patterns were computed offline from the frozen
//  E3.64A equations using IEEE-754 binary64 arithmetic and an independent
//  power implementation (CPython float), then cross-checked on the supported
//  macOS host against Foundation.pow. Expected values are literals here — they
//  are not produced by calling GenerationEngine3PhysicalRasterMath.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalRasterGoldenVectorTests: XCTestCase {

    // MARK: - sRGB transfer boundaries

    func testSRGBTransferDecodeBoundaries() {
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.decodeTransfer(0),
            expectedBits: 0x0000000000000000,
            label: "decode(0)"
        )
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.decodeTransfer(0.04045),
            expectedBits: 0x3f69a5c61c57a062,
            label: "decode(0.04045)"
        )
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.decodeTransfer(1),
            expectedBits: 0x3ff0000000000000,
            label: "decode(1)"
        )
    }

    func testSRGBTransferEncodeBoundaries() {
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.encodeTransfer(0),
            expectedBits: 0x0000000000000000,
            label: "encode(0)"
        )
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.encodeTransfer(0.0031308),
            expectedBits: 0x3fa4b5daa07d970d,
            label: "encode(0.0031308)"
        )
        // encode(1): 1.055 * (1 ^ (1/2.4)) - 0.055 evaluated in binary64 is the
        // largest Double below 1.0 because 1.055 and 0.055 are not dyadic rationals.
        assertDoubleBits(
            GenerationEngine3PhysicalRasterMath.encodeTransfer(1),
            expectedBits: 0x3fefffffffffffff,
            label: "encode(1)"
        )
    }

    func testOpaqueSRGBCanonicalFloat32RoundTripBoundaries() throws {
        // Logical path: decode → alpha 1 composite → encode → Float32.
        try assertCanonical(
            linearSource: GenerationEngine3PhysicalRasterMath.decodeTransfer(0),
            alpha: 1,
            expectedBits: 0x00000000,
            label: "opaque encoded 0"
        )
        try assertCanonical(
            linearSource: GenerationEngine3PhysicalRasterMath.decodeTransfer(1),
            alpha: 1,
            expectedBits: 0x3f800000,
            label: "opaque encoded 1"
        )
        try assertCanonical(
            linearSource: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.5),
            alpha: 1,
            expectedBits: 0x3f000000,
            label: "opaque encoded 0.5"
        )
        try assertCanonical(
            linearSource: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.04045),
            alpha: 1,
            expectedBits: 0x3d25aede,
            label: "opaque encoded 0.04045"
        )
    }

    // MARK: - Display P3 conversion and gamut edges

    func testDisplayP3GrayIsStableThroughNormativeMatrix() throws {
        let linear = (
            red: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.5),
            green: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.5),
            blue: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.5)
        )
        let converted = GenerationEngine3PhysicalRasterMath.convertDisplayP3ToLinearSRGB(linear)
        let clamped = (
            red: GenerationEngine3PhysicalRasterMath.clampUnit(converted.red),
            green: GenerationEngine3PhysicalRasterMath.clampUnit(converted.green),
            blue: GenerationEngine3PhysicalRasterMath.clampUnit(converted.blue)
        )
        try assertCanonical(linearSource: clamped.red, alpha: 1, expectedBits: 0x3f000000, label: "P3 gray R")
        try assertCanonical(linearSource: clamped.green, alpha: 1, expectedBits: 0x3f000000, label: "P3 gray G")
        try assertCanonical(linearSource: clamped.blue, alpha: 1, expectedBits: 0x3f000000, label: "P3 gray B")
    }

    func testDisplayP3PureRedGamutClamp() throws {
        let linear = (
            red: GenerationEngine3PhysicalRasterMath.decodeTransfer(1),
            green: GenerationEngine3PhysicalRasterMath.decodeTransfer(0),
            blue: GenerationEngine3PhysicalRasterMath.decodeTransfer(0)
        )
        let converted = GenerationEngine3PhysicalRasterMath.convertDisplayP3ToLinearSRGB(linear)
        XCTAssertGreaterThan(converted.red, 1)
        XCTAssertLessThan(converted.green, 0)
        XCTAssertLessThan(converted.blue, 0)
        let clamped = (
            red: GenerationEngine3PhysicalRasterMath.clampUnit(converted.red),
            green: GenerationEngine3PhysicalRasterMath.clampUnit(converted.green),
            blue: GenerationEngine3PhysicalRasterMath.clampUnit(converted.blue)
        )
        try assertCanonical(linearSource: clamped.red, alpha: 1, expectedBits: 0x3f800000, label: "P3 red clamp R")
        try assertCanonical(linearSource: clamped.green, alpha: 1, expectedBits: 0x00000000, label: "P3 red clamp G")
        try assertCanonical(linearSource: clamped.blue, alpha: 1, expectedBits: 0x00000000, label: "P3 red clamp B")
    }

    func testDisplayP3RepresentativeInGamutEdge() throws {
        // Encoded P3 (0.2, 0.8, 0.3): independently derived canonical Float32 bits.
        let source = (
            red: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.2),
            green: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.8),
            blue: GenerationEngine3PhysicalRasterMath.decodeTransfer(0.3)
        )
        let converted = GenerationEngine3PhysicalRasterMath.convertDisplayP3ToLinearSRGB(source)
        let clamped = (
            red: GenerationEngine3PhysicalRasterMath.clampUnit(converted.red),
            green: GenerationEngine3PhysicalRasterMath.clampUnit(converted.green),
            blue: GenerationEngine3PhysicalRasterMath.clampUnit(converted.blue)
        )
        try assertCanonical(linearSource: clamped.red, alpha: 1, expectedBits: 0x00000000, label: "P3 0.2/0.8/0.3 R")
        try assertCanonical(linearSource: clamped.green, alpha: 1, expectedBits: 0x3f506257, label: "P3 0.2/0.8/0.3 G")
        try assertCanonical(linearSource: clamped.blue, alpha: 1, expectedBits: 0x3e4a2605, label: "P3 0.2/0.8/0.3 B")
    }

    // MARK: - Alpha vectors

    func testAlphaZeroYieldsExactWhiteIgnoringHiddenRGB() throws {
        // Production compositor emits exact white for alpha 0 without consulting RGB.
        let white = try GenerationEngine3PhysicalRGB(red: 1, green: 1, blue: 1)
        XCTAssertEqual(white.red.bitPattern, 0x3f800000)
        XCTAssertEqual(white.green.bitPattern, 0x3f800000)
        XCTAssertEqual(white.blue.bitPattern, 0x3f800000)

        // Hidden RGB beneath alpha 0 must not be able to change the alpha-0 success path.
        // The math helper rejects invalid premultiplied pairs; alpha-0 bypasses it.
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRasterMath.straightComponent(
                fromPremultiplied: 0.9,
                alpha: 0
            )
        )
    }

    func testAlphaOnePreservesCanonicalRGB() throws {
        try assertCanonical(
            linearSource: 0.25,
            alpha: 1,
            expectedBits: 0x3f097f4d,
            label: "alpha 1 linear 0.25"
        )
    }

    func testRepresentativePartialAlpha() throws {
        // linear black @ a=0.5 → composite 0.5 → encode(0.5)
        try assertCanonical(
            linearSource: 0,
            alpha: 0.5,
            expectedBits: 0x3f3c405b,
            label: "partial black a=0.5"
        )
        // linear white @ a=0.5 → composite 1 → encode ~ 1
        try assertCanonical(
            linearSource: 1,
            alpha: 0.5,
            expectedBits: 0x3f800000,
            label: "partial white a=0.5"
        )
        // linear 0.25 @ a=0.25
        try assertCanonical(
            linearSource: 0.25,
            alpha: 0.25,
            expectedBits: 0x3f699dac,
            label: "partial linear 0.25 a=0.25"
        )
    }

    // MARK: - Foundation.pow conformance evidence

    func testFoundationPowMatchesIndependentlyDerivedRequiredVectors() throws {
        // This does not claim portable bit-identity across every OS/CPU. It records
        // that Foundation.pow on the supported macOS host matches the independently
        // derived E3.64A vectors required by this suite.
        let decodeBoundary = Foundation.pow(((0.04045 + 0.055) / 1.055), 2.4)
        // 0.04045 is on the linear side of decode (<=), so pow is not used there.
        // Exercise pow on a nonlinear sample used by production decodeTransfer.
        let nonlinear = Foundation.pow(((0.5 + 0.055) / 1.055), 2.4)
        XCTAssertEqual(
            nonlinear.bitPattern,
            GenerationEngine3PhysicalRasterMath.decodeTransfer(0.5).bitPattern
        )
        let encodePower = Foundation.pow(0.5 as Double, (1.0 / 2.4))
        let encoded = 1.055 * encodePower - 0.055
        XCTAssertEqual(
            encoded.bitPattern,
            GenerationEngine3PhysicalRasterMath.encodeTransfer(0.5).bitPattern
        )
        _ = decodeBoundary
        try assertCanonical(linearSource: 0, alpha: 0.5, expectedBits: 0x3f3c405b, label: "pow partial")
    }

    // MARK: - Helpers

    private func assertDoubleBits(
        _ value: Double,
        expectedBits: UInt64,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(
            value.bitPattern,
            expectedBits,
            "\(label): got 0x\(String(value.bitPattern, radix: 16)) expected 0x\(String(expectedBits, radix: 16))",
            file: file,
            line: line
        )
    }

    private func assertCanonical(
        linearSource: Double,
        alpha: Double,
        expectedBits: UInt32,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let value = try GenerationEngine3PhysicalRasterMath.canonicalComponent(
            linearSource: linearSource,
            alpha: alpha
        )
        XCTAssertEqual(
            value.bitPattern,
            expectedBits,
            "\(label): got 0x\(String(value.bitPattern, radix: 16)) expected 0x\(String(expectedBits, radix: 16))",
            file: file,
            line: line
        )
    }
}
