//
//  GenerationEngine3CubeRootMathTests.swift
//  Jeska StudioTests
//
//  Provisional CORE-MATH cube-root wrapper and independent verification.
//  Exact bit comparisons only. No tolerances.
//

import CryptoKit
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CubeRootMathTests: XCTestCase {
    func testVendoredCoreMathSourceMatchesPinnedHash() throws {
        let source = try vendoredCoreMathSourceURL()
        let digest = SHA256.hash(data: try Data(contentsOf: source))
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        XCTAssertEqual(hex, "22db8d53cf794d7a9696ae48ad0e50a726d8203b78a2521c9dd7c7e0b62a6f6b")
        let text = try String(contentsOf: source, encoding: .utf8)
        XCTAssertTrue(text.contains("Copyright (c) 2021-2022 Alexei Sibidanov."))
        XCTAssertTrue(text.contains("Permission is hereby granted, free of charge"))
        XCTAssertTrue(text.contains("double\ncr_cbrt (double x)") || text.contains("cr_cbrt (double x)"))
    }

    func testPositiveZeroReturnsPositiveZero() throws {
        try assertAcceptedBits(0.0, expected: 0x0000_0000_0000_0000, label: "+0")
    }

    func testNegativeZeroIsRejected() {
        assertRejected(-0.0, label: "-0")
    }

    func testNegativeFiniteInputsAreRejected() {
        assertRejected(-1.0, label: "-1")
        assertRejected(-8.0, label: "-8")
        assertRejected(-Double.leastNonzeroMagnitude, label: "-minSubnormal")
        assertRejected(-Double.greatestFiniteMagnitude, label: "-maxFinite")
    }

    func testNaNAndInfinitiesAreRejected() {
        assertRejected(.nan, label: "NaN")
        assertRejected(.infinity, label: "+Inf")
        assertRejected(-.infinity, label: "-Inf")
        assertRejected(Double.signalingNaN, label: "sNaN")
    }

    func testPositiveSubnormalsAreAcceptedAndMatchReferences() throws {
        let values: [Double] = [
            Double.leastNonzeroMagnitude,
            Double(bitPattern: 0x0000_0000_0000_0002),
            Double(bitPattern: 0x0000_0000_0000_0010),
            Double(bitPattern: 0x000f_ffff_ffff_ffff)
        ]
        for value in values {
            try assertMatchesIndependentReferences(value, label: "subnormal \(hex(value))")
        }
    }

    func testNormalBoundariesMatchReferences() throws {
        let values: [Double] = [
            Double.leastNormalMagnitude,
            Double(bitPattern: Double.leastNormalMagnitude.bitPattern - 1),
            Double(bitPattern: Double.leastNormalMagnitude.bitPattern + 1),
            Double.greatestFiniteMagnitude,
            Double(bitPattern: Double.greatestFiniteMagnitude.bitPattern - 1),
            1.0,
            Double(bitPattern: 1.0.bitPattern - 1),
            Double(bitPattern: 1.0.bitPattern + 1)
        ]
        for value in values {
            try assertMatchesIndependentReferences(value, label: "boundary \(hex(value))")
        }
    }

    func testPowersOfTwoAndNeighboursMatchReferences() throws {
        for biased in 0...2046 {
            let bits: UInt64
            if biased == 0 {
                bits = 1
            } else {
                bits = UInt64(biased) << 52
            }
            let power = Double(bitPattern: bits)
            if power > 0, power.isFinite {
                try assertMatchesIndependentReferences(power, label: "pow2 \(hex(power))")
                if bits > 1 {
                    try assertMatchesIndependentReferences(
                        Double(bitPattern: bits - 1),
                        label: "pow2-1 \(hex(Double(bitPattern: bits - 1)))"
                    )
                }
                if bits < 0x7fef_ffff_ffff_ffff {
                    try assertMatchesIndependentReferences(
                        Double(bitPattern: bits + 1),
                        label: "pow2+1 \(hex(Double(bitPattern: bits + 1)))"
                    )
                }
            }
        }
    }

    func testExactRootsMatchReferences() throws {
        let roots: [Double] = [1, 2, 3, 4, 5, 8, 16, 27, 64, 125, 0.5, 0.25, 0.125]
        for root in roots {
            let cube = root * root * root
            try assertMatchesIndependentReferences(cube, label: "exact cube of \(root)")
            let produced = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(
                ofNonnegativeFinite: cube
            )
            XCTAssertEqual(produced.bitPattern, root.bitPattern)
        }
    }

    func testNamedHardCasesMatchReferences() throws {
        let cases: [(String, UInt64)] = [
            ("11B blue LMS S", 0x3fe4_28c9_181b_b30d),
            ("Apple reported worst", 0x40af_ed1f_e9f1_122d),
            ("CORE-MATH RN hard 1", 0x4009_b782_23aa_307c),
            ("CORE-MATH RN hard 2", 0x401a_202b_fc89_ddff)
        ]
        for (label, bits) in cases {
            try assertMatchesIndependentReferences(Double(bitPattern: bits), label: label)
        }
    }

    func testPublishedWorstCasesMatchReferences() throws {
        let cases = try loadPublishedWorstCases()
        XCTAssertGreaterThan(cases.count, 100_000)
        var positiveFinite = 0
        for (index, bits) in cases.enumerated() {
            let value = Double(bitPattern: bits)
            if bits == 0 {
                try assertAcceptedBits(0.0, expected: 0, label: "wc[\(index)] +0")
            } else if bits == 0x8000_0000_0000_0000 || !value.isFinite || value < 0 {
                assertRejected(value, label: "wc[\(index)] rejected")
            } else {
                positiveFinite += 1
                try assertMatchesIndependentReferences(
                    value,
                    label: "wc[\(index)]"
                )
            }
        }
        XCTAssertGreaterThan(positiveFinite, 100_000)
    }

    func testCanonicalEightBitChannelDecodesMatchReferences() throws {
        for channel in 0...255 {
            // Production 8-bit import normalizes samples as Double(sample) / 255.0.
            let encoded = Double(channel) / 255.0
            let linear = GenerationEngine3PhysicalRasterMath.decodeTransfer(encoded)
            if linear == 0 {
                try assertAcceptedBits(0.0, expected: 0, label: "decode(\(channel)) zero")
            } else {
                try assertMatchesIndependentReferences(linear, label: "decode(\(channel))")
            }
        }
    }

    func testCanonicalRasterPromotedEightBitChannelDecodesMatchReferences() throws {
        for channel in 0...255 {
            // Opaque 8-bit sRGB interpretation stores Float32 components whose
            // binary64 promotion is Double(Float(channel) / 255.0).
            let encoded = Double(Float(channel) / 255.0)
            let linear = GenerationEngine3PhysicalRasterMath.decodeTransfer(encoded)
            if linear == 0 {
                try assertAcceptedBits(0.0, expected: 0, label: "raster-decode(\(channel)) zero")
            } else {
                try assertMatchesIndependentReferences(
                    linear,
                    label: "raster-decode(\(channel))"
                )
            }
        }
    }

    func testFixedRandomPositiveValuesMatchReferences() throws {
        var state: UInt64 = 0x9e37_74b1_11c0_ffee
        for index in 0..<2_048 {
            state = state &* 6_364_136_223_846_793_005 &+ 1
            var bits = state & 0x7fef_ffff_ffff_ffff
            if bits == 0 {
                bits = 1
            }
            try assertMatchesIndependentReferences(
                Double(bitPattern: bits),
                label: "random[\(index)]"
            )
        }
    }

    func testRoundingModeRejection() throws {
        let original = jeska_ge3_test_fegetround()
        defer { _ = jeska_ge3_test_fesetround(original) }

        XCTAssertEqual(original, jeska_ge3_test_fe_tonearest())
        _ = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: 8.0)

        for mode in [
            jeska_ge3_test_fe_upward(),
            jeska_ge3_test_fe_downward(),
            jeska_ge3_test_fe_towardzero()
        ] {
            XCTAssertEqual(jeska_ge3_test_fesetround(mode), 0)
            XCTAssertThrowsError(
                try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: 8.0)
            ) { error in
                XCTAssertEqual(error as? GenerationEngine3CubeRootMath.Failure, .rejectedRoundingMode)
            }
            XCTAssertEqual(jeska_ge3_test_fesetround(jeska_ge3_test_fe_tonearest()), 0)
        }
    }

    func testIndependentReferencesAgreeOnHardCases() throws {
        let samples: [UInt64] = [
            0x0000_0000_0000_0001,
            0x0010_0000_0000_0000,
            0x3ff0_0000_0000_0000,
            0x3fe4_28c9_181b_b30d,
            0x40af_ed1f_e9f1_122d,
            0x4009_b782_23aa_307c,
            0x401a_202b_fc89_ddff,
            0x7fef_ffff_ffff_ffff
        ]
        for bits in samples {
            let value = Double(bitPattern: bits)
            let mpfr = try mpfrReference(value)
            let integer = try integerReference(value)
            XCTAssertEqual(mpfr.bitPattern, integer.bitPattern, "references disagree for \(hex(value))")
        }
    }

    // MARK: - Helpers

    private func assertAcceptedBits(
        _ value: Double,
        expected: UInt64,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let produced = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(
            ofNonnegativeFinite: value
        )
        XCTAssertEqual(
            produced.bitPattern,
            expected,
            "\(label): got \(hex(produced)) expected 0x\(String(expected, radix: 16))",
            file: file,
            line: line
        )
    }

    private func assertRejected(
        _ value: Double,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(
            try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: value),
            label,
            file: file,
            line: line
        ) { error in
            XCTAssertEqual(
                error as? GenerationEngine3CubeRootMath.Failure,
                .rejectedInput,
                label,
                file: file,
                line: line
            )
        }
    }

    private func assertMatchesIndependentReferences(
        _ value: Double,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let mpfr = try mpfrReference(value)
        let integer = try integerReference(value)
        XCTAssertEqual(
            mpfr.bitPattern,
            integer.bitPattern,
            "\(label): MPFR \(hex(mpfr)) != integer \(hex(integer))",
            file: file,
            line: line
        )
        let produced = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(
            ofNonnegativeFinite: value
        )
        XCTAssertEqual(
            produced.bitPattern,
            mpfr.bitPattern,
            "\(label): production \(hex(produced)) != reference \(hex(mpfr))",
            file: file,
            line: line
        )
        XCTAssertTrue(produced.isFinite, label, file: file, line: line)
        XCTAssertGreaterThan(produced, 0, label, file: file, line: line)
    }

    private func mpfrReference(_ value: Double) throws -> Double {
        var result = 0.0
        let status = jeska_ge3_cbrt_mpfr_ref(value, &result)
        XCTAssertEqual(status, 0)
        return result
    }

    private func integerReference(_ value: Double) throws -> Double {
        var result = 0.0
        let status = jeska_ge3_cbrt_integer_ref(value, &result)
        XCTAssertEqual(status, 0)
        return result
    }

    private func hex(_ value: Double) -> String {
        String(format: "0x%016llx", value.bitPattern)
    }

    private func vendoredCoreMathSourceURL() throws -> URL {
        let testsRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return testsRoot
            .appendingPathComponent("Jeska Studio")
            .appendingPathComponent("Engines/GenerationEngine3/Numerics/Vendor/CORE-MATH/cbrt.c")
    }

    private func loadPublishedWorstCases() throws -> [UInt64] {
        let url: URL
        if let bundled = Bundle(for: GenerationEngine3CubeRootMathTests.self)
            .url(forResource: "cbrt", withExtension: "wc") {
            url = bundled
        } else {
            url = URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .appendingPathComponent("Numerics/cbrt.wc")
        }
        let text = try String(contentsOf: url, encoding: .utf8)
        return try text.split(whereSeparator: \.isNewline).compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                return nil
            }
            guard let value = Double(trimmed) else {
                throw NSError(
                    domain: "GenerationEngine3CubeRootMathTests",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Unreadable worst-case line: \(trimmed)"]
                )
            }
            return value.bitPattern
        }
    }
}
