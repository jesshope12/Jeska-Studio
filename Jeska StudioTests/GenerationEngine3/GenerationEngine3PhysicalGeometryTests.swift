//
//  GenerationEngine3PhysicalGeometryTests.swift
//  Jeska StudioTests
//
//  Focused physical geometry authority suite.
//  Geometry is derived from E3.66 physical region membership only —
//  not semantic Geometry Refinement, legacy contours, lineart, or export.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalGeometryTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Rectangle

    func testSolidRectangleHasExactBoundaryAndDeterministicOrdering() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let geometries = try materialize(
            pixels: [red, red, red, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(geometries.geometryCount, 1)
        let geometry = try XCTUnwrap(geometries.geometries.first)
        XCTAssertEqual(geometry.contours.count, 1)
        XCTAssertEqual(geometry.outerContours.count, 1)
        XCTAssertTrue(geometry.holeContours.isEmpty)
        XCTAssertEqual(
            geometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(2, 0), v(2, 1),
                v(2, 2), v(1, 2), v(0, 2), v(0, 1)
            ]
        )
        XCTAssertEqual(geometry.contours[0].kind, .outer)
        XCTAssertEqual(geometry.bounds.minX, 0)
        XCTAssertEqual(geometry.bounds.minY, 0)
        XCTAssertEqual(geometry.bounds.maxX, 2)
        XCTAssertEqual(geometry.bounds.maxY, 2)
        XCTAssertEqual(geometry.contours[0].vertices.first, v(0, 0))
    }

    // MARK: - B. L-shape

    func testLShapedRegionHasConcaveContour() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let geometries = try materialize(
            pixels: [red, red, red, blue],
            width: 2,
            height: 2
        )

        let redGeometry = try XCTUnwrap(geometries.geometry(regionLabel: 1))
        XCTAssertEqual(redGeometry.outerContours.count, 1)
        XCTAssertTrue(redGeometry.holeContours.isEmpty)
        XCTAssertEqual(
            redGeometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(2, 0), v(2, 1),
                v(1, 1), v(1, 2), v(0, 2), v(0, 1)
            ]
        )
        XCTAssertTrue(redGeometry.contours[0].vertices.contains(v(1, 1)))
    }

    // MARK: - C. Hole

    func testRegionContainingAHoleKeepsExplicitInnerRing() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let pixels = [
            red, red, red,
            red, blue, red,
            red, red, red
        ]
        let (geometries, regions) = try materializeReturningRegions(
            pixels: pixels,
            width: 3,
            height: 3
        )

        XCTAssertEqual(regions.regionCount, 2)
        let outerRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        let holeRegion = try XCTUnwrap(regions.region(x: 1, y: 1))
        XCTAssertEqual(outerRegion.pixelCount, 8)
        XCTAssertEqual(holeRegion.pixelCount, 1)

        let outerGeometry = try XCTUnwrap(geometries.geometry(regionIdentity: outerRegion.identity))
        XCTAssertEqual(outerGeometry.outerContours.count, 1)
        XCTAssertEqual(outerGeometry.holeContours.count, 1)
        XCTAssertEqual(outerGeometry.contours[0].kind, .outer)
        XCTAssertEqual(outerGeometry.contours[1].kind, .hole)
        XCTAssertEqual(
            outerGeometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(2, 0), v(3, 0),
                v(3, 1), v(3, 2), v(3, 3), v(2, 3),
                v(1, 3), v(0, 3), v(0, 2), v(0, 1)
            ]
        )
        XCTAssertEqual(
            outerGeometry.contours[1].vertices,
            [v(1, 1), v(1, 2), v(2, 2), v(2, 1)]
        )

        let innerGeometry = try XCTUnwrap(geometries.geometry(regionIdentity: holeRegion.identity))
        XCTAssertEqual(innerGeometry.contours.count, 1)
        XCTAssertEqual(innerGeometry.contours[0].kind, .outer)
        XCTAssertEqual(
            innerGeometry.contours[0].vertices,
            [v(1, 1), v(2, 1), v(2, 2), v(1, 2)]
        )
    }

    // MARK: - D. Multiple regions

    func testEachGeometryBindsToTheCorrectPhysicalRegion() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (geometries, regions) = try materializeReturningRegions(
            pixels: [red, red, green, blue, blue],
            width: 5,
            height: 1
        )

        XCTAssertEqual(geometries.geometryCount, regions.regionCount)
        XCTAssertEqual(geometries.geometryCount, 3)
        for (index, region) in regions.regions.enumerated() {
            let geometry = geometries.geometries[index]
            XCTAssertEqual(geometry.regionIdentity, region.identity)
            XCTAssertEqual(geometry.regionLabel, region.label)
            XCTAssertEqual(geometry.identity.regionIdentity, region.identity)
            XCTAssertEqual(
                geometry.identity.geometryPolicyIdentifier,
                GenerationEngine3PhysicalGeometryPolicy.physicalGeometryV1.identifier
            )
        }
        XCTAssertNotEqual(
            geometries.geometries[0].regionIdentity,
            geometries.geometries[1].regionIdentity
        )
    }

    // MARK: - E. One-pixel region

    func testOnePixelRegionIsNotDiscarded() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let geometries = try materialize(pixels: [red], width: 1, height: 1)
        XCTAssertEqual(geometries.geometryCount, 1)
        let geometry = try XCTUnwrap(geometries.geometries.first)
        XCTAssertEqual(geometry.contours.count, 1)
        XCTAssertEqual(
            geometry.contours[0].vertices,
            [v(0, 0), v(1, 0), v(1, 1), v(0, 1)]
        )
        XCTAssertEqual(geometry.bounds.maxX, 1)
        XCTAssertEqual(geometry.bounds.maxY, 1)
    }

    // MARK: - F. Thin horizontal region

    func testThinHorizontalRegionHasDeterministicGeometry() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let geometries = try materialize(
            pixels: [red, red, red, blue],
            width: 4,
            height: 1
        )
        let redGeometry = try XCTUnwrap(geometries.geometry(regionLabel: 1))
        XCTAssertEqual(
            redGeometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(2, 0), v(3, 0),
                v(3, 1), v(2, 1), v(1, 1), v(0, 1)
            ]
        )
    }

    // MARK: - G. Thin vertical region

    func testThinVerticalRegionHasDeterministicGeometry() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let geometries = try materialize(
            pixels: [red, red, red, red],
            width: 1,
            height: 4
        )
        let redGeometry = try XCTUnwrap(geometries.geometries.first)
        XCTAssertEqual(
            redGeometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(1, 1), v(1, 2),
                v(1, 3), v(1, 4), v(0, 4), v(0, 3),
                v(0, 2), v(0, 1)
            ]
        )
    }

    // MARK: - H. Concave region

    func testConcaveRegionPreservesBayTopology() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let geometries = try materialize(
            pixels: [
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 2
        )
        let redGeometry = try XCTUnwrap(geometries.geometry(regionLabel: 1))
        XCTAssertEqual(redGeometry.outerContours.count, 1)
        XCTAssertTrue(redGeometry.holeContours.isEmpty)
        XCTAssertEqual(
            redGeometry.contours[0].vertices,
            [
                v(0, 0), v(1, 0), v(1, 1), v(2, 1),
                v(2, 0), v(3, 0), v(3, 1), v(3, 2),
                v(2, 2), v(1, 2), v(0, 2), v(0, 1)
            ]
        )
        XCTAssertTrue(redGeometry.contours[0].vertices.contains(v(1, 1)))
        XCTAssertTrue(redGeometry.contours[0].vertices.contains(v(2, 1)))
    }

    // MARK: - I. Four-way corner

    func testFourWayCornerProducesDeterministicSeparateSquares() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let (geometries, regions) = try materializeReturningRegions(
            pixels: [red, green, green, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(regions.regionCount, 4)
        XCTAssertEqual(geometries.geometryCount, 4)

        let topLeft = try XCTUnwrap(geometries.geometry(regionIdentity: try XCTUnwrap(regions.region(x: 0, y: 0)).identity))
        let bottomRight = try XCTUnwrap(geometries.geometry(regionIdentity: try XCTUnwrap(regions.region(x: 1, y: 1)).identity))
        XCTAssertNotEqual(topLeft.regionIdentity, bottomRight.regionIdentity)
        XCTAssertEqual(topLeft.contours[0].vertices, [v(0, 0), v(1, 0), v(1, 1), v(0, 1)])
        XCTAssertEqual(bottomRight.contours[0].vertices, [v(1, 1), v(2, 1), v(2, 2), v(1, 2)])
        XCTAssertTrue(topLeft.contours[0].vertices.contains(v(1, 1)))
        XCTAssertTrue(bottomRight.contours[0].vertices.contains(v(1, 1)))
    }

    func testConnectedSaddleUsesRightHandRuleDeterministically() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let pixels = [
            red, red, red,
            red, blue, red,
            blue, red, red
        ]
        let (geometries, regions) = try materializeReturningRegions(
            pixels: pixels,
            width: 3,
            height: 3
        )
        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        let redGeometry = try XCTUnwrap(geometries.geometry(regionIdentity: redRegion.identity))
        XCTAssertEqual(redRegion.pixelCount, 7)
        XCTAssertFalse(redGeometry.contours.isEmpty)
        XCTAssertEqual(redGeometry.contours[0].kind, .outer)
        XCTAssertEqual(redGeometry.contours[0].vertices.first, v(0, 0))
        let again = try materialize(pixels: pixels, width: 3, height: 3)
        XCTAssertEqual(
            again.geometries.map(\.contours),
            geometries.geometries.map(\.contours)
        )
    }

    // MARK: - J. Determinism

    func testRepeatedMaterialisationProducesIdenticalGeometry() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let pixels = [
            red, green, red,
            blue, red, green,
            red, blue, red
        ]
        let baseline = try materialize(pixels: pixels, width: 3, height: 3)
        for _ in 0..<8 {
            let again = try materialize(pixels: pixels, width: 3, height: 3)
            XCTAssertEqual(again.geometries.map(\.identity), baseline.geometries.map(\.identity))
            XCTAssertEqual(again.geometries.map(\.contours), baseline.geometries.map(\.contours))
            XCTAssertEqual(
                again.geometries.map { $0.contours.map(\.kind) },
                baseline.geometries.map { $0.contours.map(\.kind) }
            )
            XCTAssertEqual(
                again.geometries.map(\.holeContours.count),
                baseline.geometries.map(\.holeContours.count)
            )
        }
    }

    // MARK: - K. Region binding

    func testGeometryReferencesExactPhysicalRegionIdentity() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (geometries, regions) = try materializeReturningRegions(
            pixels: [red, blue, blue, red],
            width: 2,
            height: 2
        )
        for region in regions.regions {
            let geometry = try XCTUnwrap(geometries.geometry(regionIdentity: region.identity))
            XCTAssertEqual(geometry.regionIdentity, region.identity)
            XCTAssertEqual(geometry.identity.regionIdentity, region.identity)
            XCTAssertEqual(geometry.regionLabel, region.label)
        }
    }

    // MARK: - L. Bounds

    func testGeometryBoundsMatchPixelBoundaryExpansionOfRegionBounds() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (geometries, regions) = try materializeReturningRegions(
            pixels: [
                blue, red, red,
                blue, red, blue
            ],
            width: 3,
            height: 2
        )
        for region in regions.regions {
            let geometry = try XCTUnwrap(geometries.geometry(regionIdentity: region.identity))
            XCTAssertEqual(geometry.bounds.minX, region.bounds.minX)
            XCTAssertEqual(geometry.bounds.minY, region.bounds.minY)
            XCTAssertEqual(geometry.bounds.maxX, region.bounds.maxX + 1)
            XCTAssertEqual(geometry.bounds.maxY, region.bounds.maxY + 1)
            for vertex in geometry.contours.flatMap(\.vertices) {
                XCTAssertTrue(geometry.bounds.contains(vertex))
                XCTAssertGreaterThanOrEqual(vertex.x, 0)
                XCTAssertGreaterThanOrEqual(vertex.y, 0)
                XCTAssertLessThanOrEqual(vertex.x, 3)
                XCTAssertLessThanOrEqual(vertex.y, 2)
            }
        }
    }

    // MARK: - M. Invalid membership

    func testInvalidMembershipFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let valid = try makeRegions(pixels: [red, green], width: 2, height: 1)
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
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-default")
            )
        ) { error in
            assertGeometryFailure(error, reason: .invalidMembership)
        }
    }

    func testMissingPhysicalRegionsFailsClosed() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: nil,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass")
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingPhysicalRegions)
        }
    }

    func testMissingLineageConfigurationPolicyAndPassFailClosed() throws {
        let regions = try makeRegions(
            pixels: [GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)],
            width: 1,
            height: 1
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: nil,
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass")
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: GenerationEngine3RunIdentity("run-physical-geometry-default"),
                    configurationIdentity: nil,
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass")
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingConfiguration)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: nil
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity(""),
                    geometryPolicy: .physicalGeometryV1
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass"),
                    geometryPolicy: nil
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .missingPolicyIdentity)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                request: GenerationEngine3PhysicalGeometryRequest(
                    physicalRegions: regions,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass"),
                    geometryPolicy: GenerationEngine3PhysicalGeometryPolicy(identifier: "ge3.physical-geometry.unknown")
                )
            )
        ) { error in
            assertGeometryFailure(error, reason: .unsatisfiableConstraints)
        }
    }

    // MARK: - N. Lineage mismatch

    func testRegionRasterPaletteLineageMismatchIsRejected() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let (regions, _, _) = try makeRegionsReturningAuthority(
            pixels: [red, red],
            width: 2,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-geometry-a")
        )
        let otherAuthority = try makeAuthority(
            pixels: [green, green],
            width: 2,
            height: 1,
            sourceIdentity: GenerationEngine3SourceIdentity("source-geometry-b")
        )
        let mismatchedPalette = try makePalette(from: otherAuthority)

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: regions,
                decodedSource: otherAuthority,
                runIdentity: regions.runIdentity,
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-default")
            )
        ) { error in
            assertGeometryFailure(error, reason: .lineageMismatch)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: regions,
                physicalPalette: mismatchedPalette,
                runIdentity: regions.runIdentity,
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-default")
            )
        ) { error in
            assertGeometryFailure(error, reason: .lineageMismatch)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.materialize(
                from: regions,
                runIdentity: GenerationEngine3RunIdentity("run-other"),
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-default")
            )
        ) { error in
            assertGeometryFailure(error, reason: .lineageMismatch)
        }
    }

    // MARK: - O. Self-intersection

    func testInvalidSelfIntersectingGeometryIsRejected() throws {
        let valid = try materialize(
            pixels: [GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)],
            width: 1,
            height: 1
        )
        let source = try XCTUnwrap(valid.geometries.first)
        let sharedEdgeLeft = GenerationEngine3PhysicalGeometryContour(
            kind: .outer,
            vertices: [v(0, 0), v(1, 0), v(1, 1), v(0, 1)]
        )
        let sharedEdgeRight = GenerationEngine3PhysicalGeometryContour(
            kind: .outer,
            vertices: [v(1, 0), v(2, 0), v(2, 1), v(1, 1)]
        )
        let invalidGeometry = GenerationEngine3PhysicalGeometry(
            identity: source.identity,
            regionIdentity: source.regionIdentity,
            regionLabel: source.regionLabel,
            contours: [sharedEdgeLeft, sharedEdgeRight],
            bounds: GenerationEngine3PhysicalGeometryBounds(minX: 0, minY: 0, maxX: 2, maxY: 1),
            rasterWidth: 2,
            rasterHeight: 1,
            lineage: GenerationEngine3PhysicalGeometryLineage(
                sourceIdentity: source.lineage.sourceIdentity,
                rasterPolicy: source.lineage.rasterPolicy,
                palettePolicy: source.lineage.palettePolicy,
                palettePassIdentity: source.lineage.palettePassIdentity,
                regionPolicy: source.lineage.regionPolicy,
                regionPassIdentity: source.lineage.regionPassIdentity,
                decoderImplementationIdentity: source.lineage.decoderImplementationIdentity,
                sourceColourInterpretation: source.lineage.sourceColourInterpretation,
                width: 2,
                height: 1,
                pixelCount: 2,
                encodedByteCount: source.lineage.encodedByteCount
            ),
            validity: .validated
        )
        let invalid = GenerationEngine3PhysicalGeometries(
            policy: valid.policy,
            passIdentity: valid.passIdentity,
            runIdentity: valid.runIdentity,
            configurationIdentity: valid.configurationIdentity,
            lineage: invalidGeometry.lineage,
            geometries: [invalidGeometry]
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalGeometryMaterializer.validate(invalid)
        ) { error in
            assertGeometryFailure(error, reason: .selfIntersection)
        }
    }

    // MARK: - Helpers

    private func v(_ x: Int, _ y: Int) -> GenerationEngine3PhysicalGeometryVertex {
        GenerationEngine3PhysicalGeometryVertex(x: x, y: y)
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3PhysicalGeometries {
        try materializeReturningRegions(pixels: pixels, width: width, height: height).0
    }

    private func materializeReturningRegions(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> (GenerationEngine3PhysicalGeometries, GenerationEngine3PhysicalRegions) {
        let (regions, authority, palette) = try makeRegionsReturningAuthority(
            pixels: pixels,
            width: width,
            height: height
        )
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: regions,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-default")
        )
        return (geometries, regions)
    }

    private func makeRegions(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3PhysicalRegions {
        try makeRegionsReturningAuthority(pixels: pixels, width: width, height: height).0
    }

    private func makeRegionsReturningAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-geometry-default"
        )
    ) throws -> (
        GenerationEngine3PhysicalRegions,
        GenerationEngine3DecodedSourceAuthority,
        GenerationEngine3PhysicalPalette
    ) {
        let authority = try makeAuthority(
            pixels: pixels,
            width: width,
            height: height,
            sourceIdentity: sourceIdentity
        )
        let runIdentity = GenerationEngine3RunIdentity("run-physical-geometry-default")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity(
            "config-physical-geometry-default"
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-geometry")
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-for-geometry")
        )
        return (regions.regions, authority, palette)
    }

    private func makePalette(
        from authority: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3PhysicalPalette {
        try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-physical-geometry-default"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-physical-geometry-default"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-geometry")
        )
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-geometry-default"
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
            decoderImplementationIdentity: "test-physical-geometry-fixture",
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

    private func assertGeometryFailure(
        _ error: Error,
        reason: GenerationEngine3PhysicalGeometryFailureReason,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let contract = error as? GenerationEngine3ContractError
        XCTAssertEqual(contract?.physicalGeometryReason, reason, file: file, line: line)
        XCTAssertEqual(contract?.kind, expectedKind(for: reason), file: file, line: line)
        XCTAssertEqual(contract?.domain, .geometryRefinement, file: file, line: line)
    }

    private func expectedKind(
        for reason: GenerationEngine3PhysicalGeometryFailureReason
    ) -> GenerationEngine3FailureKind {
        switch reason {
        case .missingPhysicalRegions,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity:
            return .missingRequiredFacet
        case .invalidMembership,
             .invalidRasterValues,
             .lineageMismatch,
             .missingBoundary,
             .contradictoryTopology,
             .selfIntersection,
             .unsatisfiableConstraints:
            return .contractUnmet
        }
    }
}
