//
//  GenerationEngine3StudioGeometryPerformanceDiagnosisTests.swift
//  Jeska StudioTests
//
//  S1.0G — DEBUG-only Geometry-stage diagnosis measurements.
//  Does not change Engine 3 behaviour. Does not alter production geometry
//  algorithms. Physical output is asserted unchanged on synthetic cases.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StudioGeometryPerformanceDiagnosisTests: XCTestCase {
    func testFiveByFiveStudioGeometryProbeSnapshot() throws {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let started = CFAbsoluteTimeGetCurrent()
        let result = try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: "studio-s10g-geometry-diagnosis",
            artworkTitle: "S1.0G Geometry Diagnosis 5x5"
        )
        let totalMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - started) * 1000).rounded())

        #if DEBUG
        let snapshot = GenerationEngine3PhysicalGeometryProbe.snapshot()
        fputs("[S1.0G] 5x5 studio geometry\n", stderr)
        fputs("totalStudioGenerationMs=\(totalMilliseconds)\n", stderr)
        fputs("physicalColourCount=\(result.physicalColourCount)\n", stderr)
        fputs("physicalRegionCount=\(result.physicalRegionCount)\n", stderr)
        fputs("\(snapshot)\n", stderr)
        fflush(stderr)
        #endif

        XCTAssertEqual(result.physicalColourCount, 5)
        XCTAssertEqual(result.physicalRegionCount, 6)
    }

    func testSyntheticGeometryOutputIsDeterministic() throws {
        let first = try materializeGeometry(name: "unique-8-a", pixels: uniqueColours(width: 8, height: 8))
        let second = try materializeGeometry(name: "unique-8-b", pixels: uniqueColours(width: 8, height: 8))

        XCTAssertEqual(first.geometries.geometryCount, 64)
        XCTAssertEqual(geometryChecksum(first.geometries), geometryChecksum(second.geometries))
        XCTAssertEqual(geometryFingerprint(first.geometries), geometryFingerprint(second.geometries))
    }

    func testSyntheticGeometryScalingIsolatesPerRegionCost() throws {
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

        XCTAssertEqual(unique64.regionCount, 64 * 64)
        XCTAssertEqual(unique64.geometryCount, unique64.regionCount)
        XCTAssertEqual(unique96.regionCount, 96 * 96)
        XCTAssertEqual(unique96.geometryCount, unique96.regionCount)
        XCTAssertEqual(checker96.regionCount, 96 * 96)
        XCTAssertEqual(checker96.paletteSize, 2)
        XCTAssertEqual(checker96.geometryCount, checker96.regionCount)
        XCTAssertEqual(solid256.regionCount, 1)
        XCTAssertEqual(solid256.geometryCount, 1)

        XCTAssertEqual(unique64.repeatChecksum, unique64.checksum)
        XCTAssertEqual(unique96.repeatChecksum, unique96.checksum)
        XCTAssertEqual(checker96.repeatChecksum, checker96.checksum)
        XCTAssertEqual(solid256.repeatChecksum, solid256.checksum)

        #if DEBUG
        emitMeasured("unique-64", unique64)
        emitMeasured("unique-96", unique96)
        emitMeasured("checker-96", checker96)
        emitMeasured("solid-256", solid256)

        let estimatedRealGeometryMs =
            unique96.geometryMilliseconds * (1_141_514.0 / Double(max(unique96.geometryCount, 1)))
        fputs(
            "[S1.0G] estimatedRealGeometryFromUnique96=\(String(format: "%.0f", estimatedRealGeometryMs))ms\n",
            stderr
        )
        fflush(stderr)

        XCTAssertGreaterThan(
            unique96.collectionValidateSeconds,
            unique64.collectionValidateSeconds,
            "Collection contour validation cost must grow with region count on all-singleton rasters."
        )
        XCTAssertLessThan(
            abs(unique96.geometryMilliseconds - checker96.geometryMilliseconds)
                / max(unique96.geometryMilliseconds, 1),
            0.75,
            "Same region count (unique vs checker 96) must not diverge as if palette size drove geometry cost."
        )
        #endif
    }

    func testRealArtworkGeometryDiagnosisIfPresent() throws {
        let candidates = [
            ProcessInfo.processInfo.environment["S10G_ARTWORK_PATH"],
            ProcessInfo.processInfo.environment["S10E_ARTWORK_PATH"],
            "/tmp/jeska-s10e/real-artwork.png",
            NSHomeDirectory()
                + "/Library/Containers/com.jeska.Jeska-Studio/Data/Library/Application Support/Jeska Studio/Artworks/D3ACC018-0D13-4A73-BC03-99D8FC87784D.artwork/assets/original.png",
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
        let decoded = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
            fileURL: fileURL,
            sourceIdentityToken: "s10g-real-artwork"
        )
        XCTAssertEqual(decoded.raster.width, 1448)
        XCTAssertEqual(decoded.raster.height, 1086)
        XCTAssertEqual(decoded.raster.pixelCount, 1_572_528)

        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: decoded,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-real"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-real"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10g-real-palette")
        )
        let regionStarted = CFAbsoluteTimeGetCurrent()
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: decoded,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-real"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-real"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10g-real-region")
        )
        let regions = validatedRegions.regions
        let regionMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - regionStarted) * 1000).rounded())

        let geometryStarted = CFAbsoluteTimeGetCurrent()
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: validatedRegions,
            decodedSource: decoded,
            physicalPalette: palette,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-real-geometry")
        )
        let geometryMilliseconds = Int(((CFAbsoluteTimeGetCurrent() - geometryStarted) * 1000).rounded())

        XCTAssertEqual(geometries.geometryCount, regions.regionCount)

        #if DEBUG
        fputs("[S1.0G] real artwork geometry\n", stderr)
        fputs("path=\(path)\n", stderr)
        fputs("width=\(decoded.raster.width) height=\(decoded.raster.height) pixels=\(decoded.raster.pixelCount)\n", stderr)
        fputs("paletteSize=\(palette.colourCount) regionCount=\(regions.regionCount) geometryCount=\(geometries.geometryCount)\n", stderr)
        fputs("regionsMs=\(regionMilliseconds) geometryMs=\(geometryMilliseconds)\n", stderr)
        fputs("checksum=\(geometryChecksum(geometries))\n", stderr)
        fputs("\(GenerationEngine3PhysicalGeometryProbe.snapshot())\n", stderr)
        fflush(stderr)
        #endif
    }

    /// Read-only determinism check for real-artwork Physical Region and
    /// Geometry materialization. Independently materializes the same source
    /// file under identical run and configuration identities twice — a fresh
    /// decode and a fresh materialization each time, nothing cached or
    /// reused between the two — and asserts full structural equality on the
    /// resulting collections. Reuses the same fixture discovery and skip
    /// condition as `testRealArtworkGeometryDiagnosisIfPresent`. Does not
    /// change Engine 3 behaviour, algorithms, thresholds, or validation.
    func testRealArtworkRegionAndGeometryAreDeterministicIfPresent() throws {
        let candidates = [
            ProcessInfo.processInfo.environment["S10G_ARTWORK_PATH"],
            ProcessInfo.processInfo.environment["S10E_ARTWORK_PATH"],
            "/tmp/jeska-s10e/real-artwork.png",
            NSHomeDirectory()
                + "/Library/Containers/com.jeska.Jeska-Studio/Data/Library/Application Support/Jeska Studio/Artworks/D3ACC018-0D13-4A73-BC03-99D8FC87784D.artwork/assets/original.png",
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
        let runIdentity = GenerationEngine3RunIdentity("run-s10g-determinism-real")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-s10g-determinism-real")

        func materializeOnce() throws -> (
            validatedRegions: GenerationEngine3ValidatedPhysicalRegions,
            geometries: GenerationEngine3PhysicalGeometries
        ) {
            let decoded = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(
                fileURL: fileURL,
                sourceIdentityToken: "s10g-determinism-real"
            )
            let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
                from: decoded,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10g-determinism-real-palette")
            )
            let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
                from: decoded,
                physicalPalette: palette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10g-determinism-real-region")
            )
            let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: validatedRegions,
                decodedSource: decoded,
                physicalPalette: palette,
                runIdentity: runIdentity,
                configurationIdentity: configurationIdentity,
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-determinism-real-geometry")
            )
            return (validatedRegions, geometries)
        }

        let first = try materializeOnce()
        let second = try materializeOnce()

        XCTAssertEqual(first.validatedRegions.regions.regionCount, second.validatedRegions.regions.regionCount)
        XCTAssertEqual(first.geometries.geometryCount, second.geometries.geometryCount)

        // Full structural equality, not a checksum: both collection types are
        // already Hashable/Equatable, so this compares every stored field
        // (identity, label, colour identity, paint number, pixel count,
        // bounds, centroid, spans, lineage for regions; contours and vertices
        // for geometries) rather than a hashed subset of them.
        XCTAssertEqual(
            first.validatedRegions,
            second.validatedRegions,
            "Physical region materialization must be deterministic for identical source, run, and configuration identities."
        )
        XCTAssertEqual(
            first.geometries,
            second.geometries,
            "Physical geometry materialization must be deterministic for identical source, run, and configuration identities."
        )
    }

    // MARK: - Helpers

    private struct MeasuredCase {
        let paletteSize: Int
        let regionCount: Int
        let geometryCount: Int
        let geometryMilliseconds: Double
        let checksum: UInt64
        let repeatChecksum: UInt64
        #if DEBUG
        let snapshot: String
        let constructionValidateSeconds: CFAbsoluteTime
        let collectionValidateSeconds: CFAbsoluteTime
        let traceSeconds: CFAbsoluteTime
        let scanSeconds: CFAbsoluteTime
        let selfIntersectionSeconds: CFAbsoluteTime
        #endif
    }

    private func measureCase(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> MeasuredCase {
        let first = try materializeGeometry(name: "\(name)-a", pixels: pixels)
        let prepared = try prepareRegions(name: "\(name)-b", pixels: pixels)
        let started = CFAbsoluteTimeGetCurrent()
        let secondGeometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: prepared.validatedRegions,
            decodedSource: prepared.authority,
            physicalPalette: prepared.palette,
            runIdentity: prepared.regions.runIdentity,
            configurationIdentity: prepared.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-geometry-\(name)-b")
        )
        let milliseconds = (CFAbsoluteTimeGetCurrent() - started) * 1000
        let second = MaterializedGeometry(
            paletteSize: prepared.palette.colourCount,
            regionCount: prepared.regions.regionCount,
            geometries: secondGeometries
        )
        #if DEBUG
        return MeasuredCase(
            paletteSize: first.paletteSize,
            regionCount: first.regionCount,
            geometryCount: second.geometries.geometryCount,
            geometryMilliseconds: milliseconds,
            checksum: geometryChecksum(first.geometries),
            repeatChecksum: geometryChecksum(second.geometries),
            snapshot: GenerationEngine3PhysicalGeometryProbe.snapshot(),
            constructionValidateSeconds: GenerationEngine3PhysicalGeometryProbe.lastConstructionValidateSeconds,
            collectionValidateSeconds: GenerationEngine3PhysicalGeometryProbe.lastCollectionValidateSeconds,
            traceSeconds: GenerationEngine3PhysicalGeometryProbe.lastTraceSeconds,
            scanSeconds: GenerationEngine3PhysicalGeometryProbe.lastScanExposedEdgesSeconds,
            selfIntersectionSeconds: GenerationEngine3PhysicalGeometryProbe.lastSelfIntersectionSeconds
        )
        #else
        return MeasuredCase(
            paletteSize: first.paletteSize,
            regionCount: first.regionCount,
            geometryCount: second.geometries.geometryCount,
            geometryMilliseconds: milliseconds,
            checksum: geometryChecksum(first.geometries),
            repeatChecksum: geometryChecksum(second.geometries)
        )
        #endif
    }

    private struct MaterializedGeometry {
        let paletteSize: Int
        let regionCount: Int
        let geometries: GenerationEngine3PhysicalGeometries
    }

    private struct PreparedRegions {
        let authority: GenerationEngine3DecodedSourceAuthority
        let palette: GenerationEngine3PhysicalPalette
        let validatedRegions: GenerationEngine3ValidatedPhysicalRegions
        var regions: GenerationEngine3PhysicalRegions { validatedRegions.regions }
    }

    private func materializeGeometry(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> MaterializedGeometry {
        let prepared = try prepareRegions(name: name, pixels: pixels)
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: prepared.validatedRegions,
            decodedSource: prepared.authority,
            physicalPalette: prepared.palette,
            runIdentity: prepared.regions.runIdentity,
            configurationIdentity: prepared.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-geometry-\(name)")
        )
        return MaterializedGeometry(
            paletteSize: prepared.palette.colourCount,
            regionCount: prepared.regions.regionCount,
            geometries: geometries
        )
    }

    private func prepareRegions(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> PreparedRegions {
        let authority = try makeAuthority(
            pixels: pixels.rgb,
            width: pixels.width,
            height: pixels.height,
            token: name
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-\(name)"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10g-palette-\(name)")
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-\(name)"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10g-region-\(name)")
        )
        return PreparedRegions(authority: authority, palette: palette, validatedRegions: regions)
    }

    #if DEBUG
    private func emitMeasured(_ name: String, _ measured: MeasuredCase) {
        fputs(
            "[S1.0G] \(name) geometryMs=\(String(format: "%.0f", measured.geometryMilliseconds)) paletteSize=\(measured.paletteSize) regionCount=\(measured.regionCount) geometryCount=\(measured.geometryCount)\n",
            stderr
        )
        fputs(
            "[S1.0G] \(name) constructionValidate=\(formatMs(measured.constructionValidateSeconds)) collectionValidate=\(formatMs(measured.collectionValidateSeconds)) trace=\(formatMs(measured.traceSeconds)) scan=\(formatMs(measured.scanSeconds)) selfIntersection=\(formatMs(measured.selfIntersectionSeconds))\n",
            stderr
        )
        fputs("[S1.0G] \(name) \(measured.snapshot)\n", stderr)
        fflush(stderr)
    }

    private func formatMs(_ seconds: CFAbsoluteTime) -> String {
        String(format: "%.0fms", seconds * 1000)
    }
    #endif

    private func geometryChecksum(
        _ geometries: GenerationEngine3PhysicalGeometries
    ) -> UInt64 {
        var hash: UInt64 = 2_166_136_261
        for geometry in geometries.geometries {
            hash = hash &* 16_777_619 &+ UInt64(geometry.regionLabel)
            hash = hash &* 16_777_619 &+ UInt64(geometry.contours.count)
            hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(geometry.bounds.minX))
            hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(geometry.bounds.minY))
            hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(geometry.bounds.maxX))
            hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(geometry.bounds.maxY))
            for contour in geometry.contours {
                hash = hash &* 16_777_619 &+ (contour.kind == .outer ? 1 : 2)
                for vertex in contour.vertices {
                    hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(vertex.x))
                    hash = hash &* 16_777_619 &+ UInt64(bitPattern: Int64(vertex.y))
                }
            }
        }
        return hash
    }

    private func geometryFingerprint(
        _ geometries: GenerationEngine3PhysicalGeometries
    ) -> String {
        geometries.geometries.map { geometry in
            let contours = geometry.contours.map { contour in
                let vertices = contour.vertices.map { "\($0.x),\($0.y)" }.joined(separator: " ")
                return "\(contour.kind.rawValue):\(vertices)"
            }.joined(separator: "|")
            return "\(geometry.regionLabel)/\(contours)"
        }.joined(separator: ";")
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
        let sourceIdentity = GenerationEngine3SourceIdentity("source-s10g-\(token)")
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
            decoderImplementationIdentity: "test-s10g-geometry-diagnosis",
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
