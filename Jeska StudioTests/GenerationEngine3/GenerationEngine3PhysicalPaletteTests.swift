//
//  GenerationEngine3PhysicalPaletteTests.swift
//  Jeska StudioTests
//
//  Focused physical palette authority suite.
//  Synthetic physical-raster fixtures only — not production-artwork measurements.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalPaletteTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Single-colour raster

    func testSingleColourRasterProducesExactlyOnePaletteColour() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let palette = try materialize(
            pixels: [red, red, red, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(palette.colourCount, 1)
        let colour = try XCTUnwrap(palette.colours.first)
        XCTAssertEqual(colour.paintNumber, 1)
        XCTAssertEqual(colour.rgb, red)
        XCTAssertEqual(colour.sampleCount, 4)
        XCTAssertEqual(colour.identity.redBits, red.red.bitPattern)
        XCTAssertEqual(colour.identity.greenBits, red.green.bitPattern)
        XCTAssertEqual(colour.identity.blueBits, red.blue.bitPattern)
        XCTAssertEqual(
            colour.identity.palettePolicyIdentifier,
            GenerationEngine3PhysicalPalettePolicy.physicalPaletteV1.identifier
        )
    }

    // MARK: - B. Multiple distinct colours

    func testMultipleDistinctColoursProduceExpectedCardinalityAndOrder() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        // 3 red, 2 green, 1 blue — frequency then RGB bits.
        let palette = try materialize(
            pixels: [blue, green, red, red, green, red],
            width: 3,
            height: 2
        )

        XCTAssertEqual(palette.colourCount, 3)
        XCTAssertEqual(palette.colours.map(\.paintNumber), [1, 2, 3])
        XCTAssertEqual(palette.colours.map(\.rgb), [red, green, blue])
        XCTAssertEqual(palette.colours.map(\.sampleCount), [3, 2, 1])
    }

    // MARK: - C. Duplicate colours

    func testDuplicateColoursDoNotCreateDuplicatePaletteEntries() throws {
        let a = try GenerationEngine3PhysicalRGB(red: 0.25, green: 0.5, blue: 0.75)
        let b = try GenerationEngine3PhysicalRGB(red: 0.25, green: 0.5, blue: 0.75)
        let other = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 0)
        let palette = try materialize(
            pixels: [a, other, b, a],
            width: 2,
            height: 2
        )

        XCTAssertEqual(palette.colourCount, 2)
        XCTAssertEqual(palette.colours.map(\.rgb), [a, other])
        XCTAssertEqual(palette.colours[0].sampleCount, 3)
        XCTAssertEqual(palette.colours[1].sampleCount, 1)
        XCTAssertEqual(Set(palette.colours.map(\.identity)).count, 2)
    }

    func testSignedZeroCanonicalizesToOnePhysicalColour() throws {
        let positiveZero = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 0)
        let negativeZero = try GenerationEngine3PhysicalRGB(red: -0.0, green: -0.0, blue: -0.0)
        let palette = try materialize(
            pixels: [positiveZero, negativeZero],
            width: 2,
            height: 1
        )

        XCTAssertEqual(palette.colourCount, 1)
        XCTAssertEqual(palette.colours[0].sampleCount, 2)
        XCTAssertEqual(palette.colours[0].rgb.red.bitPattern, Float(0).bitPattern)
    }

    // MARK: - D. Stable numbering

    func testSameInputAlwaysProducesIdenticalPaintNumbers() throws {
        let pixels = try distinctTieRaster()
        let first = try materialize(pixels: pixels, width: 2, height: 2)
        let second = try materialize(pixels: pixels, width: 2, height: 2)

        XCTAssertEqual(first.colours.map(\.paintNumber), second.colours.map(\.paintNumber))
        XCTAssertEqual(first.colours.map(\.rgb), second.colours.map(\.rgb))
        XCTAssertEqual(
            first.colours.map(\.paintNumber),
            [GenerationEngine3PhysicalPalettePolicy.firstPaintNumber, 2]
        )
    }

    // MARK: - E. Stable identity

    func testSamePhysicalInputProducesIdenticalColourIdentities() throws {
        let pixels = try distinctTieRaster()
        let baseline = try materialize(pixels: pixels, width: 2, height: 2).colours.map(\.identity)
        for _ in 0..<8 {
            let palette = try materialize(pixels: pixels, width: 2, height: 2)
            XCTAssertEqual(palette.colours.map(\.identity), baseline)
        }
        XCTAssertEqual(Set(baseline).count, 2)
    }

    // MARK: - F. Explicit tie-breaking

    func testEqualFrequencyOrdersByRGBBitPatterns() throws {
        let higherRed = try GenerationEngine3PhysicalRGB(red: 0.5, green: 0, blue: 0)
        let lowerRed = try GenerationEngine3PhysicalRGB(red: 0.25, green: 0, blue: 0)
        let palette = try materialize(
            pixels: [higherRed, lowerRed, higherRed, lowerRed],
            width: 2,
            height: 2
        )

        XCTAssertEqual(palette.colourCount, 2)
        XCTAssertEqual(palette.colours.map(\.sampleCount), [2, 2])
        XCTAssertEqual(palette.colours.map(\.rgb), [lowerRed, higherRed])
        XCTAssertLessThan(
            lowerRed.red.bitPattern,
            higherRed.red.bitPattern
        )
        XCTAssertEqual(palette.colours[0].paintNumber, 1)
        XCTAssertEqual(palette.colours[1].paintNumber, 2)
    }

    func testGreenBlueTieBreaksOnGreenThenBlueBits() throws {
        let a = try GenerationEngine3PhysicalRGB(red: 0, green: 0.25, blue: 0.75)
        let b = try GenerationEngine3PhysicalRGB(red: 0, green: 0.25, blue: 0.5)
        let palette = try materialize(
            pixels: [a, b],
            width: 1,
            height: 2
        )

        XCTAssertEqual(palette.colours.map(\.rgb), [b, a])
    }

    // MARK: - G. Raster traversal determinism

    func testPaletteDoesNotDependOnPixelLayoutWhenCountsMatch() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let scanA = try materialize(
            pixels: [red, green, red, green],
            width: 2,
            height: 2
        )
        let scanB = try materialize(
            pixels: [green, green, red, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(scanA.colours.map(\.identity), scanB.colours.map(\.identity))
        XCTAssertEqual(scanA.colours.map(\.paintNumber), scanB.colours.map(\.paintNumber))
        XCTAssertEqual(scanA.colours.map(\.rgb), scanB.colours.map(\.rgb))
        XCTAssertEqual(scanA.colours.map(\.sampleCount), scanB.colours.map(\.sampleCount))
    }

    func testRepeatedMaterializationIsStableAgainstHashRandomization() throws {
        let pixels = try [
            GenerationEngine3PhysicalRGB(red: 0.1, green: 0.2, blue: 0.3),
            GenerationEngine3PhysicalRGB(red: 0.4, green: 0.5, blue: 0.6),
            GenerationEngine3PhysicalRGB(red: 0.7, green: 0.8, blue: 0.9),
            GenerationEngine3PhysicalRGB(red: 0.1, green: 0.2, blue: 0.3)
        ]
        let baseline = try materialize(pixels: pixels, width: 2, height: 2)
        for _ in 0..<16 {
            let again = try materialize(pixels: pixels, width: 2, height: 2)
            XCTAssertEqual(again, baseline)
        }
    }

    // MARK: - H. Invalid raster values

    func testNonFiniteAndOutOfRangeComponentsAreRejected() {
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteColourKey.make(
                red: .nan,
                green: 0,
                blue: 0
            )
        ) { error in
            assertPaletteFailure(error, reason: .invalidRasterValues)
        }
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteColourKey.make(
                red: .infinity,
                green: 0,
                blue: 0
            )
        ) { error in
            assertPaletteFailure(error, reason: .invalidRasterValues)
        }
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteColourKey.make(
                red: -0.1,
                green: 0,
                blue: 0
            )
        ) { error in
            assertPaletteFailure(error, reason: .invalidRasterValues)
        }
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteColourKey.make(
                red: 1.1,
                green: 0,
                blue: 0
            )
        ) { error in
            assertPaletteFailure(error, reason: .invalidRasterValues)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRGB(red: .nan, green: 0, blue: 0)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .invalidColourData)
        }
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRGB(red: 2, green: 0, blue: 0)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.importReason, .invalidColourData)
        }
    }

    // MARK: - I. Missing physical authority

    func testMissingDecodedSourceFailsClosed() {
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: nil,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass")
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .missingPhysicalRaster)
        }
    }

    func testMissingLineageAndConfigurationFailClosed() throws {
        let authority = try makeAuthority(
            pixels: [GenerationEngine3PhysicalRGB(red: 1, green: 1, blue: 1)],
            width: 1,
            height: 1
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: authority,
                    runIdentity: nil,
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass")
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: authority,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: nil,
                    passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass")
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .missingConfiguration)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: authority,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: nil
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .missingLineage)
        }
    }

    func testMissingAndUnknownPalettePolicyFailClosed() throws {
        let authority = try makeAuthority(
            pixels: [GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 0)],
            width: 1,
            height: 1
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: authority,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass"),
                    palettePolicy: nil
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .missingPolicyIdentity)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                request: GenerationEngine3PhysicalPaletteRequest(
                    decodedSource: authority,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass"),
                    palettePolicy: GenerationEngine3PhysicalPalettePolicy(identifier: "ge3.physical-palette.unknown")
                )
            )
        ) { error in
            assertPaletteFailure(error, reason: .unsatisfiableConstraints)
        }
    }

    // MARK: - J. Lineage

    func testMaterialisedPalettePreservesSourceRasterConfigurationAndPolicyLineage() throws {
        let runIdentity = GenerationEngine3RunIdentity("run-physical-palette")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-physical-palette")
        let passIdentity = GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette")
        let sourceIdentity = GenerationEngine3SourceIdentity("source-physical-palette")
        let pixel = try GenerationEngine3PhysicalRGB(red: 0.2, green: 0.4, blue: 0.6)
        let authority = try makeAuthority(
            pixels: [pixel, pixel],
            width: 2,
            height: 1,
            sourceIdentity: sourceIdentity
        )

        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity
        )

        XCTAssertEqual(palette.policy, .physicalPaletteV1)
        XCTAssertEqual(palette.passIdentity, passIdentity)
        XCTAssertEqual(palette.runIdentity, runIdentity)
        XCTAssertEqual(palette.configurationIdentity, configurationIdentity)
        XCTAssertEqual(palette.rasterBinding.sourceIdentity, sourceIdentity)
        XCTAssertEqual(palette.rasterBinding.sourceIdentity, authority.sourceIdentity)
        XCTAssertEqual(palette.rasterBinding.interpretationPolicy, .physicalRasterV1)
        XCTAssertEqual(
            palette.rasterBinding.decoderImplementationIdentity,
            authority.decoderImplementationIdentity
        )
        XCTAssertEqual(
            palette.rasterBinding.sourceColourInterpretation,
            authority.sourceColourInterpretation
        )
        XCTAssertEqual(palette.rasterBinding.width, 2)
        XCTAssertEqual(palette.rasterBinding.height, 1)
        XCTAssertEqual(palette.rasterBinding.pixelCount, 2)
        XCTAssertEqual(
            palette.rasterBinding.encodedByteCount,
            authority.encodedSourceSnapshot.encodedByteCount
        )
        XCTAssertEqual(authority.raster.pixels, [pixel, pixel])
    }

    func testPaintNumbersAreExplicitAndStartAtOne() throws {
        XCTAssertEqual(GenerationEngine3PhysicalPalettePolicy.firstPaintNumber, 1)
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let palette = try materialize(pixels: [red, green], width: 2, height: 1)
        XCTAssertEqual(palette.colours.map(\.paintNumber), [1, 2])
        XCTAssertEqual(palette.colour(paintNumber: 1)?.rgb, green)
        XCTAssertEqual(palette.colour(paintNumber: 2)?.rgb, red)
        XCTAssertNil(palette.colour(paintNumber: 0))
        XCTAssertNil(palette.colour(paintNumber: 3))
        XCTAssertEqual(
            palette.colour(identity: palette.colours[0].identity)?.paintNumber,
            1
        )
    }

    func testIdentityLookupReturnsFirstColourAndNilForMissingIdentity() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let palette = try materialize(pixels: [red, green], width: 2, height: 1)
        let first = try XCTUnwrap(palette.colours.first)
        let second = try XCTUnwrap(palette.colours.dropFirst().first)

        XCTAssertEqual(palette.colour(identity: first.identity), first)
        XCTAssertEqual(palette.colour(identity: second.identity), second)
        XCTAssertNil(
            palette.colour(
                identity: GenerationEngine3PhysicalColourIdentity(
                    palettePolicyIdentifier: first.identity.palettePolicyIdentifier,
                    redBits: 0xDEADBEEF,
                    greenBits: 0,
                    blueBits: 0
                )
            )
        )
    }

    func testDuplicateIdentityLookupKeepsFirstColour() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let baseline = try materialize(pixels: [red], width: 1, height: 1)
        let first = try XCTUnwrap(baseline.colours.first)
        let duplicate = GenerationEngine3PhysicalPaletteColour(
            identity: first.identity,
            paintNumber: 99,
            rgb: green,
            sampleCount: 1
        )
        let palette = GenerationEngine3PhysicalPalette(
            policy: baseline.policy,
            passIdentity: baseline.passIdentity,
            runIdentity: baseline.runIdentity,
            configurationIdentity: baseline.configurationIdentity,
            rasterBinding: baseline.rasterBinding,
            colours: [first, duplicate]
        )

        let matched = try XCTUnwrap(palette.colour(identity: first.identity))
        XCTAssertEqual(matched, first)
        XCTAssertEqual(matched.paintNumber, first.paintNumber)
        XCTAssertEqual(matched.rgb, red)
        XCTAssertNotEqual(matched.paintNumber, 99)
        XCTAssertEqual(palette.colours.map(\.paintNumber), [first.paintNumber, 99])
    }

    func testPaletteEqualityAndHashIgnoreIdentityIndex() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let first = try materialize(pixels: [red], width: 1, height: 1)
        let second = GenerationEngine3PhysicalPalette(
            policy: first.policy,
            passIdentity: first.passIdentity,
            runIdentity: first.runIdentity,
            configurationIdentity: first.configurationIdentity,
            rasterBinding: first.rasterBinding,
            colours: first.colours
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.hashValue, second.hashValue)
        XCTAssertEqual(Set([first, second]).count, 1)
        XCTAssertEqual(first.colours, second.colours)
        XCTAssertEqual(first.colours.map(\.identity), second.colours.map(\.identity))
        XCTAssertEqual(first.colours.map(\.paintNumber), second.colours.map(\.paintNumber))
    }

    func testColourIdentityCodableRoundTripDoesNotDependOnLookupIndex() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let palette = try materialize(pixels: [red, green, red], width: 3, height: 1)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let encoded = try encoder.encode(palette.colours.map(\.identity))
        let decoded = try JSONDecoder().decode(
            [GenerationEngine3PhysicalColourIdentity].self,
            from: encoded
        )
        XCTAssertEqual(decoded, palette.colours.map(\.identity))
        XCTAssertEqual(
            decoded.map { palette.colour(identity: $0)?.paintNumber },
            palette.colours.map(\.paintNumber)
        )
        XCTAssertEqual(try encoder.encode(decoded), encoded)
    }

    // MARK: - Helpers

    private func distinctTieRaster() throws -> [GenerationEngine3PhysicalRGB] {
        let a = try GenerationEngine3PhysicalRGB(red: 0.25, green: 0, blue: 0)
        let b = try GenerationEngine3PhysicalRGB(red: 0.5, green: 0, blue: 0)
        return [b, a, b, a]
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-palette-default"
        ),
        runIdentity: GenerationEngine3RunIdentity = GenerationEngine3RunIdentity("run-physical-palette-default"),
        configurationIdentity: GenerationEngine3ConfigurationIdentity = GenerationEngine3ConfigurationIdentity(
            "config-physical-palette-default"
        ),
        passIdentity: GenerationEngine3PhysicalPalettePassIdentity = GenerationEngine3PhysicalPalettePassIdentity(
            "pass-physical-palette-default"
        )
    ) throws -> GenerationEngine3PhysicalPalette {
        let authority = try makeAuthority(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        return try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity
        )
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-palette-default"
        )
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let raster = try GenerationEngine3PhysicalRaster(
            width: width,
            height: height,
            pixels: pixels
        )
        let url = try Support.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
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
            decoderImplementationIdentity: "test-physical-palette-fixture",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: width,
                decodedHeight: height,
                decodedPixelCount: pixels.count,
                canonicalRasterBytes: pixels.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
    }

    private func assertPaletteFailure(
        _ error: Error,
        reason: GenerationEngine3PhysicalPaletteFailureReason,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let contract = error as? GenerationEngine3ContractError
        XCTAssertEqual(contract?.physicalPaletteReason, reason, file: file, line: line)
        XCTAssertEqual(contract?.kind, expectedKind(for: reason), file: file, line: line)
    }

    private func expectedKind(
        for reason: GenerationEngine3PhysicalPaletteFailureReason
    ) -> GenerationEngine3FailureKind {
        switch reason {
        case .missingPhysicalRaster, .missingLineage, .missingConfiguration, .missingPolicyIdentity:
            return .missingRequiredFacet
        case .invalidRasterValues, .unsatisfiableConstraints:
            return .contractUnmet
        }
    }
}
