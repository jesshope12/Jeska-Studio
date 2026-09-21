//
//  GenerationEngine3PhysicalGeometryValidationOptimisationTests.swift
//  Jeska StudioTests
//
//  S1.0G — contour validation runs once; validated region collections are
//  not membership-revalidated. Does not change geometry semantics.
//

import CryptoKit
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalGeometryValidationOptimisationTests: XCTestCase {
    func testFiveByFiveStudioGeometryBytesRemainIdentical() throws {
        let first = try generateFiveByFive(token: "s10g-opt-a")
        let second = try generateFiveByFive(token: "s10g-opt-b")

        XCTAssertEqual(first.physicalColourCount, 5)
        XCTAssertEqual(first.physicalRegionCount, 6)
        XCTAssertEqual(first.physicalColourCount, second.physicalColourCount)
        XCTAssertEqual(first.physicalRegionCount, second.physicalRegionCount)
        XCTAssertEqual(first.packageContents.geometryData, second.packageContents.geometryData)
        XCTAssertEqual(first.packageContents.previewData, second.packageContents.previewData)
        XCTAssertEqual(first.packageContents.lineArtData, second.packageContents.lineArtData)
        XCTAssertEqual(
            first.packageContents.palette.colours.map(\.displayNumber),
            second.packageContents.palette.colours.map(\.displayNumber)
        )
        XCTAssertEqual(
            first.publicationExportContract.publication.publicationState,
            .publicationReady
        )
        XCTAssertTrue(first.publicationExportContract.isExportEligible)
        XCTAssertEqual(sha256(first.packageContents.geometryData), sha256(second.packageContents.geometryData))
    }

    func testValidatedRegionPathDoesNotRepeatMembershipValidation() throws {
        let unique8 = try uniqueColours(width: 8, height: 8)
        let prepared = try prepare(name: "unique-8-validated", pixels: unique8)
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: prepared.validatedRegions,
            decodedSource: prepared.authority,
            physicalPalette: prepared.palette,
            runIdentity: prepared.regions.runIdentity,
            configurationIdentity: prepared.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-opt-validated")
        )

        XCTAssertEqual(geometries.geometryCount, 64)
        XCTAssertEqual(geometries.geometryCount, prepared.regions.regionCount)

        #if DEBUG
        XCTAssertEqual(
            GenerationEngine3PhysicalGeometryProbe.lastConstructionValidateSeconds,
            0,
            "Construction must not re-run validateContours after S1.0G."
        )
        XCTAssertGreaterThan(
            GenerationEngine3PhysicalGeometryProbe.lastCollectionValidateSeconds,
            0,
            "Collection validate() remains the authoritative contour validation pass."
        )
        #endif
    }

    func testUnvalidatedInjectedRegionsStillFailClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let valid = try prepare(
            name: "invalid-membership",
            pixels: (width: 2, height: 1, rgb: [red, green])
        ).regions
        let first = try XCTUnwrap(valid.regions.first)
        let second = try XCTUnwrap(valid.regions.last)
        let overlappingSecond = GenerationEngine3PhysicalRegion(
            identity: second.identity,
            label: second.label,
            colourIdentity: second.colourIdentity,
            paintNumber: second.paintNumber,
            pixelCount: second.pixelCount,
            bounds: second.bounds,
            centroid: second.centroid,
            spans: first.spans,
            rasterWidth: second.rasterWidth,
            rasterHeight: second.rasterHeight,
            lineage: second.lineage
        )
        let invalid = GenerationEngine3PhysicalRegions(
            policy: valid.policy,
            passIdentity: valid.passIdentity,
            runIdentity: valid.runIdentity,
            configurationIdentity: valid.configurationIdentity,
            lineage: valid.lineage,
            regions: [first, overlappingSecond],
            labelMap: valid.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: invalid,
                runIdentity: valid.runIdentity,
                configurationIdentity: valid.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-opt-invalid")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.physicalGeometryReason, .invalidMembership)
        }
    }

    func testUniqueSixtyFourAndNinetySixRemainDeterministic() throws {
        let unique64 = try uniqueColours(width: 64, height: 64)
        let unique96 = try uniqueColours(width: 96, height: 96)
        let checker96 = try checkerboard(width: 96, height: 96)
        let solid256 = try solid(width: 256, height: 256)

        let first64 = try materializeGeometry(name: "opt-unique-64-a", pixels: unique64)
        let second64 = try materializeGeometry(name: "opt-unique-64-b", pixels: unique64)
        let first96 = try materializeGeometry(name: "opt-unique-96-a", pixels: unique96)
        let second96 = try materializeGeometry(name: "opt-unique-96-b", pixels: unique96)
        let firstChecker = try materializeGeometry(name: "opt-checker-96-a", pixels: checker96)
        let secondChecker = try materializeGeometry(name: "opt-checker-96-b", pixels: checker96)
        let firstSolid = try materializeGeometry(name: "opt-solid-256-a", pixels: solid256)
        let secondSolid = try materializeGeometry(name: "opt-solid-256-b", pixels: solid256)

        XCTAssertEqual(first64.geometryCount, 64 * 64)
        XCTAssertEqual(checksum(first64), checksum(second64))
        XCTAssertEqual(first96.geometryCount, 96 * 96)
        XCTAssertEqual(checksum(first96), checksum(second96))
        XCTAssertEqual(firstChecker.geometryCount, 96 * 96)
        XCTAssertEqual(checksum(firstChecker), checksum(secondChecker))
        XCTAssertEqual(firstSolid.geometryCount, 1)
        XCTAssertEqual(checksum(firstSolid), checksum(secondSolid))
    }

    // MARK: - Helpers

    private struct Prepared {
        let authority: GenerationEngine3DecodedSourceAuthority
        let palette: GenerationEngine3PhysicalPalette
        let validatedRegions: GenerationEngine3ValidatedPhysicalRegions
        var regions: GenerationEngine3PhysicalRegions { validatedRegions.regions }
    }

    private func generateFiveByFive(
        token: String
    ) throws -> GenerationEngine3StudioGenerationResult {
        let fileURL = try GenerationEngine3StudioTestFixtures.writeFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        return try GenerationEngine3StudioService().generate(
            sourceURL: fileURL,
            artworkIdentifier: token,
            artworkTitle: "S1.0G Geometry Optimisation 5x5"
        )
    }

    private func prepare(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> Prepared {
        let raster = try GenerationEngine3PhysicalRaster(
            width: pixels.width,
            height: pixels.height,
            pixels: pixels.rgb
        )
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let sourceIdentity = GenerationEngine3SourceIdentity("source-s10g-opt-\(name)")
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let encodedBytes = try Data(contentsOf: url)
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: sourceIdentity,
            sourceReference: reference,
            encodedBytes: encodedBytes,
            container: .png
        )
        let authority = try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: snapshot,
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "test-s10g-geometry-optimisation",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: pixels.width,
                decodedHeight: pixels.height,
                decodedPixelCount: pixels.rgb.count,
                canonicalRasterBytes: pixels.rgb.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-opt-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-opt-\(name)"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-s10g-opt-palette-\(name)")
        )
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-s10g-opt-\(name)"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-s10g-opt-\(name)"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-s10g-opt-region-\(name)")
        )
        return Prepared(authority: authority, palette: palette, validatedRegions: validatedRegions)
    }

    private func materializeGeometry(
        name: String,
        pixels: (width: Int, height: Int, rgb: [GenerationEngine3PhysicalRGB])
    ) throws -> GenerationEngine3PhysicalGeometries {
        let prepared = try prepare(name: name, pixels: pixels)
        return try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: prepared.validatedRegions,
            decodedSource: prepared.authority,
            physicalPalette: prepared.palette,
            runIdentity: prepared.regions.runIdentity,
            configurationIdentity: prepared.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-s10g-opt-geometry-\(name)")
        )
    }

    private func checksum(_ geometries: GenerationEngine3PhysicalGeometries) -> UInt64 {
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

    private func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
