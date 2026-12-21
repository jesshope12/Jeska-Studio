//
//  GenerationEngine3OKLabDifferenceMeasurementTests.swift
//  Jeska StudioTests
//
//  E3.74L.13D — ΔE_OK and absolute ΔL measurements over the OKLab field.
//  These tests do not integrate with Studio production, palettes or regions.
//

import Darwin
import Foundation
import XCTest
@testable import Jeska_Studio

final class GenerationEngine3OKLabDifferenceMeasurementTests: XCTestCase {
    func testIdenticalSamplesProducePositiveZero() throws {
        let sample = try lab(0.4, -0.1, 0.2)
        let deltaE = try GenerationEngine3OKLabDifferenceMath.deltaEOK(from: sample, to: sample)
        let deltaL = try GenerationEngine3OKLabDifferenceMath.absoluteDeltaL(from: sample, to: sample)
        XCTAssertEqual(deltaE.bitPattern, 0)
        XCTAssertEqual(deltaL.bitPattern, 0)
    }

    func testPureComponentDifferencesMatchIndependentArithmetic() throws {
        let origin = try lab(0.50, 0.10, -0.20)
        let pureL = try lab(0.25, 0.10, -0.20)
        let pureA = try lab(0.50, -0.05, -0.20)
        let pureB = try lab(0.50, 0.10, 0.15)

        try assertDelta(origin, pureL)
        try assertDelta(origin, pureA)
        try assertDelta(origin, pureB)
        XCTAssertEqual(
            GenerationEngine3PhysicalRasterMath.roundedSubtract(origin.L, pureL.L).bitPattern,
            0.25.bitPattern
        )
        XCTAssertEqual(
            abs(GenerationEngine3PhysicalRasterMath.roundedSubtract(origin.a, pureA.a)),
            abs(GenerationEngine3PhysicalRasterMath.roundedSubtract(0.10, -0.05))
        )
        XCTAssertEqual(
            abs(GenerationEngine3PhysicalRasterMath.roundedSubtract(origin.b, pureB.b)),
            abs(GenerationEngine3PhysicalRasterMath.roundedSubtract(-0.20, 0.15))
        )
    }

    func testCombinedComponentDifferencesMatchIndependentArithmetic() throws {
        let first = try lab(0.80, 0.12, -0.04)
        let second = try lab(0.55, -0.03, 0.09)
        let expected = independentDeltaEOK(first, second)
        let actual = try GenerationEngine3OKLabDifferenceMath.deltaEOK(from: first, to: second)
        XCTAssertEqual(actual.bitPattern, expected.bitPattern)
        XCTAssertEqual(
            try GenerationEngine3OKLabDifferenceMath.absoluteDeltaL(from: first, to: second).bitPattern,
            independentAbsoluteDeltaL(first, second).bitPattern
        )
        XCTAssertGreaterThan(actual, 0)
    }

    func testExactArithmeticOrderIsPreservedInSource() throws {
        let source = try readUTF8(measurementSourceURL())
        XCTAssertTrue(source.contains("roundedSubtract(first.L, second.L)"))
        XCTAssertTrue(source.contains("roundedSubtract(first.a, second.a)"))
        XCTAssertTrue(source.contains("roundedSubtract(first.b, second.b)"))
        XCTAssertTrue(source.contains("roundedMultiply(dL, dL)"))
        XCTAssertTrue(source.contains("roundedMultiply(da, da)"))
        XCTAssertTrue(source.contains("roundedMultiply(db, db)"))
        XCTAssertTrue(source.contains("roundedAdd(dL2, da2)"))
        XCTAssertTrue(source.contains("roundedAdd(sum01, db2)"))
        XCTAssertTrue(source.contains("sum.squareRoot()"))
        XCTAssertFalse(source.contains("dL * dL + da * da + db * db"))
        XCTAssertFalse(source.contains("Foundation.sqrt"))
    }

    func testNonFiniteSummaryValuesAreRejected() throws {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceSummary(
                minimum: .nan,
                maximum: 1,
                mean: 0.5,
                horizontalPairCount: 1,
                verticalPairCount: 0,
                totalPairCount: 1
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceSummary(
                minimum: 0,
                maximum: .infinity,
                mean: 0.5,
                horizontalPairCount: 1,
                verticalPairCount: 0,
                totalPairCount: 1
            )
        )
    }

    func testOnePixelRasterHasEmptySummaries() throws {
        let field = try makeField(samples: [try lab(0.2, 0, 0)], width: 1, height: 1)
        let result = try measure(field)
        assertEmpty(result.deltaEOK)
        assertEmpty(result.absoluteDeltaL)
        try result.validate(against: field)
    }

    func testOneByNRasterUsesHorizontalPairsOnly() throws {
        let samples = try [
            lab(0.10, 0, 0),
            lab(0.20, 0, 0),
            lab(0.40, 0, 0),
            lab(0.80, 0, 0)
        ]
        let field = try makeField(samples: samples, width: 4, height: 1)
        let result = try measure(field)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 3)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 0)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 3)
        try assertSummariesMatchIndependentTraversal(result, field: field)
    }

    func testNByOneRasterUsesVerticalPairsOnly() throws {
        let samples = try [
            lab(0.10, 0, 0),
            lab(0.30, 0, 0),
            lab(0.60, 0, 0),
            lab(0.90, 0, 0)
        ]
        let field = try makeField(samples: samples, width: 1, height: 4)
        let result = try measure(field)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 0)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 3)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 3)
        try assertSummariesMatchIndependentTraversal(result, field: field)
    }

    func testTwoByTwoRasterVisitsHorizontalBeforeVertical() throws {
        let samples = try [
            lab(0.10, 0.00, 0.00),
            lab(0.20, 0.01, 0.00),
            lab(0.40, 0.00, 0.02),
            lab(0.80, 0.03, 0.04)
        ]
        let field = try makeField(samples: samples, width: 2, height: 2)
        let result = try measure(field)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 2)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 2)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 4)
        try assertSummariesMatchIndependentTraversal(result, field: field)

        let independent = try independentSummaries(field)
        XCTAssertEqual(result.deltaEOK.mean?.bitPattern, independent.deltaEOK.mean?.bitPattern)
        XCTAssertEqual(independent.pairOrder, [
            "0,0-1,0",
            "0,0-0,1",
            "1,0-1,1",
            "0,1-1,1"
        ])
    }

    func testLargerRectangularRasterCountsEachUndirectedPairOnce() throws {
        var samples: [GenerationEngine3OKLab] = []
        for index in 0..<12 {
            samples.append(try lab(Double(index) / 20.0, Double(index) / 50.0, -Double(index) / 40.0))
        }
        let field = try makeField(samples: samples, width: 4, height: 3)
        let result = try measure(field)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, 9)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, 8)
        XCTAssertEqual(result.deltaEOK.totalPairCount, 17)
        XCTAssertEqual(result.absoluteDeltaL.totalPairCount, 17)
        try assertSummariesMatchIndependentTraversal(result, field: field)
        XCTAssertEqual(try independentSummaries(field).pairOrder.count, 17)
        XCTAssertEqual(Set(try independentSummaries(field).pairOrder).count, 17)
    }

    func testRepeatedMeasurementIsDeterministic() throws {
        let field = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0.1, 0), lab(0.3, 0, 0.1), lab(0.4, 0.1, 0.1)],
            width: 2,
            height: 2
        )
        let first = try measure(field)
        let second = try measure(field)
        XCTAssertEqual(first, second)
        XCTAssertEqual(first.deltaEOK.mean?.bitPattern, second.deltaEOK.mean?.bitPattern)
    }

    func testEmptyAndNonEmptySummaryCombinationsAreRejected() throws {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceSummary(
                minimum: 0,
                maximum: 0,
                mean: 0,
                horizontalPairCount: 0,
                verticalPairCount: 0,
                totalPairCount: 0
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceSummary(
                minimum: nil,
                maximum: nil,
                mean: nil,
                horizontalPairCount: 1,
                verticalPairCount: 0,
                totalPairCount: 1
            )
        )
        XCTAssertNoThrow(try GenerationEngine3OKLabDifferenceSummary.empty())
    }

    func testCountOverflowAndInexactDoubleConversionAreRejected() throws {
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceSummary(
                minimum: 0,
                maximum: 1,
                mean: 0.5,
                horizontalPairCount: UInt64.max,
                verticalPairCount: 1,
                totalPairCount: 0
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceMath.exactDoubleCount(
                GenerationEngine3OKLabDifferenceMath.maximumExactDoubleInteger + 1
            )
        )
        XCTAssertEqual(
            try GenerationEngine3OKLabDifferenceMath.exactDoubleCount(
                GenerationEngine3OKLabDifferenceMath.maximumExactDoubleInteger
            ),
            9_007_199_254_740_992
        )
    }

    func testMatchingFieldValidatesAndMismatchedLineageIsRejected() throws {
        let field = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0, 0)],
            width: 2,
            height: 1,
            sourceIdentity: "oklab-difference-a",
            runIdentity: "run-oklab-difference",
            configurationIdentity: "config-oklab-difference",
            oklabPassIdentity: "pass-oklab-raster"
        )
        let result = try measure(field)
        try result.validate(against: field)
        XCTAssertEqual(result.lineage.sourceIdentity, field.lineage.sourceIdentity)
        XCTAssertEqual(result.lineage.runIdentity, field.lineage.runIdentity)
        XCTAssertEqual(result.lineage.configurationIdentity, field.lineage.configurationIdentity)
        XCTAssertEqual(result.lineage.oklabPassIdentity, field.lineage.passIdentity)
        XCTAssertEqual(result.lineage.oklabMeasurementPolicy, field.lineage.measurementPolicy)
        XCTAssertEqual(result.lineage.measurementPolicy.identifier, "ge3.oklab-difference-measurement.v1")

        let otherSource = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0, 0)],
            width: 2,
            height: 1,
            sourceIdentity: "oklab-difference-b",
            runIdentity: "run-oklab-difference",
            configurationIdentity: "config-oklab-difference",
            oklabPassIdentity: "pass-oklab-raster"
        )
        XCTAssertThrowsError(try result.validate(against: otherSource))

        let otherRun = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0, 0)],
            width: 2,
            height: 1,
            sourceIdentity: "oklab-difference-a",
            runIdentity: "run-oklab-difference-other",
            configurationIdentity: "config-oklab-difference",
            oklabPassIdentity: "pass-oklab-raster"
        )
        XCTAssertThrowsError(try result.validate(against: otherRun))

        let otherConfiguration = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0, 0)],
            width: 2,
            height: 1,
            sourceIdentity: "oklab-difference-a",
            runIdentity: "run-oklab-difference",
            configurationIdentity: "config-oklab-difference-other",
            oklabPassIdentity: "pass-oklab-raster"
        )
        XCTAssertThrowsError(try result.validate(against: otherConfiguration))

        let otherPass = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.2, 0, 0)],
            width: 2,
            height: 1,
            sourceIdentity: "oklab-difference-a",
            runIdentity: "run-oklab-difference",
            configurationIdentity: "config-oklab-difference",
            oklabPassIdentity: "pass-oklab-raster-other"
        )
        XCTAssertThrowsError(try result.validate(against: otherPass))
    }

    func testUnapprovedPoliciesAndEmptyPassIdentityAreRejected() throws {
        let field = try makeField(samples: [try lab(0.3, 0, 0)], width: 1, height: 1)
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
                oklabField: field,
                runIdentity: field.lineage.runIdentity,
                configurationIdentity: field.lineage.configurationIdentity,
                passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("pass-oklab-difference"),
                measurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy(
                    identifier: "ge3.oklab-difference-measurement.invalid"
                )
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
                oklabField: field,
                runIdentity: field.lineage.runIdentity,
                configurationIdentity: field.lineage.configurationIdentity,
                passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("")
            )
        )

        let result = try measure(field)
        let wrongOKLabPolicy = GenerationEngine3OKLabDifferenceMeasurementLineage(
            sourceIdentity: result.lineage.sourceIdentity,
            rasterPolicy: result.lineage.rasterPolicy,
            decoderImplementationIdentity: result.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: result.lineage.sourceColourInterpretation,
            runIdentity: result.lineage.runIdentity,
            configurationIdentity: result.lineage.configurationIdentity,
            oklabPassIdentity: result.lineage.oklabPassIdentity,
            oklabMeasurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy(
                identifier: "ge3.oklab-raster-measurement.invalid"
            ),
            passIdentity: result.lineage.passIdentity,
            measurementPolicy: result.lineage.measurementPolicy,
            width: result.lineage.width,
            height: result.lineage.height,
            pixelCount: result.lineage.pixelCount,
            encodedByteCount: result.lineage.encodedByteCount
        )
        XCTAssertThrowsError(
            try GenerationEngine3OKLabDifferenceMeasurements(
                lineage: wrongOKLabPolicy,
                deltaEOK: result.deltaEOK,
                absoluteDeltaL: result.absoluteDeltaL
            )
        )
    }

    func testDifferentSamplesWithCopiedLineageFailValidation() throws {
        let original = try makeField(
            samples: try [lab(0.1, 0, 0), lab(0.4, 0, 0)],
            width: 2,
            height: 1
        )
        let altered = try GenerationEngine3OKLabRasterMeasurements(
            lineage: original.lineage,
            samples: try [lab(0.1, 0, 0), lab(0.9, 0, 0)]
        )
        let result = try measure(original)
        XCTAssertThrowsError(try result.validate(against: altered))
    }

    func testIsolationFromKernelRasterPaletteRegionsAndStudio() throws {
        let source = try readUTF8(measurementSourceURL())
        XCTAssertFalse(source.contains("[Double](repeating:"))
        XCTAssertFalse(source.contains("[[GenerationEngine3OKLab]]"))
        XCTAssertFalse(source.contains("PhysicalPalette"))
        XCTAssertFalse(source.contains("PhysicalRegion"))
        XCTAssertFalse(source.contains("histogram"))
        XCTAssertFalse(source.contains("percentile"))

        let studio = try readUTF8(studioServiceURL())
        XCTAssertFalse(studio.contains("GenerationEngine3OKLabDifferenceMeasurementPass.measure"))
        XCTAssertFalse(studio.contains("ge3.oklab-difference-measurement.v1"))

        let kernel = try readUTF8(kernelSourceURL())
        XCTAssertTrue(kernel.contains("0x1.a649c610130b1p-2"))
        let raster = try readUTF8(rasterSourceURL())
        XCTAssertTrue(raster.contains("ge3.oklab-raster-measurement.v1"))
        XCTAssertFalse(raster.contains("deltaEOK"))
    }

    // MARK: - Helpers

    private func measure(
        _ field: GenerationEngine3OKLabRasterMeasurements
    ) throws -> GenerationEngine3OKLabDifferenceMeasurements {
        try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: field,
            runIdentity: field.lineage.runIdentity,
            configurationIdentity: field.lineage.configurationIdentity,
            passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity("pass-oklab-difference")
        )
    }

    private func makeField(
        samples: [GenerationEngine3OKLab],
        width: Int,
        height: Int,
        sourceIdentity: String = "oklab-difference",
        runIdentity: String = "run-oklab-difference",
        configurationIdentity: String = "config-oklab-difference",
        oklabPassIdentity: String = "pass-oklab-raster"
    ) throws -> GenerationEngine3OKLabRasterMeasurements {
        let lineage = GenerationEngine3OKLabRasterMeasurementLineage(
            sourceIdentity: GenerationEngine3SourceIdentity(sourceIdentity),
            rasterPolicy: .physicalRasterV1,
            decoderImplementationIdentity: "test-oklab-difference-fixture",
            sourceColourInterpretation: .untaggedSRGB,
            runIdentity: GenerationEngine3RunIdentity(runIdentity),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configurationIdentity),
            passIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity(oklabPassIdentity),
            measurementPolicy: .oklabRasterMeasurementV1,
            width: width,
            height: height,
            pixelCount: samples.count,
            encodedByteCount: 32
        )
        return try GenerationEngine3OKLabRasterMeasurements(lineage: lineage, samples: samples)
    }

    private func lab(_ L: Double, _ a: Double, _ b: Double) throws -> GenerationEngine3OKLab {
        try GenerationEngine3OKLab(L: L, a: a, b: b)
    }

    private func independentDeltaEOK(
        _ first: GenerationEngine3OKLab,
        _ second: GenerationEngine3OKLab
    ) -> Double {
        let dL = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.L, second.L)
        let da = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.a, second.a)
        let db = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.b, second.b)
        let dL2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(dL, dL)
        let da2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(da, da)
        let db2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(db, db)
        let sum01 = GenerationEngine3PhysicalRasterMath.roundedAdd(dL2, da2)
        let sum = GenerationEngine3PhysicalRasterMath.roundedAdd(sum01, db2)
        let value = sum.squareRoot()
        return value == 0 ? 0 : value
    }

    private func independentAbsoluteDeltaL(
        _ first: GenerationEngine3OKLab,
        _ second: GenerationEngine3OKLab
    ) -> Double {
        let value = abs(GenerationEngine3PhysicalRasterMath.roundedSubtract(first.L, second.L))
        return value == 0 ? 0 : value
    }

    private func assertDelta(
        _ first: GenerationEngine3OKLab,
        _ second: GenerationEngine3OKLab,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        XCTAssertEqual(
            try GenerationEngine3OKLabDifferenceMath.deltaEOK(from: first, to: second).bitPattern,
            independentDeltaEOK(first, second).bitPattern,
            file: file,
            line: line
        )
        XCTAssertEqual(
            try GenerationEngine3OKLabDifferenceMath.absoluteDeltaL(from: first, to: second).bitPattern,
            independentAbsoluteDeltaL(first, second).bitPattern,
            file: file,
            line: line
        )
    }

    private func independentSummaries(
        _ field: GenerationEngine3OKLabRasterMeasurements
    ) throws -> (
        deltaEOK: (minimum: Double?, maximum: Double?, mean: Double?, horizontal: UInt64, vertical: UInt64, total: UInt64),
        absoluteDeltaL: (minimum: Double?, maximum: Double?, mean: Double?, horizontal: UInt64, vertical: UInt64, total: UInt64),
        pairOrder: [String]
    ) {
        var deltaEValues: [Double] = []
        var deltaLValues: [Double] = []
        var horizontal: UInt64 = 0
        var vertical: UInt64 = 0
        var pairOrder: [String] = []

        for y in 0..<field.height {
            for x in 0..<field.width {
                let current = try field.sample(x: x, y: y)
                if x + 1 < field.width {
                    let right = try field.sample(x: x + 1, y: y)
                    deltaEValues.append(independentDeltaEOK(current, right))
                    deltaLValues.append(independentAbsoluteDeltaL(current, right))
                    horizontal += 1
                    pairOrder.append("\(x),\(y)-\(x + 1),\(y)")
                }
                if y + 1 < field.height {
                    let below = try field.sample(x: x, y: y + 1)
                    deltaEValues.append(independentDeltaEOK(current, below))
                    deltaLValues.append(independentAbsoluteDeltaL(current, below))
                    vertical += 1
                    pairOrder.append("\(x),\(y)-\(x),\(y + 1)")
                }
            }
        }

        return (
            summarise(deltaEValues, horizontal: horizontal, vertical: vertical),
            summarise(deltaLValues, horizontal: horizontal, vertical: vertical),
            pairOrder
        )
    }

    private func summarise(
        _ values: [Double],
        horizontal: UInt64,
        vertical: UInt64
    ) -> (minimum: Double?, maximum: Double?, mean: Double?, horizontal: UInt64, vertical: UInt64, total: UInt64) {
        let total = horizontal + vertical
        guard !values.isEmpty else {
            return (nil, nil, nil, horizontal, vertical, total)
        }
        var minimum = values[0]
        var maximum = values[0]
        var sum = 0.0
        for value in values {
            if value < minimum { minimum = value }
            if value > maximum { maximum = value }
            sum = GenerationEngine3PhysicalRasterMath.roundedAdd(sum, value)
        }
        let mean = GenerationEngine3PhysicalRasterMath.roundedDivide(sum, Double(total))
        return (minimum, maximum, mean == 0 ? 0 : mean, horizontal, vertical, total)
    }

    private func assertSummariesMatchIndependentTraversal(
        _ result: GenerationEngine3OKLabDifferenceMeasurements,
        field: GenerationEngine3OKLabRasterMeasurements,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let independent = try independentSummaries(field)
        XCTAssertEqual(result.deltaEOK.minimum?.bitPattern, independent.deltaEOK.minimum?.bitPattern, file: file, line: line)
        XCTAssertEqual(result.deltaEOK.maximum?.bitPattern, independent.deltaEOK.maximum?.bitPattern, file: file, line: line)
        XCTAssertEqual(result.deltaEOK.mean?.bitPattern, independent.deltaEOK.mean?.bitPattern, file: file, line: line)
        XCTAssertEqual(result.deltaEOK.horizontalPairCount, independent.deltaEOK.horizontal, file: file, line: line)
        XCTAssertEqual(result.deltaEOK.verticalPairCount, independent.deltaEOK.vertical, file: file, line: line)
        XCTAssertEqual(result.deltaEOK.totalPairCount, independent.deltaEOK.total, file: file, line: line)
        XCTAssertEqual(result.absoluteDeltaL.minimum?.bitPattern, independent.absoluteDeltaL.minimum?.bitPattern, file: file, line: line)
        XCTAssertEqual(result.absoluteDeltaL.maximum?.bitPattern, independent.absoluteDeltaL.maximum?.bitPattern, file: file, line: line)
        XCTAssertEqual(result.absoluteDeltaL.mean?.bitPattern, independent.absoluteDeltaL.mean?.bitPattern, file: file, line: line)
        XCTAssertEqual(try XCTUnwrap(result.deltaEOK.minimum) <= XCTUnwrap(result.deltaEOK.maximum), true, file: file, line: line)
    }

    private func assertEmpty(
        _ summary: GenerationEngine3OKLabDifferenceSummary,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertNil(summary.minimum, file: file, line: line)
        XCTAssertNil(summary.maximum, file: file, line: line)
        XCTAssertNil(summary.mean, file: file, line: line)
        XCTAssertEqual(summary.horizontalPairCount, 0, file: file, line: line)
        XCTAssertEqual(summary.verticalPairCount, 0, file: file, line: line)
        XCTAssertEqual(summary.totalPairCount, 0, file: file, line: line)
    }

    private func measurementSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabDifferenceMeasurement.swift"
        )
    }

    private func rasterSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/VisualAnalysis/GenerationEngine3OKLabRasterMeasurement.swift"
        )
    }

    private func kernelSourceURL() -> URL {
        workspaceRoot().appendingPathComponent(
            "Jeska Studio/Engines/GenerationEngine3/Numerics/GenerationEngine3OKLabMath.swift"
        )
    }

    private func studioServiceURL() -> URL {
        workspaceRoot().appendingPathComponent("Jeska Studio/Services/GenerationEngine3StudioService.swift")
    }

    private func workspaceRoot() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private func readUTF8(_ url: URL) throws -> String {
        let fd = open(url.path, O_RDONLY)
        guard fd >= 0 else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        defer { close(fd) }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while true {
            let count = read(fd, &buffer, buffer.count)
            if count == 0 { break }
            guard count > 0 else {
                throw CocoaError(.fileReadUnknown)
            }
            data.append(buffer, count: count)
        }
        guard let source = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
        return source
    }
}
