//
//  GenerationEngine3OKLabMathTests.swift
//  Jeska StudioTests
//
//  E3.74L.13B — OKLab numerical conversion kernel.
//  Golden bits were generated from the frozen production kernel on this
//  host. Exact binary64 comparisons only. No tolerances.
//

import Darwin
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3OKLabMathTests: XCTestCase {
    func testBlackConvertsToPositiveZeroOKLab() throws {
        let lab = try convert(0, 0, 0)
        assertBits(lab, L: 0x0000_0000_0000_0000, a: 0x0000_0000_0000_0000, b: 0x0000_0000_0000_0000, label: "black")
        XCTAssertEqual(lab.L.bitPattern, 0)
        XCTAssertEqual(lab.a.bitPattern, 0)
        XCTAssertEqual(lab.b.bitPattern, 0)
    }

    func testWhiteGoldenVector() throws {
        let lab = try convert(1, 1, 1)
        assertBits(
            lab,
            L: 0x3ff0_0000_0000_0001,
            a: 0xbcc2_0000_0000_0000,
            b: 0x0000_0000_0000_0000,
            label: "white"
        )
    }

    func testPrimaryGoldenVectors() throws {
        assertBits(
            try convert(1, 0, 0),
            L: 0x3fe4_1835_d8ec_7d8c,
            a: 0x3fcc_c850_227c_0a17,
            b: 0x3fc0_1bbb_16ba_a696,
            label: "red"
        )
        assertBits(
            try convert(0, 1, 0),
            L: 0x3feb_b9df_93a7_19e2,
            a: 0xbfcd_f007_3b88_12a0,
            b: 0x3fc6_f9ce_17d3_14f0,
            label: "green"
        )
        assertBits(
            try convert(0, 0, 1),
            L: 0x3fdc_edca_f239_c2bb,
            a: 0xbfa0_9e33_5dc5_7548,
            b: 0xbfd3_f013_d4d7_8e64,
            label: "blue"
        )
    }

    func testNeutralGreyGoldenVectors() throws {
        assertBits(
            try convert(0.25, 0.25, 0.25),
            L: 0x3fd7_b6f7_72a3_8077,
            a: 0xbcb4_0000_0000_0000,
            b: 0x3c90_0000_0000_0000,
            label: "grey-0.25"
        )
        assertBits(
            try convert(0.5, 0.5, 0.5),
            L: 0x3fe3_244b_ea56_b9f5,
            a: 0xbcb8_0000_0000_0000,
            b: 0xbc90_0000_0000_0000,
            label: "grey-0.5"
        )
        let grey128 = Float(128) / 255
        assertBits(
            try convert(grey128, grey128, grey128),
            L: 0x3fe3_3224_503a_8739,
            a: 0xbcbc_0000_0000_0000,
            b: 0x3c90_0000_0000_0000,
            label: "grey-128"
        )
    }

    func testCanonicalFloat32GoldenVectors() throws {
        assertBits(
            try convert(Float(18) / 255, Float(52) / 255, Float(86) / 255),
            L: 0x3fd4_6d41_6827_9aed,
            a: 0xbf97_f2db_f073_ab48,
            b: 0xbfb1_8e35_1d5b_1bec,
            label: "canonical-8bit"
        )
        assertBits(
            try convert(
                Float(bitPattern: 0x3eaa_aaab),
                Float(bitPattern: 0x3f12_3456),
                Float(bitPattern: 0x3e4c_cccd)
            ),
            L: 0x3fe3_1899_b0a7_f7f5,
            a: 0xbfba_4cc8_8653_a002,
            b: 0x3fb9_4e32_6849_49d0,
            label: "off-lattice"
        )
        assertBits(
            try convert(Float(bitPattern: 0x0000_0001), 0, 0),
            L: 0x3cb5_9439_1b95_6280,
            a: 0x3c9e_e89f_e03f_0648,
            b: 0x3c91_4c5b_d7c9_fc74,
            label: "min-positive-red"
        )
    }

    func testPhysicalRGBConversionMatchesCanonicalComponents() throws {
        let pixel = try GenerationEngine3PhysicalRGB(
            red: Float(18) / 255,
            green: Float(52) / 255,
            blue: Float(86) / 255
        )
        let fromPixel = try GenerationEngine3OKLabMath.convert(canonicalNonlinearSRGB: pixel)
        let fromComponents = try convert(pixel.red, pixel.green, pixel.blue)
        XCTAssertEqual(fromPixel, fromComponents)
    }

    func testDecodeTransferIntegration() throws {
        let red: Float = Float(18) / 255
        let green: Float = Float(52) / 255
        let blue: Float = Float(86) / 255
        let decoded = try GenerationEngine3OKLabMath.convertLinearSRGB(
            red: GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(red)),
            green: GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(green)),
            blue: GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(blue))
        )
        let canonical = try convert(red, green, blue)
        XCTAssertEqual(decoded, canonical)

        let source = try kernelSource()
        XCTAssertTrue(source.contains("GenerationEngine3PhysicalRasterMath.decodeTransfer"))
        XCTAssertFalse(source.contains("0.4122214708"))
        XCTAssertFalse(source.contains("0.5363325363"))
    }

    func testCorrectlyRoundedCubeRootIntegration() throws {
        let red: Float = 1
        let green: Float = 0
        let blue: Float = 0
        let linearRed = GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(red))
        let linearGreen = GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(green))
        let linearBlue = GenerationEngine3PhysicalRasterMath.decodeTransfer(Double(blue))

        let x = row(
            0x1.a649c610130b1p-2, 0x1.6e2a96ccdcb17p-2, 0x1.719fe95deff92p-3,
            linearRed, linearGreen, linearBlue
        )
        let y = row(
            0x1.b37c144093a36p-3, 0x1.6e2a96ccdcb17p-1, 0x1.27b32117f32dbp-4,
            linearRed, linearGreen, linearBlue
        )
        let z = row(
            0x1.3cb7548c0e484p-6, 0x1.e838c9112641fp-4, 0x1.e6ac26776ae5ep-1,
            linearRed, linearGreen, linearBlue
        )
        let lmsL = row(
            0x1.a356e8b3c5a56p-1, 0x1.72978dfc944fcp-2, -0x1.07eefa278e51fp-3,
            x, y, z
        )
        let lmsM = row(
            0x1.0e33bc5e266c8p-5, 0x1.dbcb7cce3b4d4p-1, 0x1.2818dbfcd3b01p-5,
            x, y, z
        )
        let lmsS = row(
            0x1.8aaae396cf22cp-5, 0x1.0e94ceccc0da3p-2, 0x1.4460618774bf8p-1,
            x, y, z
        )
        let lRoot = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: lmsL)
        let mRoot = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: lmsM)
        let sRoot = try GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot(ofNonnegativeFinite: lmsS)
        let expected = try GenerationEngine3OKLab(
            L: row(0x1.af02a5bd89727p-3, 0x1.965511a7bdcc2p-1, -0x1.0add8b9014550p-8, lRoot, mRoot, sRoot),
            a: row(0x1.fa5e1ca053eeep+0, -0x1.36dc1c4f757ffp+1, 0x1.cd686ffa5c437p-2, lRoot, mRoot, sRoot),
            b: row(0x1.a8696dce517a5p-6, 0x1.90c774327a5efp-1, -0x1.9e0abfa0eceacp-1, lRoot, mRoot, sRoot)
        )
        XCTAssertEqual(try convert(red, green, blue), expected)

        let source = try kernelSource()
        XCTAssertTrue(source.contains("GenerationEngine3CubeRootMath.correctlyRoundedCubeRoot"))
        XCTAssertFalse(source.contains("Foundation.cbrt"))
        XCTAssertFalse(source.contains(".cbrt("))
        XCTAssertFalse(source.contains("pow("))
    }

    func testNegativeLMSIsRejected() {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.convertLinearSRGB(red: -1, green: 0, blue: 0)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNegativeLMS)
        }
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.admittedLMS(-Double.leastNonzeroMagnitude)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNegativeLMS)
        }
    }

    func testNegativeZeroLMSIsRejected() {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.admittedLMS(-0.0)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNegativeZeroLMS)
        }
        XCTAssertNoThrow(try GenerationEngine3OKLabMath.admittedLMS(0.0))
    }

    func testNaNAndInfinityInputsAreRejected() {
        assertRejectedInput(.nan, 0, 0)
        assertRejectedInput(0, .infinity, 0)
        assertRejectedInput(0, 0, -.infinity)
        assertRejectedInput(.signalingNaN, 0, 0)
        assertRejectedInput(1.0000001, 0, 0)
        assertRejectedInput(-Float.leastNonzeroMagnitude, 0, 0)
    }

    func testNonFiniteIntermediatesAreRejected() {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.convertLinearSRGB(red: .nan, green: 0, blue: 0)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNonFiniteIntermediate)
        }
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.convertLinearSRGB(red: .infinity, green: 0, blue: 0)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNonFiniteIntermediate)
        }
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.convertLinearSRGB(
                red: Double.greatestFiniteMagnitude,
                green: Double.greatestFiniteMagnitude,
                blue: Double.greatestFiniteMagnitude
            )
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNonFiniteIntermediate)
        }
        XCTAssertThrowsError(
            try GenerationEngine3OKLabMath.admittedLMS(.nan)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNonFiniteIntermediate)
        }
        XCTAssertThrowsError(
            try GenerationEngine3OKLab(L: .infinity, a: 0, b: 0)
        ) { error in
            XCTAssertEqual(error as? GenerationEngine3OKLabMath.Failure, .rejectedNonFiniteIntermediate)
        }
    }

    func testRepeatedConversionIsDeterministic() throws {
        let first = try convert(Float(18) / 255, Float(52) / 255, Float(86) / 255)
        let second = try convert(Float(18) / 255, Float(52) / 255, Float(86) / 255)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.L.bitPattern, second.L.bitPattern)
        XCTAssertEqual(first.a.bitPattern, second.a.bitPattern)
        XCTAssertEqual(first.b.bitPattern, second.b.bitPattern)
    }

    func testPositiveZeroOutputCanonicalisation() throws {
        let black = try convert(0, 0, 0)
        XCTAssertEqual(black.L.bitPattern, 0)
        XCTAssertEqual(black.a.bitPattern, 0)
        XCTAssertEqual(black.b.bitPattern, 0)

        let fromNegativeZero = try convert(-0.0, -0.0, -0.0)
        XCTAssertEqual(fromNegativeZero, black)
        XCTAssertEqual(fromNegativeZero.L.bitPattern, 0)
        XCTAssertEqual(fromNegativeZero.a.bitPattern, 0)
        XCTAssertEqual(fromNegativeZero.b.bitPattern, 0)

        let canonicalised = try GenerationEngine3OKLab(L: -0.0, a: -0.0, b: -0.0)
        XCTAssertEqual(canonicalised.L.bitPattern, 0)
        XCTAssertEqual(canonicalised.a.bitPattern, 0)
        XCTAssertEqual(canonicalised.b.bitPattern, 0)
    }

    func testKernelDoesNotClampOrUseFusedOttossonMatrix() throws {
        let white = try convert(1, 1, 1)
        XCTAssertEqual(white.L.bitPattern, 0x3ff0_0000_0000_0001)
        XCTAssertGreaterThan(white.L, 1)

        let source = try kernelSource()
        XCTAssertTrue(source.contains("0x1.a649c610130b1p-2"))
        XCTAssertTrue(source.contains("0x1.a356e8b3c5a56p-1"))
        XCTAssertTrue(source.contains("0x1.af02a5bd89727p-3"))
        XCTAssertTrue(source.contains("GenerationEngine3PhysicalRasterMath.roundedMultiply"))
        XCTAssertTrue(source.contains("GenerationEngine3PhysicalRasterMath.roundedAdd"))
        XCTAssertFalse(source.contains("clampUnit"))
        XCTAssertFalse(source.contains("min(1"))
        XCTAssertFalse(source.contains("0.4122214708"))

        let studio = try readUTF8(
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Jeska Studio/Services/GenerationEngine3StudioService.swift")
        )
        XCTAssertFalse(studio.contains("GenerationEngine3OKLabMath"))
        XCTAssertFalse(studio.contains("convertCanonicalNonlinearSRGB"))
        XCTAssertFalse(studio.contains("convert(canonicalNonlinearSRGB"))
    }

    // MARK: - Helpers

    private func convert(_ red: Float, _ green: Float, _ blue: Float) throws -> GenerationEngine3OKLab {
        try GenerationEngine3OKLabMath.convertCanonicalNonlinearSRGB(
            red: red,
            green: green,
            blue: blue
        )
    }

    private func row(
        _ m0: Double,
        _ m1: Double,
        _ m2: Double,
        _ x: Double,
        _ y: Double,
        _ z: Double
    ) -> Double {
        let term0 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m0, x)
        let term1 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m1, y)
        let term2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(m2, z)
        let sum01 = GenerationEngine3PhysicalRasterMath.roundedAdd(term0, term1)
        return GenerationEngine3PhysicalRasterMath.roundedAdd(sum01, term2)
    }

    private func assertBits(
        _ lab: GenerationEngine3OKLab,
        L: UInt64,
        a: UInt64,
        b: UInt64,
        label: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(lab.L.bitPattern, L, "\(label) L", file: file, line: line)
        XCTAssertEqual(lab.a.bitPattern, a, "\(label) a", file: file, line: line)
        XCTAssertEqual(lab.b.bitPattern, b, "\(label) b", file: file, line: line)
        XCTAssertTrue(lab.L.isFinite && lab.a.isFinite && lab.b.isFinite, label, file: file, line: line)
    }

    private func assertRejectedInput(
        _ red: Float,
        _ green: Float,
        _ blue: Float,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(
            try convert(red, green, blue),
            file: file,
            line: line
        ) { error in
            XCTAssertEqual(
                error as? GenerationEngine3OKLabMath.Failure,
                .rejectedInput,
                file: file,
                line: line
            )
        }
    }

    private func kernelSource() throws -> String {
        try readUTF8(
            URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent(
                    "Jeska Studio/Engines/GenerationEngine3/Numerics/GenerationEngine3OKLabMath.swift"
                )
        )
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
