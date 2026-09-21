//
//  GenerationEngine3PhysicalRegionTests.swift
//  Jeska StudioTests
//
//  Focused physical region authority suite.
//  Synthetic physical-raster and physical-palette fixtures only —
//  not production-artwork measurements and not legacy segmentation fixtures.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalRegionTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Single-region raster

    func testSingleRegionRasterProducesExactlyOnePhysicalRegion() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let regions = try materialize(
            pixels: [red, red, red, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(regions.regionCount, 1)
        let region = try XCTUnwrap(regions.regions.first)
        XCTAssertEqual(region.paintNumber, 1)
        XCTAssertEqual(region.colourIdentity, regions.regions[0].colourIdentity)
        XCTAssertEqual(region.pixelCount, 4)
        XCTAssertEqual(region.bounds.minX, 0)
        XCTAssertEqual(region.bounds.minY, 0)
        XCTAssertEqual(region.bounds.maxX, 1)
        XCTAssertEqual(region.bounds.maxY, 1)
        XCTAssertEqual(region.centroid.sumX, 2)
        XCTAssertEqual(region.centroid.sumY, 2)
        XCTAssertEqual(region.centroid.pixelCount, 4)
        XCTAssertEqual(region.centroid.x, 0.5)
        XCTAssertEqual(region.centroid.y, 0.5)
        XCTAssertEqual(region.identity.seedPixelIndex, 0)
        XCTAssertEqual(region.label, 1)
        XCTAssertEqual(region.lineage.sourceIdentity, regions.lineage.sourceIdentity)
        XCTAssertEqual(region.lineage.rasterPolicy, .physicalRasterV1)
        XCTAssertEqual(region.lineage.palettePolicy, .physicalPaletteV1)
        XCTAssertEqual(regions.policy, .physicalRegionsV1)
        XCTAssertEqual(regions.runIdentity, GenerationEngine3RunIdentity("run-physical-region-default"))
        XCTAssertEqual(
            regions.configurationIdentity,
            GenerationEngine3ConfigurationIdentity("config-physical-region-default")
        )
        XCTAssertEqual(
            regions.passIdentity,
            GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-default")
        )
    }

    // MARK: - B. Multiple spatial regions

    func testSeparatedSpatialAreasProduceDistinctRegions() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        // 2×2 red block left, 2×2 blue block right, one-pixel gap of green.
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let pixels = [
            red, red, green, blue, blue,
            red, red, green, blue, blue
        ]
        let regions = try materialize(pixels: pixels, width: 5, height: 2)

        XCTAssertEqual(regions.regionCount, 3)
        let left = try XCTUnwrap(regions.region(x: 0, y: 0))
        let gap = try XCTUnwrap(regions.region(x: 2, y: 0))
        let right = try XCTUnwrap(regions.region(x: 3, y: 0))
        XCTAssertEqual(left.pixelCount, 4)
        XCTAssertEqual(gap.pixelCount, 2)
        XCTAssertEqual(right.pixelCount, 4)
        XCTAssertEqual(left.bounds.maxX, 1)
        XCTAssertEqual(right.bounds.minX, 3)
        XCTAssertNotEqual(left.identity, right.identity)
        XCTAssertNotEqual(left.identity, gap.identity)
    }

    // MARK: - C. Same colour, disconnected areas

    func testDisconnectedSameColourAreasAreSeparateOrthogonalRegions() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        // Two red pixels separated by green on one row: not globally grouped.
        let regions = try materialize(
            pixels: [red, green, red],
            width: 3,
            height: 1
        )

        XCTAssertEqual(regions.regionCount, 3)
        let left = try XCTUnwrap(regions.region(x: 0, y: 0))
        let middle = try XCTUnwrap(regions.region(x: 1, y: 0))
        let right = try XCTUnwrap(regions.region(x: 2, y: 0))
        XCTAssertEqual(left.paintNumber, right.paintNumber)
        XCTAssertEqual(left.colourIdentity, right.colourIdentity)
        XCTAssertNotEqual(left.identity, right.identity)
        XCTAssertEqual(left.pixelCount, 1)
        XCTAssertEqual(right.pixelCount, 1)
        XCTAssertEqual(middle.paintNumber, 2)
        XCTAssertEqual(left.identity.seedPixelIndex, 0)
        XCTAssertEqual(right.identity.seedPixelIndex, 2)
    }

    func testDiagonallyTouchingSameColourPixelsAreNotOneRegion() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        // Diagonal reds would merge under 8-connectivity and must not here.
        let regions = try materialize(
            pixels: [red, green, green, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(regions.regionCount, 4)
        let topLeft = try XCTUnwrap(regions.region(x: 0, y: 0))
        let bottomRight = try XCTUnwrap(regions.region(x: 1, y: 1))
        XCTAssertEqual(topLeft.colourIdentity, bottomRight.colourIdentity)
        XCTAssertNotEqual(topLeft.identity, bottomRight.identity)
        XCTAssertEqual(topLeft.pixelCount, 1)
        XCTAssertEqual(bottomRight.pixelCount, 1)
    }

    func testOrthogonalAdjacencyMergesSameColourPixels() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let regions = try materialize(
            pixels: [red, red, green, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(regions.regionCount, 2)
        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        XCTAssertEqual(redRegion.pixelCount, 3)
        XCTAssertEqual(try regions.region(x: 1, y: 0)?.identity, redRegion.identity)
        XCTAssertEqual(try regions.region(x: 1, y: 1)?.identity, redRegion.identity)
        XCTAssertNotEqual(try regions.region(x: 0, y: 1)?.identity, redRegion.identity)
    }

    // MARK: - D. Multiple palette colours

    func testEachRegionReferencesTheCorrectPhysicalPaletteColour() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (regions, palette) = try materializeReturningPalette(
            pixels: [red, red, green, blue],
            width: 2,
            height: 2
        )

        XCTAssertEqual(palette.colourCount, 3)
        XCTAssertEqual(regions.regionCount, 3)
        for region in regions.regions {
            let colour = try XCTUnwrap(palette.colour(identity: region.colourIdentity))
            XCTAssertEqual(colour.paintNumber, region.paintNumber)
            XCTAssertEqual(colour.identity, region.colourIdentity)
        }
        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        XCTAssertEqual(redRegion.paintNumber, palette.colour(identity: redRegion.colourIdentity)?.paintNumber)
        XCTAssertEqual(redRegion.pixelCount, 2)
    }

    // MARK: - E. Pixel ownership

    func testNoPixelIsOwnedTwice() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let regions = try materialize(
            pixels: [red, green, green, red, red, green],
            width: 3,
            height: 2
        )

        var owners: [GenerationEngine3PhysicalRegionIdentity?] = Array(
            repeating: nil,
            count: 6
        )
        for region in regions.regions {
            for span in region.spans {
                for x in span.xStart..<span.xEnd {
                    let index = span.y * 3 + x
                    XCTAssertNil(owners[index])
                    owners[index] = region.identity
                    XCTAssertEqual(try regions.labelMap.label(x: x, y: span.y), region.label)
                }
            }
        }
        XCTAssertEqual(owners.compactMap { $0 }.count, 6)
    }

    // MARK: - F. Pixel coverage

    func testEveryPixelIsAssignedWhenRasterIsFullyOpaque() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 0.2, green: 0.4, blue: 0.6)
        let green = try GenerationEngine3PhysicalRGB(red: 0.1, green: 0.1, blue: 0.1)
        let regions = try materialize(
            pixels: [red, green, red, green, red, green],
            width: 3,
            height: 2
        )

        for y in 0..<2 {
            for x in 0..<3 {
                let label = try regions.labelMap.label(x: x, y: y)
                XCTAssertGreaterThan(label, 0)
                XCTAssertNotNil(regions.region(label: label))
            }
        }
        let owned = regions.regions.reduce(UInt64(0)) { $0 + $1.pixelCount }
        XCTAssertEqual(owned, 6)
    }

    // MARK: - G. Bounding boxes

    func testBoundsMatchOwnedPixels() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let regions = try materialize(
            pixels: [
                blue, red, red,
                blue, red, blue
            ],
            width: 3,
            height: 2
        )

        let redRegion = try XCTUnwrap(regions.region(x: 1, y: 0))
        XCTAssertEqual(redRegion.bounds.minX, 1)
        XCTAssertEqual(redRegion.bounds.maxX, 2)
        XCTAssertEqual(redRegion.bounds.minY, 0)
        XCTAssertEqual(redRegion.bounds.maxY, 1)
        for span in redRegion.spans {
            for x in span.xStart..<span.xEnd {
                XCTAssertTrue(redRegion.bounds.contains(x: x, y: span.y))
            }
        }
    }

    // MARK: - H. Centroids

    func testCentroidIsMeanOfOwnedIntegerPixelCoordinates() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let regions = try materialize(
            pixels: [
                red, red, blue,
                red, blue, blue
            ],
            width: 3,
            height: 2
        )

        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        // Owned pixels: (0,0), (1,0), (0,1) → sumX=1, sumY=1, count=3
        XCTAssertEqual(redRegion.centroid.sumX, 1)
        XCTAssertEqual(redRegion.centroid.sumY, 1)
        XCTAssertEqual(redRegion.centroid.pixelCount, 3)
        XCTAssertEqual(redRegion.centroid.x, 1.0 / 3.0, accuracy: 0)
        XCTAssertEqual(redRegion.centroid.y, 1.0 / 3.0, accuracy: 0)

        let blueRegion = try XCTUnwrap(regions.region(x: 2, y: 0))
        // Owned pixels: (2,0), (1,1), (2,1) → sumX=5, sumY=2, count=3
        XCTAssertEqual(blueRegion.centroid.sumX, 5)
        XCTAssertEqual(blueRegion.centroid.sumY, 2)
        XCTAssertEqual(blueRegion.centroid.x, 5.0 / 3.0, accuracy: 0)
        XCTAssertEqual(blueRegion.centroid.y, 2.0 / 3.0, accuracy: 0)
    }

    func testCentroidDoesNotUseBoundingBoxCentre() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        // L-shape: bounding-box centre would be (0.5, 0.5); membership mean is (1/3, 1/3).
        let regions = try materialize(
            pixels: [red, red, red, blue],
            width: 2,
            height: 2
        )
        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        XCTAssertEqual(redRegion.bounds.maxX, 1)
        XCTAssertEqual(redRegion.bounds.maxY, 1)
        XCTAssertNotEqual(redRegion.centroid.x, 0.5)
        XCTAssertEqual(redRegion.centroid.sumX, 1)
        XCTAssertEqual(redRegion.centroid.sumY, 1)
    }

    // MARK: - I. Deterministic identities

    func testSameInputProducesIdenticalRegionIdentities() throws {
        let pixels = try checkerboard()
        let baseline = try materialize(pixels: pixels, width: 2, height: 2).regions.map(\.identity)
        for _ in 0..<8 {
            let again = try materialize(pixels: pixels, width: 2, height: 2)
            XCTAssertEqual(again.regions.map(\.identity), baseline)
        }
        XCTAssertEqual(Set(baseline).count, baseline.count)
    }

    // MARK: - J. Deterministic ordering

    func testRegionOrderIsStableAcrossRepeatedRuns() throws {
        let pixels = try checkerboard()
        let baseline = try materialize(pixels: pixels, width: 2, height: 2)
        for _ in 0..<8 {
            let again = try materialize(pixels: pixels, width: 2, height: 2)
            XCTAssertEqual(again.regions.map(\.identity), baseline.regions.map(\.identity))
            XCTAssertEqual(again.regions.map(\.label), baseline.regions.map(\.label))
            XCTAssertEqual(again.regions.map(\.bounds), baseline.regions.map(\.bounds))
        }
    }

    func testOrderingUsesMinYThenMinXThenPaintNumber() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        // Bottom-left green appears first in raster scan but later in spatial order
        // than top-right red (minY 0 beats minY 1).
        let regions = try materialize(
            pixels: [red, green, green, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(regions.regions.count, 4)
        XCTAssertEqual(regions.regions[0].bounds.minY, 0)
        XCTAssertEqual(regions.regions[0].bounds.minX, 0)
        XCTAssertEqual(regions.regions[1].bounds.minY, 0)
        XCTAssertEqual(regions.regions[1].bounds.minX, 1)
        XCTAssertEqual(regions.regions.map(\.label), [1, 2, 3, 4])
    }

    // MARK: - K. Invalid / missing physical authority

    func testMissingDecodedSourceFailsClosed() throws {
        let palette = try makePalette(
            pixels: [GenerationEngine3PhysicalRGB(red: 1, green: 1, blue: 1)],
            width: 1,
            height: 1
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: nil,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass")
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingPhysicalRaster)
        }
    }

    func testMissingPhysicalPaletteFailsClosed() throws {
        let authority = try makeAuthority(
            pixels: [GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 0)],
            width: 1,
            height: 1
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: nil,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass")
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingPhysicalPalette)
        }
    }

    func testMissingLineageConfigurationPolicyAndPassFailClosed() throws {
        let pixels = try [GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)]
        let authority = try makeAuthority(pixels: pixels, width: 1, height: 1)
        let palette = try makePalette(from: authority)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: nil,
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass")
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                    configurationIdentity: nil,
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass")
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingConfiguration)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                    passIdentity: nil
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity(""),
                    regionPolicy: .physicalRegionsV1
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingSemanticRegionAuthority)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass"),
                    regionPolicy: nil
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .missingPolicyIdentity)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                request: GenerationEngine3PhysicalRegionRequest(
                    decodedSource: authority,
                    physicalPalette: palette,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                    passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass"),
                    regionPolicy: GenerationEngine3PhysicalRegionPolicy(identifier: "ge3.physical-regions.unknown")
                )
            )
        ) { error in
            assertRegionFailure(error, reason: .unsatisfiableConstraints)
        }
    }

    // MARK: - L. Palette lineage mismatch

    func testRasterPaletteLineageMismatchIsRejected() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let rasterAuthority = try makeAuthority(
            pixels: [red, red],
            width: 2,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-regions-a")
        )
        let otherAuthority = try makeAuthority(
            pixels: [green, green],
            width: 2,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-regions-b")
        )
        let mismatchedPalette = try makePalette(from: otherAuthority)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                from: rasterAuthority,
                physicalPalette: mismatchedPalette,
                runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-default")
            )
        ) { error in
            assertRegionFailure(error, reason: .lineageMismatch)
        }
    }

    func testPaletteFromSameSizeDifferentColoursFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let redAuthority = try makeAuthority(
            pixels: [red],
            width: 1,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-same-size")
        )
        let blueAuthority = try makeAuthority(
            pixels: [blue],
            width: 1,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-same-size")
        )
        let bluePalette = try makePalette(from: blueAuthority)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalRegionMaterializer.materialize(
                from: redAuthority,
                physicalPalette: bluePalette,
                runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
                passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-default")
            )
        ) { error in
            assertRegionFailure(error, reason: .unassignedPixel)
        }
    }

    // MARK: - M. Duplicate ownership

    func testDuplicateOwnershipCannotSilentlyPassValidation() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let valid = try materialize(pixels: [red, green], width: 2, height: 1)
        let first = try XCTUnwrap(valid.regions.first)
        let second = try XCTUnwrap(valid.regions.last)

        let overlappingSecond = GenerationEngine3PhysicalRegion(
            identity: second.identity,
            label: second.label,
            colourIdentity: second.colourIdentity,
            paintNumber: second.paintNumber,
            pixelCount: first.pixelCount,
            bounds: first.bounds,
            centroid: first.centroid,
            spans: first.spans,
            rasterWidth: first.rasterWidth,
            rasterHeight: first.rasterHeight,
            lineage: first.lineage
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
            try GenerationEngine3PhysicalRegionMaterializer.validate(invalid)
        ) { error in
            assertRegionFailure(error, reason: .duplicateOwnership)
        }
    }

    // MARK: - Helpers

    private func checkerboard() throws -> [GenerationEngine3PhysicalRGB] {
        let a = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let b = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        return [a, b, b, a]
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-region-default"
        ),
        runIdentity: GenerationEngine3RunIdentity = GenerationEngine3RunIdentity("run-physical-region-default"),
        configurationIdentity: GenerationEngine3ConfigurationIdentity = GenerationEngine3ConfigurationIdentity(
            "config-physical-region-default"
        ),
        passIdentity: GenerationEngine3PhysicalRegionPassIdentity = GenerationEngine3PhysicalRegionPassIdentity(
            "pass-physical-region-default"
        )
    ) throws -> GenerationEngine3PhysicalRegions {
        try materializeReturningPalette(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity
        ).0
    }

    private func materializeReturningPalette(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-region-default"
        ),
        runIdentity: GenerationEngine3RunIdentity = GenerationEngine3RunIdentity("run-physical-region-default"),
        configurationIdentity: GenerationEngine3ConfigurationIdentity = GenerationEngine3ConfigurationIdentity(
            "config-physical-region-default"
        ),
        passIdentity: GenerationEngine3PhysicalRegionPassIdentity = GenerationEngine3PhysicalRegionPassIdentity(
            "pass-physical-region-default"
        )
    ) throws -> (GenerationEngine3PhysicalRegions, GenerationEngine3PhysicalPalette) {
        let authority = try makeAuthority(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-regions")
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity
        )
        return (regions.regions, palette)
    }

    private func makePalette(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-region-default"
        )
    ) throws -> GenerationEngine3PhysicalPalette {
        let authority = try makeAuthority(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        return try makePalette(from: authority)
    }

    private func makePalette(
        from authority: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3PhysicalPalette {
        try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-physical-region-default"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-region-default"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-regions")
        )
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-region-default"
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
            decoderImplementationIdentity: "test-physical-region-fixture",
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

    private func assertRegionFailure(
        _ error: Error,
        reason: GenerationEngine3PhysicalRegionFailureReason,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let contract = error as? GenerationEngine3ContractError
        XCTAssertEqual(contract?.physicalRegionReason, reason, file: file, line: line)
        XCTAssertEqual(contract?.kind, expectedKind(for: reason), file: file, line: line)
        XCTAssertEqual(contract?.domain, .regionConstruction, file: file, line: line)
    }

    private func expectedKind(
        for reason: GenerationEngine3PhysicalRegionFailureReason
    ) -> GenerationEngine3FailureKind {
        switch reason {
        case .missingPhysicalRaster,
             .missingPhysicalPalette,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity,
             .missingSemanticRegionAuthority:
            return .missingRequiredFacet
        case .invalidRasterValues,
             .lineageMismatch,
             .unassignedPixel,
             .duplicateOwnership,
             .unsatisfiableConstraints:
            return .contractUnmet
        }
    }
}
