//
//  GenerationEngine3PhysicalQualityValidationTests.swift
//  Jeska StudioTests
//
//  Focused physical quality validation suite (E3.69).
//  Observes the complete physical chain. Does not generate, repair, publish,
//  or promote legacy artwork output into authority.
//

import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalQualityValidationTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    // MARK: - A. Fully valid complete artwork

    func testFullyValidCompleteArtworkPasses() throws {
        let artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 4), width: 2, height: 2)
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .valid)
        XCTAssertTrue(result.failures.isEmpty)
        XCTAssertTrue(result.failureTallies.isEmpty)
        XCTAssertEqual(result.policy, .physicalQualityV1)
        XCTAssertEqual(result.measurements.regionCount, 1)
        XCTAssertEqual(result.measurements.geometryCount, 1)
        XCTAssertEqual(result.measurements.annotationCount, 1)
        XCTAssertEqual(result.measurements.coveredPixelCount, 4)
        XCTAssertEqual(result.measurements.rasterPixelCount, 4)
    }

    // MARK: - B. Invalid raster

    func testNonFiniteRasterRGBFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        let nanPixel = GenerationEngine3PhysicalRGB(
            observationalRed: Float.nan,
            green: 0,
            blue: 0
        )
        artwork.authority = try replaceRaster(artwork.authority, pixels: [nanPixel])
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.nonFiniteRasterRGB))
    }

    // MARK: - C. Invalid palette identity

    func testDuplicatePaletteIdentityFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.palette.colours.first)
        let second = try XCTUnwrap(artwork.palette.colours.last)
        let duplicate = GenerationEngine3PhysicalPaletteColour(
            identity: first.identity,
            paintNumber: second.paintNumber,
            rgb: second.rgb,
            sampleCount: second.sampleCount
        )
        artwork.palette = GenerationEngine3PhysicalPalette(
            policy: artwork.palette.policy,
            passIdentity: artwork.palette.passIdentity,
            runIdentity: artwork.palette.runIdentity,
            configurationIdentity: artwork.palette.configurationIdentity,
            rasterBinding: artwork.palette.rasterBinding,
            colours: [first, duplicate]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.duplicatePaletteIdentity))
    }

    // MARK: - D. Invalid paint numbering

    func testNonConsecutivePaintNumberingFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 0, 1)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.palette.colours.first)
        let second = try XCTUnwrap(artwork.palette.colours.last)
        let renumbered = GenerationEngine3PhysicalPaletteColour(
            identity: second.identity,
            paintNumber: 3,
            rgb: second.rgb,
            sampleCount: second.sampleCount
        )
        artwork.palette = GenerationEngine3PhysicalPalette(
            policy: artwork.palette.policy,
            passIdentity: artwork.palette.passIdentity,
            runIdentity: artwork.palette.runIdentity,
            configurationIdentity: artwork.palette.configurationIdentity,
            rasterBinding: artwork.palette.rasterBinding,
            colours: [first, renumbered]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.nonConsecutivePaintNumbering))
    }

    func testDuplicatePaintNumberFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 0, 1)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.palette.colours.first)
        let second = try XCTUnwrap(artwork.palette.colours.last)
        let duplicateNumber = GenerationEngine3PhysicalPaletteColour(
            identity: second.identity,
            paintNumber: first.paintNumber,
            rgb: second.rgb,
            sampleCount: second.sampleCount
        )
        artwork.palette = GenerationEngine3PhysicalPalette(
            policy: artwork.palette.policy,
            passIdentity: artwork.palette.passIdentity,
            runIdentity: artwork.palette.runIdentity,
            configurationIdentity: artwork.palette.configurationIdentity,
            rasterBinding: artwork.palette.rasterBinding,
            colours: [first, duplicateNumber]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.duplicatePaintNumber))
    }

    // MARK: - E. Raster/palette mismatch

    func testRasterColourMissingFromPaletteFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 2), width: 2, height: 1)
        let foreign = try rgb(0, 1, 0)
        artwork.authority = try replaceRaster(
            artwork.authority,
            pixels: [try rgb(1, 0, 0), foreign]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.rasterColourMissingFromPalette))
    }

    // MARK: - F. Region coverage gap

    func testUncoveredPixelFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 4), width: 2, height: 2)
        artwork.regions = try withLabelMap(artwork.regions) { labels in
            labels[0] = 0
        }
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.uncoveredPixel))
    }

    // MARK: - G. Duplicate region ownership

    func testDuplicatePixelOwnershipFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.regions.regions.first)
        let second = try XCTUnwrap(artwork.regions.regions.last)
        let overlapping = GenerationEngine3PhysicalRegion(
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
        artwork.regions = GenerationEngine3PhysicalRegions(
            policy: artwork.regions.policy,
            passIdentity: artwork.regions.passIdentity,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            lineage: artwork.regions.lineage,
            regions: [first, overlapping],
            labelMap: artwork.regions.labelMap
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.duplicatePixelOwnership))
    }

    // MARK: - H. Region/palette mismatch

    func testInvalidRegionPaintAssignmentFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 0, 1)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.regions.regions.first)
        let second = try XCTUnwrap(artwork.regions.regions.last)
        let mismatched = GenerationEngine3PhysicalRegion(
            identity: first.identity,
            label: first.label,
            colourIdentity: first.colourIdentity,
            paintNumber: second.paintNumber,
            pixelCount: first.pixelCount,
            bounds: first.bounds,
            centroid: first.centroid,
            spans: first.spans,
            rasterWidth: first.rasterWidth,
            rasterHeight: first.rasterHeight,
            lineage: first.lineage
        )
        artwork.regions = GenerationEngine3PhysicalRegions(
            policy: artwork.regions.policy,
            passIdentity: artwork.regions.passIdentity,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            lineage: artwork.regions.lineage,
            regions: [mismatched, second],
            labelMap: artwork.regions.labelMap
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionPaintNumberMismatch))
    }

    // MARK: - I. Region count/membership mismatch

    func testIncorrectRegionPixelCountFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 4), width: 2, height: 2)
        let region = try XCTUnwrap(artwork.regions.regions.first)
        let wrongCount = GenerationEngine3PhysicalRegion(
            identity: region.identity,
            label: region.label,
            colourIdentity: region.colourIdentity,
            paintNumber: region.paintNumber,
            pixelCount: 3,
            bounds: region.bounds,
            centroid: region.centroid,
            spans: region.spans,
            rasterWidth: region.rasterWidth,
            rasterHeight: region.rasterHeight,
            lineage: region.lineage
        )
        artwork.regions = GenerationEngine3PhysicalRegions(
            policy: artwork.regions.policy,
            passIdentity: artwork.regions.passIdentity,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            lineage: artwork.regions.lineage,
            regions: [wrongCount],
            labelMap: artwork.regions.labelMap
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionPixelCountMismatch))
    }

    // MARK: - J. Bounds mismatch

    func testIncorrectRegionBoundsFailClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 4), width: 2, height: 2)
        let region = try XCTUnwrap(artwork.regions.regions.first)
        let wrongBounds = GenerationEngine3PhysicalRegion(
            identity: region.identity,
            label: region.label,
            colourIdentity: region.colourIdentity,
            paintNumber: region.paintNumber,
            pixelCount: region.pixelCount,
            bounds: GenerationEngine3PhysicalRegionBounds(minX: 0, minY: 0, maxX: 0, maxY: 0),
            centroid: region.centroid,
            spans: region.spans,
            rasterWidth: region.rasterWidth,
            rasterHeight: region.rasterHeight,
            lineage: region.lineage
        )
        artwork.regions = GenerationEngine3PhysicalRegions(
            policy: artwork.regions.policy,
            passIdentity: artwork.regions.passIdentity,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            lineage: artwork.regions.lineage,
            regions: [wrongBounds],
            labelMap: artwork.regions.labelMap
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionBoundsMismatch))
    }

    // MARK: - K. Geometry missing

    func testRegionWithoutGeometryFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let remaining = try XCTUnwrap(artwork.geometries.geometries.first)
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [remaining]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionGeometryCardinalityMismatch))
    }

    // MARK: - L. Geometry/region mismatch

    func testGeometryBoundToWrongRegionFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.geometries.geometries.first)
        let second = try XCTUnwrap(artwork.geometries.geometries.last)
        let swapped = GenerationEngine3PhysicalGeometry(
            identity: first.identity,
            regionIdentity: second.regionIdentity,
            regionLabel: second.regionLabel,
            contours: first.contours,
            bounds: first.bounds,
            rasterWidth: first.rasterWidth,
            rasterHeight: first.rasterHeight,
            lineage: first.lineage,
            validity: first.validity
        )
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [swapped, second]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.geometryRegionBindingMismatch))
    }

    // MARK: - M. Invalid contour

    func testOpenContourFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        let geometry = try XCTUnwrap(artwork.geometries.geometries.first)
        let open = GenerationEngine3PhysicalGeometry(
            identity: geometry.identity,
            regionIdentity: geometry.regionIdentity,
            regionLabel: geometry.regionLabel,
            contours: [
                GenerationEngine3PhysicalGeometryContour(
                    kind: .outer,
                    vertices: [
                        GenerationEngine3PhysicalGeometryVertex(x: 0, y: 0),
                        GenerationEngine3PhysicalGeometryVertex(x: 1, y: 0)
                    ]
                )
            ],
            bounds: geometry.bounds,
            rasterWidth: geometry.rasterWidth,
            rasterHeight: geometry.rasterHeight,
            lineage: geometry.lineage,
            validity: geometry.validity
        )
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [open]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.openContour))
    }

    func testSelfIntersectingGeometryFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        let geometry = try XCTUnwrap(artwork.geometries.geometries.first)
        let left = GenerationEngine3PhysicalGeometryContour(
            kind: .outer,
            vertices: [
                GenerationEngine3PhysicalGeometryVertex(x: 0, y: 0),
                GenerationEngine3PhysicalGeometryVertex(x: 1, y: 0),
                GenerationEngine3PhysicalGeometryVertex(x: 1, y: 1),
                GenerationEngine3PhysicalGeometryVertex(x: 0, y: 1)
            ]
        )
        let right = GenerationEngine3PhysicalGeometryContour(
            kind: .outer,
            vertices: [
                GenerationEngine3PhysicalGeometryVertex(x: 1, y: 0),
                GenerationEngine3PhysicalGeometryVertex(x: 2, y: 0),
                GenerationEngine3PhysicalGeometryVertex(x: 2, y: 1),
                GenerationEngine3PhysicalGeometryVertex(x: 1, y: 1)
            ]
        )
        let invalid = GenerationEngine3PhysicalGeometry(
            identity: geometry.identity,
            regionIdentity: geometry.regionIdentity,
            regionLabel: geometry.regionLabel,
            contours: [left, right],
            bounds: GenerationEngine3PhysicalGeometryBounds(minX: 0, minY: 0, maxX: 2, maxY: 1),
            rasterWidth: 2,
            rasterHeight: 1,
            lineage: geometry.lineage,
            validity: geometry.validity
        )
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [invalid]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.selfIntersectingContour))
    }

    // MARK: - N. Hole inconsistency

    func testInvalidHoleTopologyFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(0, 0, 1), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0)
            ],
            width: 3,
            height: 3
        )
        let outerRegion = try XCTUnwrap(artwork.regions.region(x: 0, y: 0))
        let outerGeometry = try XCTUnwrap(artwork.geometries.geometry(regionIdentity: outerRegion.identity))
        XCTAssertFalse(outerGeometry.holeContours.isEmpty)
        let detachedHole = GenerationEngine3PhysicalGeometryContour(
            kind: .hole,
            vertices: [
                GenerationEngine3PhysicalGeometryVertex(x: 10, y: 10),
                GenerationEngine3PhysicalGeometryVertex(x: 11, y: 10),
                GenerationEngine3PhysicalGeometryVertex(x: 11, y: 11),
                GenerationEngine3PhysicalGeometryVertex(x: 10, y: 11)
            ]
        )
        let invalid = GenerationEngine3PhysicalGeometry(
            identity: outerGeometry.identity,
            regionIdentity: outerGeometry.regionIdentity,
            regionLabel: outerGeometry.regionLabel,
            contours: outerGeometry.outerContours + [detachedHole],
            bounds: outerGeometry.bounds,
            rasterWidth: outerGeometry.rasterWidth,
            rasterHeight: outerGeometry.rasterHeight,
            lineage: outerGeometry.lineage,
            validity: outerGeometry.validity
        )
        artwork.geometries = replaceGeometry(artwork.geometries, with: invalid)
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(
            result.contains(.holeNotAssociated)
                || result.contains(.contourVertexOutOfBounds)
                || result.contains(.windingMismatch)
        )
    }

    // MARK: - O. Annotation missing

    func testRegionWithoutAnnotationFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let remaining = try XCTUnwrap(artwork.annotations.annotations.first)
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: [remaining]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionAnnotationCardinalityMismatch))
    }

    // MARK: - P. Annotation wrong paint number

    func testAnnotationWrongPaintNumberFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        let annotation = try XCTUnwrap(artwork.annotations.annotations.first)
        let wrong = GenerationEngine3PhysicalAnnotation(
            identity: annotation.identity,
            regionIdentity: annotation.regionIdentity,
            regionLabel: annotation.regionLabel,
            geometryIdentity: annotation.geometryIdentity,
            paintNumber: annotation.paintNumber + 7,
            position: annotation.position,
            placementMethod: annotation.placementMethod,
            rasterWidth: annotation.rasterWidth,
            rasterHeight: annotation.rasterHeight,
            lineage: annotation.lineage,
            validity: annotation.validity
        )
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: [wrong]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.annotationPaintNumberMismatch))
    }

    // MARK: - Q. Annotation outside region

    func testAnnotationOutsideRegionFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 0, 1)
            ],
            width: 2,
            height: 1
        )
        let first = try XCTUnwrap(artwork.annotations.annotations.first)
        let outside = GenerationEngine3PhysicalAnnotation(
            identity: first.identity,
            regionIdentity: first.regionIdentity,
            regionLabel: first.regionLabel,
            geometryIdentity: first.geometryIdentity,
            paintNumber: first.paintNumber,
            position: GenerationEngine3PhysicalAnnotationCoordinate(x: 1.5, y: 0.5),
            placementMethod: first.placementMethod,
            rasterWidth: first.rasterWidth,
            rasterHeight: first.rasterHeight,
            lineage: first.lineage,
            validity: first.validity
        )
        let second = try XCTUnwrap(artwork.annotations.annotations.last)
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: [outside, second]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.annotationOutsideRegion))
    }

    // MARK: - R. Annotation in hole

    func testAnnotationInHoleFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(0, 0, 1), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0)
            ],
            width: 3,
            height: 3
        )
        let outer = try XCTUnwrap(artwork.regions.region(x: 0, y: 0))
        let hole = try XCTUnwrap(artwork.regions.region(x: 1, y: 1))
        XCTAssertNotEqual(outer.identity, hole.identity)
        let outerAnnotation = try XCTUnwrap(artwork.annotations.annotation(regionIdentity: outer.identity))
        let holeAnnotation = try XCTUnwrap(artwork.annotations.annotation(regionIdentity: hole.identity))
        let inHole = GenerationEngine3PhysicalAnnotation(
            identity: outerAnnotation.identity,
            regionIdentity: outerAnnotation.regionIdentity,
            regionLabel: outerAnnotation.regionLabel,
            geometryIdentity: outerAnnotation.geometryIdentity,
            paintNumber: outerAnnotation.paintNumber,
            position: GenerationEngine3PhysicalAnnotationCoordinate(x: 1.5, y: 1.5),
            placementMethod: outerAnnotation.placementMethod,
            rasterWidth: outerAnnotation.rasterWidth,
            rasterHeight: outerAnnotation.rasterHeight,
            lineage: outerAnnotation.lineage,
            validity: outerAnnotation.validity
        )
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: artwork.annotations.runIdentity,
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: artwork.annotations.annotations.map { annotation in
                annotation.regionIdentity == outer.identity ? inHole : holeAnnotation
            }
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.annotationInsideHole))
    }

    // MARK: - S. Lineage mismatch

    func testPhysicalLayerLineageMismatchFailsClosed() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        artwork.annotations = GenerationEngine3PhysicalAnnotations(
            policy: artwork.annotations.policy,
            passIdentity: artwork.annotations.passIdentity,
            runIdentity: GenerationEngine3RunIdentity("run-other"),
            configurationIdentity: artwork.annotations.configurationIdentity,
            lineage: artwork.annotations.lineage,
            annotations: artwork.annotations.annotations
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(
            result.contains(.runIdentityMismatch)
                || result.contains(.annotationLineageMismatch)
        )
    }

    // MARK: - T. Cardinality mismatch

    func testCardinalityMismatchFailsClosed() throws {
        var artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0),
                try rgb(0, 0, 1)
            ],
            width: 3,
            height: 1
        )
        XCTAssertEqual(artwork.regions.regionCount, 3)
        let firstGeometry = try XCTUnwrap(artwork.geometries.geometries.first)
        artwork.geometries = GenerationEngine3PhysicalGeometries(
            policy: artwork.geometries.policy,
            passIdentity: artwork.geometries.passIdentity,
            runIdentity: artwork.geometries.runIdentity,
            configurationIdentity: artwork.geometries.configurationIdentity,
            lineage: artwork.geometries.lineage,
            geometries: [firstGeometry, firstGeometry]
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.regionGeometryCardinalityMismatch))
    }

    // MARK: - U. Determinism

    func testRepeatedValidationProducesIdenticalResultAndDiagnostics() throws {
        let artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(0, 0, 1), try rgb(1, 0, 0),
                try rgb(1, 0, 0), try rgb(1, 0, 0), try rgb(1, 0, 0)
            ],
            width: 3,
            height: 3
        )
        let first = validate(artwork)
        let second = validate(artwork)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.failures, second.failures)
        XCTAssertEqual(first.failureTallies, second.failureTallies)
        XCTAssertEqual(first.outcome, .valid)
    }

    func testInvalidRepeatedValidationIsDeterministic() throws {
        var artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 4), width: 2, height: 2)
        artwork.regions = try withLabelMap(artwork.regions) { labels in
            labels[3] = 0
        }
        let first = validate(artwork)
        let second = validate(artwork)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.outcome, .invalid)
        XCTAssertFalse(first.failures.isEmpty)
    }

    // MARK: - V. Non-mutation

    func testValidationDoesNotMutatePhysicalInputs() throws {
        let artwork = try makeArtwork(
            pixels: [
                try rgb(1, 0, 0),
                try rgb(0, 1, 0)
            ],
            width: 2,
            height: 1
        )
        let beforeAuthority = artwork.authority
        let beforePalette = artwork.palette
        let beforeRegions = artwork.regions
        let beforeGeometries = artwork.geometries
        let beforeAnnotations = artwork.annotations
        _ = validate(artwork)
        XCTAssertEqual(artwork.authority, beforeAuthority)
        XCTAssertEqual(artwork.palette, beforePalette)
        XCTAssertEqual(artwork.regions, beforeRegions)
        XCTAssertEqual(artwork.geometries, beforeGeometries)
        XCTAssertEqual(artwork.annotations, beforeAnnotations)
        XCTAssertEqual(artwork.authority.raster.pixels, beforeAuthority.raster.pixels)
    }

    // MARK: - W. Valid tiny/complex regions

    func testValidOnePixelRegionPasses() throws {
        let result = validate(try makeArtwork(pixels: [try rgb(0.25, 0.5, 0.75)], width: 1, height: 1))
        XCTAssertEqual(result.outcome, .valid)
        XCTAssertEqual(result.measurements.regionCount, 1)
    }

    func testValidThinRegionPasses() throws {
        let result = validate(
            try makeArtwork(
                pixels: try solid(red: 0, green: 1, blue: 0, count: 5),
                width: 5,
                height: 1
            )
        )
        XCTAssertEqual(result.outcome, .valid)
        XCTAssertEqual(result.measurements.regionCount, 1)
    }

    func testValidConcaveRegionPasses() throws {
        let red = try rgb(1, 0, 0)
        let blue = try rgb(0, 0, 1)
        let result = validate(
            try makeArtwork(
                pixels: [
                    red, red, red,
                    red, blue, blue,
                    red, blue, blue
                ],
                width: 3,
                height: 3
            )
        )
        XCTAssertEqual(result.outcome, .valid)
        XCTAssertEqual(result.measurements.regionCount, 2)
    }

    func testValidHoleContainingArtworkPasses() throws {
        let red = try rgb(1, 0, 0)
        let blue = try rgb(0, 0, 1)
        let artwork = try makeArtwork(
            pixels: [
                red, red, red,
                red, blue, red,
                red, red, red
            ],
            width: 3,
            height: 3
        )
        let result = validate(artwork)
        XCTAssertEqual(result.outcome, .valid)
        let outer = try XCTUnwrap(artwork.regions.region(x: 0, y: 0))
        XCTAssertEqual(
            try XCTUnwrap(artwork.geometries.geometry(regionIdentity: outer.identity)).holeContours.count,
            1
        )
    }

    // MARK: - Contract surface

    func testUnknownQualityPolicyFailsClosedWithoutRepair() throws {
        let artwork = try makeArtwork(pixels: try solid(red: 1, green: 0, blue: 0, count: 1), width: 1, height: 1)
        let result = GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: artwork.authority,
            physicalPalette: artwork.palette,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalQualityPassIdentity("pass-physical-quality-default"),
            qualityPolicy: GenerationEngine3PhysicalQualityPolicy(identifier: "ge3.physical-quality.unknown")
        )
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.unknownQualityPolicy))
        XCTAssertEqual(result.policy, .physicalQualityV1)
    }

    func testMissingPhysicalAuthoritiesFailClosed() {
        let result = GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: nil,
            physicalPalette: nil,
            physicalRegions: nil,
            physicalGeometries: nil,
            physicalAnnotations: nil,
            runIdentity: GenerationEngine3RunIdentity("run"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config"),
            passIdentity: GenerationEngine3PhysicalQualityPassIdentity("pass")
        )
        XCTAssertEqual(result.outcome, .invalid)
        XCTAssertTrue(result.contains(.missingPhysicalRaster))
        XCTAssertTrue(result.contains(.missingPhysicalPalette))
        XCTAssertTrue(result.contains(.missingPhysicalRegions))
        XCTAssertTrue(result.contains(.missingPhysicalGeometry))
        XCTAssertTrue(result.contains(.missingPhysicalAnnotation))
    }

    func testContractErrorUsesQualityValidationDomainWithoutPublishing() {
        let error = GenerationEngine3ContractError.physicalQualityFailure(
            .invalidPhysicalArtwork,
            detail: "Physical quality validation rejected the physical artwork."
        )
        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(error.physicalQualityReason, .invalidPhysicalArtwork)
        XCTAssertNil(error.physicalAnnotationReason)
    }

    // MARK: - Helpers

    private struct Artwork {
        var authority: GenerationEngine3DecodedSourceAuthority
        var palette: GenerationEngine3PhysicalPalette
        var regions: GenerationEngine3PhysicalRegions
        var geometries: GenerationEngine3PhysicalGeometries
        var annotations: GenerationEngine3PhysicalAnnotations
    }

    private func validate(_ artwork: Artwork) -> GenerationEngine3PhysicalQualityValidationResult {
        GenerationEngine3PhysicalQualityValidator.validate(
            decodedSource: artwork.authority,
            physicalPalette: artwork.palette,
            physicalRegions: artwork.regions,
            physicalGeometries: artwork.geometries,
            physicalAnnotations: artwork.annotations,
            runIdentity: artwork.regions.runIdentity,
            configurationIdentity: artwork.regions.configurationIdentity,
            passIdentity: GenerationEngine3PhysicalQualityPassIdentity("pass-physical-quality-default")
        )
    }

    private func makeArtwork(
        pixels: [GenerationEngine3PhysicalRGB],
        width: Int,
        height: Int
    ) throws -> Artwork {
        let sourceIdentity = GenerationEngine3SourceIdentity("source-physical-quality-default")
        let runIdentity = GenerationEngine3RunIdentity("run-physical-quality-default")
        let configurationIdentity = GenerationEngine3ConfigurationIdentity("config-physical-quality-default")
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
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-physical-palette-for-quality")
        )
        let validatedRegions = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-physical-region-for-quality")
        )
        let regions = validatedRegions.regions
        let geometries = try GenerationEngine3PhysicalGeometryMaterializer.materialize(
            from: validatedRegions,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalGeometryPassIdentity("pass-physical-geometry-for-quality")
        )
        let annotations = try GenerationEngine3PhysicalAnnotationMaterializer.materialize(
            from: regions,
            physicalGeometries: geometries,
            decodedSource: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalAnnotationPassIdentity("pass-physical-annotation-for-quality")
        )
        return Artwork(
            authority: authority,
            palette: palette,
            regions: regions,
            geometries: geometries,
            annotations: annotations
        )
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
            decoderImplementationIdentity: "test-physical-quality-fixture",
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

    private func replaceRaster(
        _ authority: GenerationEngine3DecodedSourceAuthority,
        pixels: [GenerationEngine3PhysicalRGB]
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let raster = try GenerationEngine3PhysicalRaster(
            width: authority.raster.width,
            height: authority.raster.height,
            pixels: pixels
        )
        return try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: authority.sourceIdentity,
            encodedSourceSnapshot: authority.encodedSourceSnapshot,
            interpretationPolicy: authority.interpretationPolicy,
            sourceColourInterpretation: authority.sourceColourInterpretation,
            decoderImplementationIdentity: authority.decoderImplementationIdentity,
            raster: raster,
            metrics: authority.metrics
        )
    }

    private func withLabelMap(
        _ regions: GenerationEngine3PhysicalRegions,
        mutate: (inout [UInt32]) -> Void
    ) throws -> GenerationEngine3PhysicalRegions {
        var labels: [UInt32] = []
        labels.reserveCapacity(regions.labelMap.pixelCount)
        for y in 0..<regions.labelMap.height {
            for x in 0..<regions.labelMap.width {
                labels.append(try regions.labelMap.label(x: x, y: y))
            }
        }
        mutate(&labels)
        return GenerationEngine3PhysicalRegions(
            policy: regions.policy,
            passIdentity: regions.passIdentity,
            runIdentity: regions.runIdentity,
            configurationIdentity: regions.configurationIdentity,
            lineage: regions.lineage,
            regions: regions.regions,
            labelMap: try GenerationEngine3PhysicalRegionLabelMap(
                width: regions.labelMap.width,
                height: regions.labelMap.height,
                labels: labels
            )
        )
    }

    private func replaceGeometry(
        _ geometries: GenerationEngine3PhysicalGeometries,
        with replacement: GenerationEngine3PhysicalGeometry
    ) -> GenerationEngine3PhysicalGeometries {
        GenerationEngine3PhysicalGeometries(
            policy: geometries.policy,
            passIdentity: geometries.passIdentity,
            runIdentity: geometries.runIdentity,
            configurationIdentity: geometries.configurationIdentity,
            lineage: geometries.lineage,
            geometries: geometries.geometries.map { geometry in
                geometry.identity == replacement.identity ? replacement : geometry
            }
        )
    }

    private func rgb(_ red: Float, _ green: Float, _ blue: Float) throws -> GenerationEngine3PhysicalRGB {
        try GenerationEngine3PhysicalRGB(red: red, green: green, blue: blue)
    }

    private func solid(red: Float, green: Float, blue: Float, count: Int) throws -> [GenerationEngine3PhysicalRGB] {
        let pixel = try rgb(red, green, blue)
        return Array(repeating: pixel, count: count)
    }
}

private extension GenerationEngine3PhysicalQualityValidationResult {
    func contains(_ reason: GenerationEngine3PhysicalQualityFailureReason) -> Bool {
        failures.contains { $0.reason == reason } || failureTallies.contains { $0.reason == reason }
    }
}
