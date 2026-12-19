//
//  GenerationEngine3RasterMeasurementTests.swift
//  Jeska StudioTests
//
//  E3.74L.10A — canonical raster measurements. These tests read decoded
//  rasters. They do not simplify colours or construct artwork regions.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RasterMeasurementTests: XCTestCase {
    private typealias Support = GenerationEngine3PhysicalRasterTestSupport

    func testOnePixelRasterHasOneColourAndNoNeighbourPairs() throws {
        let measurements = try measure(pixels: [rgba(255, 0, 0)], width: 1, height: 1)
        XCTAssertEqual(measurements.uniqueColourCount, 1)
        XCTAssertEqual(measurements.colourFrequencies[0].sampleCount, 1)
        XCTAssertEqual(measurements.neighbourVariation.horizontalPairCount, 0)
        XCTAssertEqual(measurements.neighbourVariation.verticalPairCount, 0)
        XCTAssertEqual(measurements.observationalAreas.count, 1)
        XCTAssertEqual(measurements.observationalAreas[0].pixelCount, 1)
        XCTAssertEqual(measurements.observationalAreas[0].seedPixelIndex, 0)
    }

    func testFlatRectangleIsOneAreaWithEqualNeighbours() throws {
        let measurements = try measure(
            pixels: Array(repeating: rgba(10, 20, 30), count: 6),
            width: 3,
            height: 2
        )
        XCTAssertEqual(measurements.uniqueColourCount, 1)
        XCTAssertEqual(measurements.colourFrequencies[0].sampleCount, 6)
        XCTAssertEqual(measurements.neighbourVariation.horizontalPairCount, 4)
        XCTAssertEqual(measurements.neighbourVariation.equalHorizontalPairCount, 4)
        XCTAssertEqual(measurements.neighbourVariation.differingHorizontalPairCount, 0)
        XCTAssertEqual(measurements.neighbourVariation.verticalPairCount, 3)
        XCTAssertEqual(measurements.neighbourVariation.equalVerticalPairCount, 3)
        XCTAssertEqual(measurements.observationalAreas.count, 1)
        XCTAssertEqual(measurements.observationalAreas[0].pixelCount, 6)
    }

    func testVerticalSplitCountsTheSharedBoundaryOnce() throws {
        let red = rgba(255, 0, 0)
        let blue = rgba(0, 0, 255)
        let measurements = try measure(
            pixels: [red, blue, red, blue],
            width: 2,
            height: 2
        )
        XCTAssertEqual(measurements.uniqueColourCount, 2)
        XCTAssertEqual(measurements.colourFrequencies.map(\.sampleCount).sorted(), [2, 2])
        XCTAssertEqual(measurements.neighbourVariation.horizontalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.differingHorizontalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.equalHorizontalPairCount, 0)
        XCTAssertEqual(measurements.neighbourVariation.verticalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.equalVerticalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.differingVerticalPairCount, 0)
        XCTAssertEqual(measurements.observationalAreas.map(\.pixelCount), [2, 2])
        XCTAssertEqual(measurements.observationalAreas.map(\.seedPixelIndex), [0, 1])
    }

    func testGradientsUseExactColourDifferencesOnly() throws {
        let horizontal = try measure(
            pixels: [rgba(0, 0, 0), rgba(80, 0, 0), rgba(160, 0, 0), rgba(255, 0, 0)],
            width: 4,
            height: 1
        )
        XCTAssertEqual(horizontal.uniqueColourCount, 4)
        XCTAssertEqual(horizontal.neighbourVariation.horizontalPairCount, 3)
        XCTAssertEqual(horizontal.neighbourVariation.differingHorizontalPairCount, 3)
        XCTAssertEqual(horizontal.neighbourVariation.verticalPairCount, 0)
        XCTAssertEqual(horizontal.observationalAreas.count, 4)

        let vertical = try measure(
            pixels: [rgba(0, 0, 0), rgba(0, 80, 0), rgba(0, 160, 0), rgba(0, 255, 0)],
            width: 1,
            height: 4
        )
        XCTAssertEqual(vertical.uniqueColourCount, 4)
        XCTAssertEqual(vertical.neighbourVariation.verticalPairCount, 3)
        XCTAssertEqual(vertical.neighbourVariation.differingVerticalPairCount, 3)
        XCTAssertEqual(vertical.neighbourVariation.horizontalPairCount, 0)
        XCTAssertEqual(vertical.observationalAreas.map(\.seedPixelIndex), [0, 1, 2, 3])
    }

    func testOnePixelMarkStaysASeparateArea() throws {
        let field = rgba(20, 40, 60)
        let mark = rgba(255, 255, 255)
        let measurements = try measure(
            pixels: [
                field, field, field,
                field, mark, field,
                field, field, field
            ],
            width: 3,
            height: 3
        )
        XCTAssertEqual(measurements.uniqueColourCount, 2)
        XCTAssertEqual(measurements.observationalAreas.count, 2)
        XCTAssertEqual(measurements.observationalAreas[0].pixelCount, 8)
        XCTAssertEqual(measurements.observationalAreas[0].seedPixelIndex, 0)
        XCTAssertEqual(measurements.observationalAreas[1].pixelCount, 1)
        XCTAssertEqual(measurements.observationalAreas[1].seedPixelIndex, 4)
        XCTAssertEqual(measurements.neighbourVariation.differingHorizontalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.differingVerticalPairCount, 2)
    }

    func testSeparatedAreasOfTheSameColourStaySeparate() throws {
        let red = rgba(255, 0, 0)
        let blue = rgba(0, 0, 255)
        let measurements = try measure(
            pixels: [red, blue, red],
            width: 3,
            height: 1
        )
        XCTAssertEqual(measurements.uniqueColourCount, 2)
        let redFrequency = measurements.colourFrequencies.first {
            $0.colourIdentity == measurements.observationalAreas[0].colourIdentity
                || $0.colourIdentity == measurements.observationalAreas[2].colourIdentity
        }
        XCTAssertEqual(redFrequency?.sampleCount, 2)
        XCTAssertEqual(measurements.observationalAreas.count, 3)
        XCTAssertEqual(measurements.observationalAreas.map(\.pixelCount), [1, 1, 1])
        XCTAssertEqual(measurements.observationalAreas[0].colourIdentity, measurements.observationalAreas[2].colourIdentity)
        XCTAssertNotEqual(measurements.observationalAreas[0].colourIdentity, measurements.observationalAreas[1].colourIdentity)
        XCTAssertEqual(measurements.neighbourVariation.differingHorizontalPairCount, 2)
    }

    func testCheckerboardHasNoEqualNeighbourPairs() throws {
        let red = rgba(255, 0, 0)
        let green = rgba(0, 255, 0)
        let measurements = try measure(
            pixels: [red, green, green, red],
            width: 2,
            height: 2
        )
        XCTAssertEqual(measurements.uniqueColourCount, 2)
        XCTAssertEqual(measurements.colourFrequencies.map(\.sampleCount), [2, 2])
        XCTAssertLessThan(
            measurements.colourFrequencies[0].colourIdentity,
            measurements.colourFrequencies[1].colourIdentity
        )
        XCTAssertEqual(measurements.neighbourVariation.differingHorizontalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.differingVerticalPairCount, 2)
        XCTAssertEqual(measurements.neighbourVariation.equalHorizontalPairCount, 0)
        XCTAssertEqual(measurements.neighbourVariation.equalVerticalPairCount, 0)
        XCTAssertEqual(measurements.observationalAreas.count, 4)
        XCTAssertTrue(measurements.observationalAreas.allSatisfy { $0.pixelCount == 1 })
    }

    func testRepeatedMeasurementIsIdentical() throws {
        let authority = try makeAuthority(
            pixels: [rgba(1, 2, 3), rgba(4, 5, 6), rgba(1, 2, 3), rgba(7, 8, 9)],
            width: 2,
            height: 2
        )
        let first = try measure(authority)
        let second = try measure(authority)
        XCTAssertEqual(first, second)
        try first.validate(against: authority)
    }

    func testMismatchedLineageAndInvalidCountsAreRejected() throws {
        let authority = try makeAuthority(pixels: [rgba(0, 0, 0), rgba(255, 255, 255)], width: 2, height: 1)
        let measurements = try measure(authority)
        let other = try makeAuthority(pixels: [rgba(0, 0, 0)], width: 1, height: 1)
        XCTAssertThrowsError(try measurements.validate(against: other)) { error in
            XCTAssertEqual((error as? GenerationEngine3ContractError)?.domain, .visualAnalysis)
        }

        XCTAssertThrowsError(
            try GenerationEngine3RasterMeasurements(
                lineage: measurements.lineage,
                colourFrequencies: measurements.colourFrequencies,
                neighbourVariation: measurements.neighbourVariation,
                observationalAreas: [
                    GenerationEngine3RasterObservationalArea(
                        seedPixelIndex: 0,
                        colourIdentity: measurements.colourFrequencies[0].colourIdentity,
                        pixelCount: 1
                    )
                ]
            )
        )

        let reversed = Array(measurements.colourFrequencies.reversed())
        if reversed != measurements.colourFrequencies {
            XCTAssertThrowsError(
                try GenerationEngine3RasterMeasurements(
                    lineage: measurements.lineage,
                    colourFrequencies: reversed,
                    neighbourVariation: measurements.neighbourVariation,
                    observationalAreas: measurements.observationalAreas
                )
            )
        }

        let mismatched = GenerationEngine3RasterMeasurementLineage(
            sourceIdentity: measurements.lineage.sourceIdentity,
            rasterPolicy: measurements.lineage.rasterPolicy,
            decoderImplementationIdentity: measurements.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: measurements.lineage.sourceColourInterpretation,
            runIdentity: measurements.lineage.runIdentity,
            configurationIdentity: measurements.lineage.configurationIdentity,
            passIdentity: measurements.lineage.passIdentity,
            measurementPolicy: measurements.lineage.measurementPolicy,
            width: 3,
            height: 3,
            pixelCount: 2,
            encodedByteCount: measurements.lineage.encodedByteCount
        )
        XCTAssertThrowsError(
            try GenerationEngine3RasterMeasurements(
                lineage: mismatched,
                colourFrequencies: measurements.colourFrequencies,
                neighbourVariation: measurements.neighbourVariation,
                observationalAreas: measurements.observationalAreas
            )
        )
    }

    func testFrequencyOverflowIsRejected() throws {
        let authority = try makeAuthority(pixels: [rgba(0, 0, 0)], width: 1, height: 1)
        let measurements = try measure(authority)
        let colour = measurements.colourFrequencies[0].colourIdentity
        let other = try identity(rgba(1, 0, 0))
        let frequencies = [
            GenerationEngine3RasterColourFrequency(colourIdentity: colour, sampleCount: UInt64.max),
            GenerationEngine3RasterColourFrequency(colourIdentity: other, sampleCount: 1)
        ].sorted { $0.colourIdentity < $1.colourIdentity }
        XCTAssertThrowsError(
            try GenerationEngine3RasterMeasurements(
                lineage: measurements.lineage,
                colourFrequencies: frequencies,
                neighbourVariation: measurements.neighbourVariation,
                observationalAreas: measurements.observationalAreas
            )
        )
    }

    func testMeasurementLeavesRasterPaletteAndRegionsUnchanged() throws {
        let source = try makeAuthority(
            pixels: [rgba(255, 0, 0), rgba(0, 0, 255), rgba(255, 0, 0), rgba(0, 255, 0)],
            width: 2,
            height: 2
        )
        let beforePixels = source.raster.pixels
        let beforePalette = try palette(from: source)
        let beforeRegions = try regions(from: source, palette: beforePalette)

        _ = try measure(source)

        XCTAssertEqual(source.raster.pixels, beforePixels)
        let afterPalette = try palette(from: source)
        let afterRegions = try regions(from: source, palette: afterPalette)
        XCTAssertEqual(afterPalette.colours.map(\.identity), beforePalette.colours.map(\.identity))
        XCTAssertEqual(
            afterRegions.labelMap.rowMajorLabels,
            beforeRegions.labelMap.rowMajorLabels
        )
        XCTAssertEqual(afterRegions.regions.map(\.label), beforeRegions.regions.map(\.label))
    }

    func testPreparedPhotographicFixturesMeasureDeterministically() throws {
        for name in ["test-quadrants.png", "test-gradient.png"] {
            guard let url = Support.existingTestAssetURL(named: name) else {
                throw XCTSkip("Prepared fixture \(name) is unavailable.")
            }
            let source = try Support.makeAuthority(fileURL: url)
            let first = try GenerationEngine3RasterMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-raster-measurement"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-raster-measurement"),
                passIdentity: GenerationEngine3RasterMeasurementPassIdentity("pass-raster-measurement")
            )
            let second = try GenerationEngine3RasterMeasurementPass.measure(
                decodedSource: source,
                runIdentity: GenerationEngine3RunIdentity("run-raster-measurement"),
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-raster-measurement"),
                passIdentity: GenerationEngine3RasterMeasurementPassIdentity("pass-raster-measurement")
            )
            XCTAssertEqual(first, second)
            XCTAssertEqual(first.lineage.width, source.raster.width)
            XCTAssertEqual(first.lineage.height, source.raster.height)
            XCTAssertEqual(first.lineage.pixelCount, source.raster.pixelCount)
            XCTAssertGreaterThan(first.uniqueColourCount, 1)
            let areaTotal = first.observationalAreas.reduce(UInt64(0)) { $0 + $1.pixelCount }
            XCTAssertEqual(areaTotal, UInt64(source.raster.pixelCount))
        }
    }

    // MARK: - Fixtures

    private func measure(
        pixels: [(UInt8, UInt8, UInt8, UInt8)],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3RasterMeasurements {
        try measure(try makeAuthority(pixels: pixels, width: width, height: height))
    }

    private func measure(
        _ source: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3RasterMeasurements {
        try GenerationEngine3RasterMeasurementPass.measure(
            decodedSource: source,
            runIdentity: GenerationEngine3RunIdentity("run-raster-measurement"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-raster-measurement"),
            passIdentity: GenerationEngine3RasterMeasurementPassIdentity("pass-raster-measurement")
        )
    }

    private func makeAuthority(
        pixels: [(UInt8, UInt8, UInt8, UInt8)],
        width: Int,
        height: Int
    ) throws -> GenerationEngine3DecodedSourceAuthority {
        let bytes = pixels.flatMap { [$0.0, $0.1, $0.2, $0.3] }
        let url = try Support.writeUntaggedPNG(
            width: width,
            height: height,
            pixelsRGBA: bytes,
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        return try Support.makeAuthority(fileURL: url, sourceIdentityToken: "raster-measurement")
    }

    private func palette(
        from source: GenerationEngine3DecodedSourceAuthority
    ) throws -> GenerationEngine3PhysicalPalette {
        try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: source,
            runIdentity: GenerationEngine3RunIdentity("run-raster-measurement"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-raster-measurement"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-raster-measurement-palette")
        )
    }

    private func regions(
        from source: GenerationEngine3DecodedSourceAuthority,
        palette: GenerationEngine3PhysicalPalette
    ) throws -> GenerationEngine3PhysicalRegions {
        try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: source,
            physicalPalette: palette,
            runIdentity: GenerationEngine3RunIdentity("run-raster-measurement"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-raster-measurement"),
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-raster-measurement-regions")
        ).regions
    }

    private func identity(_ components: (UInt8, UInt8, UInt8, UInt8)) throws -> GenerationEngine3PhysicalColourIdentity {
        let rgb = try GenerationEngine3PhysicalRGB(
            red: Float(components.0) / 255,
            green: Float(components.1) / 255,
            blue: Float(components.2) / 255
        )
        return try GenerationEngine3PhysicalPaletteColourKey.make(rgb).identity(policy: .physicalPaletteV1)
    }

    private func rgba(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> (UInt8, UInt8, UInt8, UInt8) {
        (red, green, blue, 255)
    }
}
