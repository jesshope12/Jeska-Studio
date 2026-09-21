//
//  GenerationEngine3StudioRegionPerformanceDiagnosisTests.swift
//  Jeska StudioTests
//
//  S1.0E — DEBUG-only Region-stage diagnosis measurements.
//  Does not change Engine 3 behaviour. Does not run the 89-minute real artwork
//  Region materialization.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StudioRegionPerformanceDiagnosisTests: XCTestCase {
    func testFiveByFiveStudioRegionProbeSnapshot() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let started = CFAbsoluteTimeGetCurrent()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-s10e-region-diagnosis",
            artworkTitle: "S1.0E Region Diagnosis 5x5"
        )
        let totalMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())

        #if DEBUG
        let snapshot = GenerationEngine3PhysicalRegionProbe.snapshot()
        fputs("[S1.0E] 5x5 studio regions\n", stderr)
        fputs("totalStudioGenerationMs=\(totalMilliseconds)\n", stderr)
        fputs("physicalColourCount=\(result.physicalColourCount)\n", stderr)
        fputs("physicalRegionCount=\(result.physicalRegionCount)\n", stderr)
        fputs("\(snapshot)\n", stderr)
        fflush(stderr)
        #endif

        XCTAssertEqual(result.physicalColourCount, 5)
        XCTAssertEqual(result.physicalRegionCount, 6)
    }

    func testSyntheticRegionScalingIsolatesPaletteLookup() throws {
        let unique64 = try measureCase(name: "unique-64", pixels: uniqueColours(width: 64, height: 64))
        let unique96 = try measureCase(name: "unique-96", pixels: uniqueColours(width: 96, height: 96))
        let checker96 = try measureCase(
            name: "checker-96",
            pixels: checkerboard(width: 96, height: 96)
        )
        let solid256 = try measureCase(
            name: "solid-256",
            pixels: solid(width: 256, height: 256)
        )

        XCTAssertEqual(unique64.paletteSize, 64 * 64)
        XCTAssertEqual(unique64.regionCount, 64 * 64)
        XCTAssertEqual(unique96.paletteSize, 96 * 96)
        XCTAssertEqual(unique96.regionCount, 96 * 96)
        XCTAssertEqual(checker96.paletteSize, 2)
        XCTAssertEqual(checker96.regionCount, 96 * 96)
        XCTAssertEqual(solid256.paletteSize, 1)
        XCTAssertEqual(solid256.regionCount, 1)

        // S1.0F indexed `colour(identity:)`. Cardinality must stay identical;
        // lookup must no longer grow as regions × palette size.
        XCTAssertLessThan(
            unique64.paletteLookupSeconds,
            0.25,
            "Indexed unique-64 palette lookup must not remain at the pre-S1.0F 832ms O(R×P) cost."
        )
        XCTAssertLessThan(
            unique96.paletteLookupSeconds,
            0.50,
            "Indexed unique-96 palette lookup must not remain at the pre-S1.0F 4176ms O(R×P) cost."
        )
        XCTAssertLessThan(
            unique96.paletteLookupSeconds,
            max(checker96.paletteLookupSeconds * 20, 0.05),
            "Same region count must not pay unique-colour O(regions × palette) cost after indexing."
        )
        XCTAssertLessThan(
            solid256.paletteLookupSeconds,
            0.05,
            "A large solid raster with one region must not spend Region time in palette lookup."
        )
    }

    func testRealArtworkPaletteCardinalityWithoutRegionMaterialize() throws {
        let candidates = [
            ProcessInfo.processInfo.environment["S10E_ARTWORK_PATH"],
            "/tmp/jeska-s10e/real-artwork.png",
            NSHomeDirectory()
                + "/Library/Application Support/Jeska Studio/Artworks/D3ACC018-0D13-4A73-BC03-99D8FC87784D.artwork/assets/original.png",
        ]
        let path = candidates.compactMap { $0 }.first {
            FileManager.default.fileExists(atPath: $0)
        } ?? ""
        try XCTSkipUnless(
            FileManager.default.fileExists(atPath: path),
            "Real Studio artwork PNG is not present on this machine."
        )

        let fileURL = URL(fileURLWithPath: path)
        let decodeStarted = CFAbsoluteTimeGetCurrent()
        let decoded = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: fileURL,
            sourceIdentityToken: "s10e-real-artwork"
        )
        let decodeMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - decodeStarted) * 1000).rounded())

        let paletteStarted = CFAbsoluteTimeGetCurrent()
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: decoded,
            runIdentity: GenerationEngine3RunIdentity("run-s10e-real"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10e-real"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10e-real-palette")
        )
        let paletteMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - paletteStarted) * 1000).rounded())

        let rareCount = min(80, palette.colourCount)
        let rareIdentities = palette.colours.suffix(rareCount).map(\.identity)
        let lookupStarted = CFAbsoluteTimeGetCurrent()
        var found = 0
        for identity in rareIdentities {
            if palette.colour(identity: identity) != nil {
                found += 1
            }
        }
        let rareLookupMilliseconds = (CFAbsoluteTimeGetCurrent() - lookupStarted) * 1000
        let millisecondsPerRareLookup = rareLookupMilliseconds / Double(max(rareCount, 1))
        let estimatedSingletonLookups = 812_827.0
        let estimatedSingletonMinutes = (millisecondsPerRareLookup * estimatedSingletonLookups) / 60_000

        fputs("[S1.0E] real artwork palette-only\n", stderr)
        fputs("path=\(path)\n", stderr)
        fputs("width=\(decoded.raster.width) height=\(decoded.raster.height) pixels=\(decoded.raster.pixelCount)\n", stderr)
        fputs("decodeMs=\(decodeMilliseconds) paletteMs=\(paletteMilliseconds) paletteSize=\(palette.colourCount)\n", stderr)
        fputs("rareLookups=\(found)/\(rareCount) rareLookupMs=\(Int(rareLookupMilliseconds.rounded())) msPerRareLookup=\(String(format: "%.3f", millisecondsPerRareLookup))\n", stderr)
        fputs("estimatedSingletonPaletteLookupMinutes=\(String(format: "%.1f", estimatedSingletonMinutes))\n", stderr)
        fflush(stderr)

        XCTAssertEqual(decoded.raster.width, 1448)
        XCTAssertEqual(decoded.raster.height, 1086)
        XCTAssertEqual(decoded.raster.pixelCount, 1_572_528)
        XCTAssertEqual(found, rareCount)
        XCTAssertGreaterThan(palette.colourCount, 10_000)
    }

    // MARK: - Helpers

    private struct MeasuredCase {
        let paletteSize: Int
        let regionCount: Int
        let paletteLookupSeconds: CFAbsoluteTime
    }

    private func measureCase(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> MeasuredCase {
        let authority = try makeAuthority(
            pixels: pixels.rgb,
            width: pixels.width,
            height: pixels.height,
            token: name
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-s10e-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10e-\(name)"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10e-palette-\(name)")
        )
        let started = CFAbsoluteTimeGetCurrent()
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-s10e-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10e-\(name)"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10e-region-\(name)")
        )
        let milliseconds = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())
        #if DEBUG
        let snapshot = GenerationEngine3PhysicalRegionProbe.snapshot()
        fputs("[S1.0E] \(name) regionsMs=\(milliseconds) paletteSize=\(palette.colourCount) regionCount=\(regions.regions.regionCount)\n", stderr)
        fputs("\(snapshot)\n", stderr)
        fflush(stderr)
        return MeasuredCase(
            paletteSize: palette.colourCount,
            regionCount: regions.regions.regionCount,
            paletteLookupSeconds: GenerationEngine3PhysicalRegionProbe.lastPaletteLookupSeconds
        )
        #else
        return MeasuredCase(
            paletteSize: palette.colourCount,
            regionCount: regions.regions.regionCount,
            paletteLookupSeconds: CFAbsoluteTimeGetCurrent() - started
        )
        #endif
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

    private func solid(
        width: Int,
        height: Int
    ) throws -> (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB]) {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        return (width, height, Array(repeating: red, count: width * height))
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
        let sourceIdentity = GenerationEngine3SourceIdentity("source-s10e-\(token)")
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
            decoderImplementationIdentity: "test-s10e-region-diagnosis",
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
}
