//
//  GenerationEngine3PhysicalPaletteLookupOptimisationTests.swift
//  Jeska StudioTests
//
//  S1.0F — indexed physical palette identity lookup. Does not change
//  palette generation, region construction, or physical output.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalPaletteLookupOptimisationTests: XCTestCase {
    func testFiveByFiveRegionMaterializationIsDeterministic() throws {
        let first = try materializeStudioFiveByFive()
        let second = try materializeStudioFiveByFive()

        XCTAssertEqual(first.palette.colourCount, 5)
        XCTAssertEqual(first.regions.regionCount, 6)
        XCTAssertEqual(first.palette.colours.map(\.identity.redBits), second.palette.colours.map(\.identity.redBits))
        XCTAssertEqual(first.palette.colours.map(\.identity.greenBits), second.palette.colours.map(\.identity.greenBits))
        XCTAssertEqual(first.palette.colours.map(\.identity.blueBits), second.palette.colours.map(\.identity.blueBits))
        XCTAssertEqual(first.palette.colours.map(\.paintNumber), second.palette.colours.map(\.paintNumber))
        XCTAssertEqual(regionFingerprint(first.regions), regionFingerprint(second.regions))
    }

    func testUniqueEightByEightRegionIdentitiesAreStable() throws {
        let pixels = try uniqueColours(width: 8, height: 8)
        let first = try materialize(pixels: pixels.rgb, width: 8, height: 8, token: "unique-8-a")
        let second = try materialize(pixels: pixels.rgb, width: 8, height: 8, token: "unique-8-b")

        XCTAssertEqual(first.palette.colourCount, 64)
        XCTAssertEqual(first.regions.regionCount, 64)
        XCTAssertEqual(regionFingerprint(first.regions), regionFingerprint(second.regions))
        for region in first.regions.regions {
            let colour = try XCTUnwrap(first.palette.colour(identity: region.colourIdentity))
            XCTAssertEqual(colour.paintNumber, region.paintNumber)
            XCTAssertEqual(colour.identity, region.colourIdentity)
        }
    }

    func testIndexedLookupNoLongerScalesAsRegionsTimesPalette() throws {
        let unique64 = try measureCase(name: "unique-64", pixels: uniqueColours(width: 64, height: 64))
        let unique96 = try measureCase(name: "unique-96", pixels: uniqueColours(width: 96, height: 96))
        let checker96 = try measureCase(
            name: "checker-96",
            pixels: checkerboard(width: 96, height: 96)
        )

        XCTAssertEqual(unique64.regionCount, unique64.paletteSize)
        XCTAssertEqual(unique96.regionCount, unique96.paletteSize)
        XCTAssertEqual(checker96.regionCount, 96 * 96)
        XCTAssertEqual(checker96.paletteSize, 2)
        XCTAssertEqual(regionFingerprint(unique64.regions), unique64.repeatFingerprint)
        XCTAssertEqual(regionFingerprint(unique96.regions), unique96.repeatFingerprint)
        XCTAssertEqual(regionFingerprint(checker96.regions), checker96.repeatFingerprint)

        #if DEBUG
        fputs(
            "[S1.0F] unique-64 lookup=\(formatMs(unique64.paletteLookupSeconds)) total=\(unique64.regionMilliseconds)ms\n",
            stderr
        )
        fputs(
            "[S1.0F] unique-96 lookup=\(formatMs(unique96.paletteLookupSeconds)) total=\(unique96.regionMilliseconds)ms\n",
            stderr
        )
        fputs(
            "[S1.0F] checker-96 lookup=\(formatMs(checker96.paletteLookupSeconds)) total=\(checker96.regionMilliseconds)ms\n",
            stderr
        )
        fflush(stderr)

        XCTAssertLessThan(
            unique64.paletteLookupSeconds,
            0.25,
            "Pre-S1.0F unique-64 palette.colour cost was 832ms."
        )
        XCTAssertLessThan(
            unique96.paletteLookupSeconds,
            0.50,
            "Pre-S1.0F unique-96 palette.colour cost was 4176ms."
        )
        XCTAssertLessThan(
            unique96.paletteLookupSeconds,
            max(checker96.paletteLookupSeconds * 20, 0.05),
            "Indexed lookup must not scale as regions × palette size."
        )
        #endif
    }

    // MARK: - Helpers

    private struct Materialized {
        let palette: GenerationEngine3PhysicalPalette
        let regions: GenerationEngine3PhysicalRegions
    }

    private struct MeasuredCase {
        let paletteSize: Int
        let regionCount: Int
        let regionMilliseconds: Int
        let paletteLookupSeconds: CFAbsoluteTime
        let regions: GenerationEngine3PhysicalRegions
        let repeatFingerprint: String
    }

    private func materializeStudioFiveByFive() throws -> Materialized {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        let decoded = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: fileURL,
            sourceIdentityToken: "s10f-five-by-five"
        )
        return try materialize(
            from: decoded,
            token: "five-by-five"
        )
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        token: String
    ) throws -> Materialized {
        try materialize(from: makeAuthority(pixels: pixels, width: width, height: height, token: token), token: token)
    }

    private func materialize(
        from decoded: GenerationEngine3DecodedSourceAuthority,
        token: String
    ) throws -> Materialized {
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: decoded,
            runIdentity: GenerationEngine3RunIdentity("run-s10f-\(token)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10f-\(token)"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10f-palette-\(token)")
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: decoded,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-s10f-\(token)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10f-\(token)"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10f-region-\(token)")
        )
        return Materialized(palette: palette, regions: regions.regions)
    }

    private func measureCase(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> MeasuredCase {
        let first = try materialize(
            pixels: pixels.rgb,
            width: pixels.width,
            height: pixels.height,
            token: "\(name)-a"
        )
        let started = CFAbsoluteTimeGetCurrent()
        let second = try materialize(
            pixels: pixels.rgb,
            width: pixels.width,
            height: pixels.height,
            token: "\(name)-b"
        )
        let milliseconds = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())
        #if DEBUG
        let lookup = GenerationEngine3PhysicalRegionProbe.lastPaletteLookupSeconds
        #else
        let lookup = 0 as CFAbsoluteTime
        #endif
        return MeasuredCase(
            paletteSize: first.palette.colourCount,
            regionCount: first.regions.regionCount,
            regionMilliseconds: milliseconds,
            paletteLookupSeconds: lookup,
            regions: first.regions,
            repeatFingerprint: regionFingerprint(second.regions)
        )
    }

    private func regionFingerprint(_ regions: GenerationEngine3PhysicalRegions) -> String {
        regions.regions.map { region in
            [
                "\(region.label)",
                "\(region.identity.seedPixelIndex)",
                "\(region.identity.colourIdentity.redBits)",
                "\(region.identity.colourIdentity.greenBits)",
                "\(region.identity.colourIdentity.blueBits)",
                "\(region.paintNumber)",
                "\(region.pixelCount)",
                "\(region.bounds.minX),\(region.bounds.minY),\(region.bounds.maxX),\(region.bounds.maxY)",
                region.spans.map { "\($0.y):\($0.xStart)-\($0.xEnd)" }.joined(separator: ","),
            ].joined(separator: "/")
        }.joined(separator: "|")
    }

    private func uniqueColours(
        width: Int,
        height: Int
    ) throws -> (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB]) {
        var pixels: [GenerationEngine3PhysicalRGB] = []
        pixels.reserveCapacity(width * height)
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                try pixels.append(
                    GenerationEngine3PhysicalRGB(
                        red: Float(index % 256) / 255,
                        green: Float((index / 256) % 256) / 255,
                        blue: Float((index / 65_536) % 256) / 255
                    )
                )
            }
        }
        return (width, height, pixels)
    }

    private func checkerboard(
        width: Int,
        height: Int
    ) throws -> (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB]) {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        var pixels: [GenerationEngine3PhysicalRGB] = []
        pixels.reserveCapacity(width * height)
        for y in 0..<height {
            for x in 0..<width {
                pixels.append((x + y).isMultiple(of: 2) ? red : blue)
            }
        }
        return (width, height, pixels)
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        token: String
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let raster = try GenerationEngine3PhysicalRaster(
            width: width,
            height: height,
            pixels: pixels
        )
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let sourceIdentity = GenerationEngine3SourceIdentity("source-s10f-\(token)")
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
            decoderImplementationIdentity: "test-s10f-palette-lookup",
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

    private func formatMs(_ seconds: CFAbsoluteTime) -> String {
        String(format: "%.0fms", seconds * 1000)
    }
}
