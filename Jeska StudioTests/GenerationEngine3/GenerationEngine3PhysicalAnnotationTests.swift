//
//  GenerationEngine3PhysicalAnnotationTests.swift
//  Jeska StudioTests
//
//  Focused physical numeric-annotation suite.
//  Annotations are derived from E3.66 physical regions and E3.67 physical
//  geometry only — not semantic Annotation & Label Planning, RegionLabelMap,
//  legacy placement, preview labels, or export coordinates.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalAnnotationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Simple rectangle

    func testSimpleRectanglePlacesDeterministicInteriorLabel() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [red, red, red, red],
            width: 2,
            height: 2
        )

        XCTAssertEqual(annotations.annotationCount, 1)
        let annotation = try XCTUnwrap(annotations.annotations.first)
        let region = try XCTUnwrap(regions.regions.first)
        XCTAssertEqual(annotation.regionIdentity, region.identity)
        XCTAssertEqual(annotation.regionLabel, region.label)
        XCTAssertEqual(annotation.paintNumber, region.paintNumber)
        XCTAssertEqual(annotation.paintNumber, 1)
        XCTAssertEqual(annotation.position.x, 1.5)
        XCTAssertEqual(annotation.position.y, 1.5)
        XCTAssertEqual(annotation.placementMethod, .roundedCentroid)
        XCTAssertEqual(annotation.validity, .validated)
        XCTAssertEqual(
            annotation.identity.annotationPolicyIdentifier,
            GenerationEngine3PhysicalAnnotationPolicy.physicalAnnotationV1.identifier
        )
        XCTAssertTrue(try isInside(annotation, regions: regions))
    }

    // MARK: - B. Concave region / bounding-box centre outside

    func testConcaveRegionLabelStaysInsideMembershipWhenBoundingBoxCentreIsOutside() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [
                red, red, red,
                red, blue, blue,
                red, blue, blue
            ],
            width: 3,
            height: 3
        )

        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        XCTAssertEqual(redRegion.pixelCount, 5)
        XCTAssertTrue(redRegion.bounds.contains(x: 1, y: 1))
        XCTAssertNotEqual(try regions.labelMap.label(x: 1, y: 1), redRegion.label)

        let annotation = try XCTUnwrap(annotations.annotation(regionIdentity: redRegion.identity))
        XCTAssertTrue(try isInside(annotation, regions: regions))
        XCTAssertEqual(annotation.position.x, 1.5)
        XCTAssertEqual(annotation.position.y, 0.5)
        XCTAssertEqual(annotation.placementMethod, .nearestOwnedPixel)
        let concavePixel = try containingPixel(annotation)
        XCTAssertFalse(concavePixel.x == 1 && concavePixel.y == 1)
    }

    // MARK: - C. Centroid-outside fallback

    func testCentroidOutsideConcaveRegionUsesDeterministicFallback() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [
                red, blue, red,
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 3
        )

        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        XCTAssertEqual(redRegion.centroid.x, 1.0)
        XCTAssertEqual(redRegion.centroid.y, 8.0 / 7.0, accuracy: 1e-12)
        XCTAssertNotEqual(try regions.labelMap.label(x: 1, y: 1), redRegion.label)

        let annotation = try XCTUnwrap(annotations.annotation(regionIdentity: redRegion.identity))
        XCTAssertEqual(annotation.placementMethod, .nearestOwnedPixel)
        XCTAssertEqual(annotation.position.x, 1.5)
        XCTAssertEqual(annotation.position.y, 2.5)
        XCTAssertTrue(try isInside(annotation, regions: regions))
        let fallbackPixel = try containingPixel(annotation)
        XCTAssertEqual(fallbackPixel.x, 1)
        XCTAssertEqual(fallbackPixel.y, 2)
    }

    // MARK: - D. Hole

    func testHoleIsNeverChosenForTheEnclosingRegion() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, geometries) = try materializeReturningAll(
            pixels: [
                red, red, red,
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 3
        )

        let outer = try XCTUnwrap(regions.region(x: 0, y: 0))
        let hole = try XCTUnwrap(regions.region(x: 1, y: 1))
        XCTAssertEqual(outer.pixelCount, 8)
        XCTAssertEqual(hole.pixelCount, 1)
        XCTAssertEqual(try XCTUnwrap(geometries.geometry(regionIdentity: outer.identity)).holeContours.count, 1)

        let outerAnnotation = try XCTUnwrap(annotations.annotation(regionIdentity: outer.identity))
        let outerPixel = try containingPixel(outerAnnotation)
        XCTAssertFalse(outerPixel.x == 1 && outerPixel.y == 1)
        XCTAssertTrue(try isInside(outerAnnotation, regions: regions))
        XCTAssertEqual(try regions.labelMap.label(x: 1, y: 1), hole.label)

        let holeAnnotation = try XCTUnwrap(annotations.annotation(regionIdentity: hole.identity))
        XCTAssertEqual(holeAnnotation.position.x, 1.5)
        XCTAssertEqual(holeAnnotation.position.y, 1.5)
        let holePixel = try containingPixel(holeAnnotation)
        XCTAssertEqual(holePixel.x, 1)
        XCTAssertEqual(holePixel.y, 1)
    }

    // MARK: - E. Multiple regions

    func testEachRegionReceivesExactlyOneAnnotation() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [red, red, green, blue, blue],
            width: 5,
            height: 1
        )

        XCTAssertEqual(annotations.annotationCount, regions.regionCount)
        XCTAssertEqual(annotations.annotationCount, 3)
        for (index, region) in regions.regions.enumerated() {
            let annotation = annotations.annotations[index]
            XCTAssertEqual(annotation.regionIdentity, region.identity)
            XCTAssertEqual(annotation.regionLabel, region.label)
            XCTAssertTrue(try isInside(annotation, regions: regions))
        }
        XCTAssertNotEqual(
            annotations.annotations[0].regionIdentity,
            annotations.annotations[1].regionIdentity
        )
    }

    // MARK: - F. Paint number binding

    func testAnnotationNumberEqualsAuthoritativePhysicalRegionPaintNumber() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [
                red, red, red,
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 3
        )

        XCTAssertEqual(regions.regionCount, 2)
        for region in regions.regions {
            let annotation = try XCTUnwrap(annotations.annotation(regionIdentity: region.identity))
            XCTAssertEqual(annotation.paintNumber, region.paintNumber)
            XCTAssertGreaterThanOrEqual(
                annotation.paintNumber,
                GenerationEngine3PhysicalPalettePolicy.firstPaintNumber
            )
        }
        let outer = try XCTUnwrap(regions.region(x: 0, y: 0))
        let hole = try XCTUnwrap(regions.region(x: 1, y: 1))
        XCTAssertEqual(outer.paintNumber, 1)
        XCTAssertEqual(hole.paintNumber, 2)
        XCTAssertEqual(
            try XCTUnwrap(annotations.annotation(regionIdentity: outer.identity)).paintNumber,
            1
        )
        XCTAssertEqual(
            try XCTUnwrap(annotations.annotation(regionIdentity: hole.identity)).paintNumber,
            2
        )
    }

    // MARK: - G. Tiny region

    func testOnePixelRegionReceivesDeterministicAnnotation() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [red],
            width: 1,
            height: 1
        )

        XCTAssertEqual(annotations.annotationCount, 1)
        let annotation = try XCTUnwrap(annotations.annotations.first)
        XCTAssertEqual(annotation.position.x, 0.5)
        XCTAssertEqual(annotation.position.y, 0.5)
        XCTAssertEqual(annotation.placementMethod, .roundedCentroid)
        XCTAssertEqual(try XCTUnwrap(regions.regions.first).pixelCount, 1)
        XCTAssertTrue(try isInside(annotation, regions: regions))
    }

    // MARK: - H. Thin regions

    func testThinHorizontalRegionPlacesDeterministicAnnotation() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [red, red, red, blue],
            width: 4,
            height: 1
        )

        let redRegion = try XCTUnwrap(regions.region(x: 0, y: 0))
        let annotation = try XCTUnwrap(annotations.annotation(regionIdentity: redRegion.identity))
        XCTAssertEqual(annotation.position.x, 1.5)
        XCTAssertEqual(annotation.position.y, 0.5)
        XCTAssertTrue(try isInside(annotation, regions: regions))
        XCTAssertEqual(try containingPixel(annotation).y, 0)
    }

    func testThinVerticalRegionPlacesDeterministicAnnotation() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (annotations, regions, _) = try materializeReturningAll(
            pixels: [red, red, red, red],
            width: 1,
            height: 4
        )

        let annotation = try XCTUnwrap(annotations.annotations.first)
        XCTAssertEqual(annotation.position.x, 0.5)
        XCTAssertEqual(annotation.position.y, 2.5)
        XCTAssertTrue(try isInside(annotation, regions: regions))
        XCTAssertEqual(try containingPixel(annotation).x, 0)
    }

    // MARK: - I / N. Determinism

    func testRepeatedMaterializationIsBitIdenticalAndHasNoRandomBehaviour() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let pixels = [
            red, blue, red,
            red, blue, red,
            red, red, red
        ]
        let first = try materialize(pixels: pixels, width: 3, height: 3)
        let second = try materialize(pixels: pixels, width: 3, height: 3)

        XCTAssertEqual(first, second)
        XCTAssertEqual(
            first.annotations.map(\.identity),
            second.annotations.map(\.identity)
        )
        XCTAssertEqual(
            first.annotations.map(\.paintNumber),
            second.annotations.map(\.paintNumber)
        )
        XCTAssertEqual(
            first.annotations.map(\.position),
            second.annotations.map(\.position)
        )
        XCTAssertEqual(
            first.annotations.map(\.regionIdentity),
            second.annotations.map(\.regionIdentity)
        )
    }

    // MARK: - J. Region binding

    func testAnnotationIdentityIsBoundToThePhysicalRegion() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let (annotations, regions, geometries) = try materializeReturningAll(
            pixels: [red, blue],
            width: 2,
            height: 1
        )

        XCTAssertEqual(annotations.policy, .physicalAnnotationV1)
        for (index, region) in regions.regions.enumerated() {
            let annotation = annotations.annotations[index]
            XCTAssertEqual(annotation.regionIdentity, region.identity)
            XCTAssertEqual(annotation.identity.regionIdentity, region.identity)
            XCTAssertEqual(
                annotation.geometryIdentity,
                try XCTUnwrap(geometries.geometry(regionIdentity: region.identity)).identity
            )
            XCTAssertEqual(annotation.lineage.regionPassIdentity, regions.passIdentity)
            XCTAssertEqual(annotation.lineage.geometryPassIdentity, geometries.passIdentity)
        }
    }

    // MARK: - K. Geometry / membership disagreement

    func testGeometryMembershipDisagreementFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (annotations, regions, geometries) = try materializeReturningAll(
            pixels: [red, red, red, red],
            width: 2,
            height: 2
        )
        _ = annotations
        let source = try XCTUnwrap(geometries.geometries.first)
        let disjoint = GenerationEngine3PhysicalGeometry(
            identity: source.identity,
            regionIdentity: source.regionIdentity,
            regionLabel: source.regionLabel,
            contours: [
                GenerationEngine3PhysicalGeometryContour(
                    kind: .outer,
                    vertices: [
                        GenerationEngine3PhysicalGeometryVertex(x: 0, y: 0),
                        GenerationEngine3PhysicalGeometryVertex(x: 1, y: 0),
                        GenerationEngine3PhysicalGeometryVertex(x: 1, y: 1),
                        GenerationEngine3PhysicalGeometryVertex(x: 0, y: 1)
                    ]
                )
            ],
            bounds: source.bounds,
            rasterWidth: source.rasterWidth,
            rasterHeight: source.rasterHeight,
            lineage: source.lineage,
            validity: .validated
        )
        let mismatched = GenerationEngine3PhysicalGeometries(
            policy: geometries.policy,
            passIdentity: geometries.passIdentity,
            runIdentity: geometries.runIdentity,
            configurationIdentity: geometries.configurationIdentity,
            lineage: geometries.lineage,
            geometries: [disjoint]
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: regions,
                physicalGeometries: mismatched,
                runIdentity: regions.runIdentity,
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                    "pass-physical-annotation-default"
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .geometryMembershipDisagreement)
        }
    }

    // MARK: - L. Invalid / missing authority

    func testMissingPhysicalRegionsFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let geometries = try materializeReturningAll(pixels: [red], width: 1, height: 1).2
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: nil,
                    physicalGeometries: geometries,
                    runIdentity: GenerationEngine3RunIdentity("run"),
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass")
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingPhysicalRegions)
        }
    }

    func testMissingPhysicalGeometryFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let regions = try materializeReturningAll(pixels: [red], width: 1, height: 1).1
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: nil,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass")
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingPhysicalGeometry)
        }
    }

    func testMissingPaintNumberFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (_, regions, geometries) = try materializeReturningAll(
            pixels: [red],
            width: 1,
            height: 1
        )
        let source = try XCTUnwrap(regions.regions.first)
        let invalidRegion = GenerationEngine3PhysicalRegion(
            identity: source.identity,
            label: source.label,
            colourIdentity: source.colourIdentity,
            paintNumber: 0,
            pixelCount: source.pixelCount,
            bounds: source.bounds,
            centroid: source.centroid,
            spans: source.spans,
            rasterWidth: source.rasterWidth,
            rasterHeight: source.rasterHeight,
            lineage: source.lineage
        )
        let invalidRegions = GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: [invalidRegion],
            labelMap: regions.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: invalidRegions,
                physicalGeometries: geometries,
                runIdentity: regions.runIdentity,
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                    "pass-physical-annotation-default"
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingPaintNumber)
        }
    }

    func testInvalidMembershipFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let green = try GenerationEngine3PhysicalRGB(red: 0, green: 1, blue: 0)
        let (validAnnotations, validRegions, validGeometries) = try materializeReturningAll(
            pixels: [red, green],
            width: 2,
            height: 1
        )
        _ = validAnnotations
        let first = try XCTUnwrap(validRegions.regions.first)
        let second = try XCTUnwrap(validRegions.regions.last)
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
            policy: validRegions.policy,
            passIdentity: validRegions.passIdentity,
            runIdentity: validRegions.runIdentity,
            configurationIdentity: validRegions.configurationIdentity,
            lineage: validRegions.lineage,
            regions: [first, overlappingSecond],
            labelMap: validRegions.labelMap
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: invalid,
                physicalGeometries: validGeometries,
                runIdentity: validRegions.runIdentity,
                configurationIdentity: validRegions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                    "pass-physical-annotation-default"
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .invalidMembership)
        }
    }

    func testMissingLineageConfigurationPolicyAndPassFailClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (_, regions, geometries) = try materializeReturningAll(
            pixels: [red],
            width: 1,
            height: 1
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: geometries,
                    runIdentity: nil,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass")
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: geometries,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: nil,
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass")
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingConfiguration)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: geometries,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: nil
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: geometries,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(""),
                    annotationPolicy: .physicalAnnotationV1
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingLineage)
        }

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                request: GenerationEngine3PhysicalAnnotationRequest(
                    physicalRegions: regions,
                    physicalGeometries: geometries,
                    runIdentity: regions.runIdentity,
                    configurationIdentity: regions.configurationIdentity,
                    passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass"),
                    annotationPolicy: nil
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .missingPolicyIdentity)
        }
    }

    // MARK: - M. Lineage mismatch

    func testRegionGeometryLineageMismatchFailsClosed() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (_, regions, geometries) = try materializeReturningAll(
            pixels: [red],
            width: 1,
            height: 1
        )

        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: regions,
                physicalGeometries: geometries,
                runIdentity: GenerationEngine3RunIdentity("run-other"),
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                    "pass-physical-annotation-default"
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .lineageMismatch)
        }

        let mismatchedGeometry = GenerationEngine3PhysicalGeometries(
            policy: geometries.policy,
            passIdentity: geometries.passIdentity,
            runIdentity: GenerationEngine3RunIdentity("run-geometry-other"),
            configurationIdentity: geometries.configurationIdentity,
            lineage: geometries.lineage,
            geometries: geometries.geometries
        )
        XCTAssertThrowsError(
            try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
                from: regions,
                physicalGeometries: mismatchedGeometry,
                runIdentity: regions.runIdentity,
                configurationIdentity: regions.configurationIdentity,
                passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                    "pass-physical-annotation-default"
                )
            )
        ) { error in
            assertAnnotationFailure(error, reason: .lineageMismatch)
        }
    }

    // MARK: - Coordinate convention

    func testPixelCentreConventionIsExplicitAndNotTheCentroidOrCrackGrid() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let (annotations, regions, geometries) = try materializeReturningAll(
            pixels: [red],
            width: 1,
            height: 1
        )
        let annotation = try XCTUnwrap(annotations.annotations.first)
        let region = try XCTUnwrap(regions.regions.first)
        let geometry = try XCTUnwrap(geometries.geometries.first)

        XCTAssertEqual(
            GenerationEngine3PhysicalAnnotationPolicy.coordinateConvention,
            .pixelCentre
        )
        XCTAssertEqual(annotation.position.x, Double(0) + 0.5)
        XCTAssertEqual(annotation.position.y, Double(0) + 0.5)
        XCTAssertEqual(region.centroid.x, 0)
        XCTAssertEqual(region.centroid.y, 0)
        XCTAssertNotEqual(annotation.position.x, region.centroid.x)
        XCTAssertEqual(geometry.contours[0].vertices.first?.x, 0)
        XCTAssertEqual(geometry.contours[0].vertices.first?.y, 0)
    }

    // MARK: - Helpers

    private func isInside(
        _ annotation: GenerationEngine3PhysicalAnnotation,
        regions: GenerationEngine3PhysicalRegions
    ) throws -> Bool {
        let pixel = try containingPixel(annotation)
        return try regions.labelMap.label(x: pixel.x, y: pixel.y) == annotation.regionLabel
    }

    private func containingPixel(
        _ annotation: GenerationEngine3PhysicalAnnotation
    ) throws -> (x: Int, y: Int) {
        let x = annotation.position.x.rounded(.down)
        let y = annotation.position.y.rounded(.down)
        return (Int(x), Int(y))
    }

    private func materialize(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3PhysicalAnnotations {
        try materializeReturningAll(pixels: pixels, width: width, height: height).0
    }

    private func materializeReturningAll(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> (
        GenerationEngine3PhysicalAnnotations,
        GenerationEngine3PhysicalRegions,
        GenerationEngine3PhysicalGeometries
    ) {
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
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity(
                "pass-physical-geometry-for-annotation"
            )
        )
        let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity(
                "pass-physical-annotation-default"
            )
        )
        return (annotations, regions, geometries)
    }

    private func makeRegionsReturningAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity = GenerationEngine3SourceIdentity(
            "source-physical-annotation-default"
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
        let runIdentity = GenerationEngine3RunIdentity("run-physical-annotation-default")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity(
            "config-physical-annotation-default"
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity(
                "pass-physical-palette-for-annotation"
            )
        )
        let regions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity(
                "pass-physical-region-for-annotation"
            )
        )
        return (regions.regions, authority, palette)
    }

    private func makeAuthority(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int,
        sourceIdentity: GenerationEngine3SourceIdentity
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
            decoderImplementationIdentity: "test-physical-annotation-fixture",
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

    private func assertAnnotationFailure(
        _ error: Error,
        reason: GenerationEngine3PhysicalAnnotationFailureReason,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let contract = error as? GenerationEngine3ContractError
        XCTAssertEqual(contract?.physicalAnnotationReason, reason, file: file, line: line)
        XCTAssertEqual(contract?.kind, expectedKind(for: reason), file: file, line: line)
        XCTAssertEqual(contract?.domain, .labelPlanning, file: file, line: line)
    }

    private func expectedKind(
        for reason: GenerationEngine3PhysicalAnnotationFailureReason
    ) -> GenerationEngine3FailureKind {
        switch reason {
        case .missingPhysicalRegions,
             .missingPhysicalGeometry,
             .missingPaintNumber,
             .missingLineage,
             .missingConfiguration,
             .missingPolicyIdentity:
            return .missingRequiredFacet
        case .invalidMembership,
             .invalidGeometry,
             .invalidRasterValues,
             .lineageMismatch,
             .geometryMembershipDisagreement,
             .invalidPosition,
             .unsatisfiableConstraints:
            return .contractUnmet
        }
    }
}
