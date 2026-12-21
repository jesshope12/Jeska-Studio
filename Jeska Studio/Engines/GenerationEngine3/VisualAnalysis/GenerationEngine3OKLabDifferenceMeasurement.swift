//
//  GenerationEngine3OKLabDifferenceMeasurement.swift
//  Jeska Studio
//
//  Generation Engine 3 — ΔE_OK and absolute tonal-difference measurements.
//
//  Reads the accepted immutable OKLab raster field. Does not store pair
//  measurements, classify tones, simplify palettes, or rebuild regions.
//

import Foundation

/// Immutable identity of the approved OKLab difference-measurement contract.
nonisolated struct GenerationEngine3OKLabDifferenceMeasurementPolicy: Sendable, Hashable, Codable {
    let identifier: String

    static let oklabDifferenceMeasurementV1 = GenerationEngine3OKLabDifferenceMeasurementPolicy(
        identifier: "ge3.oklab-difference-measurement.v1"
    )
}

/// Stable identity of one intentional OKLab difference-measurement pass.
///
/// Callers supply a deterministic raw value. This type never invents UUIDs,
/// timestamps, or process-order identifiers.
nonisolated struct GenerationEngine3OKLabDifferenceMeasurementPassIdentity: Hashable, Sendable, Codable, Comparable {
    private let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    var isEmpty: Bool { rawValue.isEmpty }

    static func < (
        lhs: GenerationEngine3OKLabDifferenceMeasurementPassIdentity,
        rhs: GenerationEngine3OKLabDifferenceMeasurementPassIdentity
    ) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Lineage binding from one difference result to the OKLab field it read.
nonisolated struct GenerationEngine3OKLabDifferenceMeasurementLineage: Sendable, Hashable {
    let sourceIdentity: GenerationEngine3SourceIdentity
    let rasterPolicy: GenerationEngine3RasterInterpretationPolicy
    let decoderImplementationIdentity: String
    let sourceColourInterpretation: GenerationEngine3SourceColourInterpretation
    let runIdentity: GenerationEngine3RunIdentity
    let configurationIdentity: GenerationEngine3ConfigurationIdentity
    let oklabPassIdentity: GenerationEngine3OKLabRasterMeasurementPassIdentity
    let oklabMeasurementPolicy: GenerationEngine3OKLabRasterMeasurementPolicy
    let passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity
    let measurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy
    let width: Int
    let height: Int
    let pixelCount: Int
    let encodedByteCount: Int
}

/// Immutable min/max/mean summary for one difference metric.
///
/// Empty pair sets leave minimum, maximum and mean absent. Zero is not
/// substituted for an absent summary.
nonisolated struct GenerationEngine3OKLabDifferenceSummary: Sendable, Hashable {
    let minimum: Double?
    let maximum: Double?
    let mean: Double?
    let horizontalPairCount: UInt64
    let verticalPairCount: UInt64
    let totalPairCount: UInt64

    init(
        minimum: Double?,
        maximum: Double?,
        mean: Double?,
        horizontalPairCount: UInt64,
        verticalPairCount: UInt64,
        totalPairCount: UInt64
    ) throws {
        try Self.validate(
            minimum: minimum,
            maximum: maximum,
            mean: mean,
            horizontalPairCount: horizontalPairCount,
            verticalPairCount: verticalPairCount,
            totalPairCount: totalPairCount
        )
        self.minimum = minimum.map(GenerationEngine3OKLabDifferenceMath.canonicalZero)
        self.maximum = maximum.map(GenerationEngine3OKLabDifferenceMath.canonicalZero)
        self.mean = mean.map(GenerationEngine3OKLabDifferenceMath.canonicalZero)
        self.horizontalPairCount = horizontalPairCount
        self.verticalPairCount = verticalPairCount
        self.totalPairCount = totalPairCount
    }

    static func empty() throws -> GenerationEngine3OKLabDifferenceSummary {
        try GenerationEngine3OKLabDifferenceSummary(
            minimum: nil,
            maximum: nil,
            mean: nil,
            horizontalPairCount: 0,
            verticalPairCount: 0,
            totalPairCount: 0
        )
    }

    static func validate(
        minimum: Double?,
        maximum: Double?,
        mean: Double?,
        horizontalPairCount: UInt64,
        verticalPairCount: UInt64,
        totalPairCount: UInt64
    ) throws {
        let summed = horizontalPairCount.addingReportingOverflow(verticalPairCount)
        guard !summed.overflow, summed.partialValue == totalPairCount else {
            throw differenceFailure(
                "OKLab difference measurement pair counts are inconsistent or overflowed."
            )
        }
        _ = try GenerationEngine3OKLabDifferenceMath.exactDoubleCount(totalPairCount)

        if totalPairCount == 0 {
            guard minimum == nil, maximum == nil, mean == nil,
                  horizontalPairCount == 0, verticalPairCount == 0
            else {
                throw differenceFailure(
                    "OKLab difference measurement empty summaries must omit minimum, maximum and mean."
                )
            }
            return
        }

        guard let minimum, let maximum, let mean else {
            throw differenceFailure(
                "OKLab difference measurement non-empty summaries require minimum, maximum and mean."
            )
        }
        guard minimum.isFinite, maximum.isFinite, mean.isFinite else {
            throw differenceFailure(
                "OKLab difference measurement summaries must be finite."
            )
        }
        guard minimum <= maximum else {
            throw differenceFailure(
                "OKLab difference measurement minimum exceeds maximum."
            )
        }
        guard minimum >= 0, maximum >= 0, mean >= 0 else {
            throw differenceFailure(
                "OKLab difference measurement summaries must be non-negative."
            )
        }
    }
}

/// Pairwise binary64 ΔE_OK and absolute ΔL authority.
nonisolated enum GenerationEngine3OKLabDifferenceMath {
    static let maximumExactDoubleInteger: UInt64 = 9_007_199_254_740_992

    static func deltaEOK(
        from first: GenerationEngine3OKLab,
        to second: GenerationEngine3OKLab
    ) throws -> Double {
        try requireFinite(first)
        try requireFinite(second)

        let dL = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.L, second.L)
        let da = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.a, second.a)
        let db = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.b, second.b)
        try requireFinite(dL, da, db)

        let dL2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(dL, dL)
        let da2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(da, da)
        let db2 = GenerationEngine3PhysicalRasterMath.roundedMultiply(db, db)
        try requireFinite(dL2, da2, db2)

        let sum01 = GenerationEngine3PhysicalRasterMath.roundedAdd(dL2, da2)
        try requireFinite(sum01)
        let sum = GenerationEngine3PhysicalRasterMath.roundedAdd(sum01, db2)
        guard sum.isFinite, sum >= 0 else {
            throw differenceFailure(
                "OKLab difference measurement sum of squares is invalid."
            )
        }

        let deltaEOK = sum.squareRoot()
        guard deltaEOK.isFinite, deltaEOK >= 0 else {
            throw differenceFailure(
                "OKLab difference measurement square-root result is invalid."
            )
        }
        return canonicalZero(deltaEOK)
    }

    static func absoluteDeltaL(
        from first: GenerationEngine3OKLab,
        to second: GenerationEngine3OKLab
    ) throws -> Double {
        try requireFinite(first)
        try requireFinite(second)
        let deltaL = GenerationEngine3PhysicalRasterMath.roundedSubtract(first.L, second.L)
        let absolute = abs(deltaL)
        guard deltaL.isFinite, absolute.isFinite else {
            throw differenceFailure(
                "OKLab difference measurement absolute ΔL is invalid."
            )
        }
        return canonicalZero(absolute)
    }

    static func exactDoubleCount(_ count: UInt64) throws -> Double {
        guard count <= maximumExactDoubleInteger else {
            throw differenceFailure(
                "OKLab difference measurement pair count exceeds exact binary64 integer conversion."
            )
        }
        return Double(count)
    }

    static func canonicalZero(_ value: Double) -> Double {
        value == 0 ? 0 : value
    }

    private static func requireFinite(_ sample: GenerationEngine3OKLab) throws {
        try requireFinite(sample.L, sample.a, sample.b)
    }

    private static func requireFinite(_ values: Double...) throws {
        guard values.allSatisfy(\.isFinite) else {
            throw differenceFailure(
                "OKLab difference measurement requires finite binary64 values."
            )
        }
    }
}

/// Immutable ΔE_OK and absolute ΔL summaries for one OKLab raster field.
nonisolated struct GenerationEngine3OKLabDifferenceMeasurements: Sendable, Hashable {
    let lineage: GenerationEngine3OKLabDifferenceMeasurementLineage
    let deltaEOK: GenerationEngine3OKLabDifferenceSummary
    let absoluteDeltaL: GenerationEngine3OKLabDifferenceSummary

    init(
        lineage: GenerationEngine3OKLabDifferenceMeasurementLineage,
        deltaEOK: GenerationEngine3OKLabDifferenceSummary,
        absoluteDeltaL: GenerationEngine3OKLabDifferenceSummary
    ) throws {
        try Self.validate(lineage: lineage, deltaEOK: deltaEOK, absoluteDeltaL: absoluteDeltaL)
        self.lineage = lineage
        self.deltaEOK = deltaEOK
        self.absoluteDeltaL = absoluteDeltaL
    }

    /// Rejects a result that does not describe `oklabField`.
    ///
    /// Validation compares the complete upstream lineage and then recomputes
    /// the summaries from `oklabField`. The result does not retain a second
    /// copy of the OKLab samples.
    func validate(against oklabField: GenerationEngine3OKLabRasterMeasurements) throws {
        try Self.validateLineage(lineage, against: oklabField)
        try Self.validate(lineage: lineage, deltaEOK: deltaEOK, absoluteDeltaL: absoluteDeltaL)
        let recomputed = try GenerationEngine3OKLabDifferenceMeasurementPass.measure(
            oklabField: oklabField,
            runIdentity: lineage.runIdentity,
            configurationIdentity: lineage.configurationIdentity,
            passIdentity: lineage.passIdentity,
            measurementPolicy: lineage.measurementPolicy,
            validatingExistingResult: false
        )
        guard recomputed.deltaEOK == deltaEOK, recomputed.absoluteDeltaL == absoluteDeltaL else {
            throw differenceFailure(
                "OKLab difference measurement summaries do not match the supplied OKLab field."
            )
        }
    }

    static func validateLineage(
        _ lineage: GenerationEngine3OKLabDifferenceMeasurementLineage,
        against oklabField: GenerationEngine3OKLabRasterMeasurements
    ) throws {
        let field = oklabField.lineage
        guard lineage.sourceIdentity == field.sourceIdentity,
              lineage.rasterPolicy == field.rasterPolicy,
              lineage.decoderImplementationIdentity == field.decoderImplementationIdentity,
              lineage.sourceColourInterpretation == field.sourceColourInterpretation,
              lineage.runIdentity == field.runIdentity,
              lineage.configurationIdentity == field.configurationIdentity,
              lineage.oklabPassIdentity == field.passIdentity,
              lineage.oklabMeasurementPolicy == field.measurementPolicy,
              lineage.encodedByteCount == field.encodedByteCount
        else {
            throw differenceFailure(
                "OKLab difference measurement lineage does not match the OKLab field."
            )
        }
        guard lineage.width == field.width,
              lineage.height == field.height,
              lineage.pixelCount == field.pixelCount,
              lineage.pixelCount == oklabField.pixelCount
        else {
            throw differenceFailure(
                "OKLab difference measurement dimensions do not match the OKLab field."
            )
        }
        guard lineage.measurementPolicy == .oklabDifferenceMeasurementV1,
              lineage.oklabMeasurementPolicy == .oklabRasterMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1,
              !lineage.passIdentity.isEmpty
        else {
            throw differenceFailure(
                "OKLab difference measurement requires the approved policies and a pass identity."
            )
        }
    }

    private static func validate(
        lineage: GenerationEngine3OKLabDifferenceMeasurementLineage,
        deltaEOK: GenerationEngine3OKLabDifferenceSummary,
        absoluteDeltaL: GenerationEngine3OKLabDifferenceSummary
    ) throws {
        guard lineage.measurementPolicy == .oklabDifferenceMeasurementV1,
              lineage.oklabMeasurementPolicy == .oklabRasterMeasurementV1,
              lineage.rasterPolicy == .physicalRasterV1,
              !lineage.passIdentity.isEmpty
        else {
            throw differenceFailure(
                "OKLab difference measurement requires the approved policies and a pass identity."
            )
        }
        let expectedPixels = lineage.width.multipliedReportingOverflow(by: lineage.height)
        guard lineage.width > 0, lineage.height > 0,
              !expectedPixels.overflow,
              expectedPixels.partialValue == lineage.pixelCount
        else {
            throw differenceFailure(
                "OKLab difference measurement dimensions and pixel count are inconsistent."
            )
        }
        try GenerationEngine3OKLabDifferenceSummary.validate(
            minimum: deltaEOK.minimum,
            maximum: deltaEOK.maximum,
            mean: deltaEOK.mean,
            horizontalPairCount: deltaEOK.horizontalPairCount,
            verticalPairCount: deltaEOK.verticalPairCount,
            totalPairCount: deltaEOK.totalPairCount
        )
        try GenerationEngine3OKLabDifferenceSummary.validate(
            minimum: absoluteDeltaL.minimum,
            maximum: absoluteDeltaL.maximum,
            mean: absoluteDeltaL.mean,
            horizontalPairCount: absoluteDeltaL.horizontalPairCount,
            verticalPairCount: absoluteDeltaL.verticalPairCount,
            totalPairCount: absoluteDeltaL.totalPairCount
        )
        guard deltaEOK.horizontalPairCount == absoluteDeltaL.horizontalPairCount,
              deltaEOK.verticalPairCount == absoluteDeltaL.verticalPairCount,
              deltaEOK.totalPairCount == absoluteDeltaL.totalPairCount
        else {
            throw differenceFailure(
                "OKLab difference measurement metric pair counts must match."
            )
        }
        let expectedHorizontal = try expectedPairCount(lineage.height, lineage.width - 1)
        let expectedVertical = try expectedPairCount(lineage.width, lineage.height - 1)
        guard deltaEOK.horizontalPairCount == expectedHorizontal,
              deltaEOK.verticalPairCount == expectedVertical
        else {
            throw differenceFailure(
                "OKLab difference measurement pair counts do not match the raster dimensions."
            )
        }
    }

    private static func expectedPairCount(_ first: Int, _ second: Int) throws -> UInt64 {
        guard first >= 0, second >= 0 else { return 0 }
        let product = first.multipliedReportingOverflow(by: second)
        guard !product.overflow, let count = UInt64(exactly: product.partialValue) else {
            throw differenceFailure(
                "OKLab difference measurement pair count overflowed."
            )
        }
        return count
    }
}

/// Visual Analysis pass that summarises orthogonal OKLab neighbour differences.
///
/// Traversal is row-major. Each pixel processes its right neighbour, then its
/// below neighbour. Pair values are accumulated and discarded.
nonisolated enum GenerationEngine3OKLabDifferenceMeasurementPass {
    static let owningDomain: GenerationEngine3Domain = .visualAnalysis

    static func measure(
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity,
        measurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy = .oklabDifferenceMeasurementV1
    ) throws -> GenerationEngine3OKLabDifferenceMeasurements {
        try measure(
            oklabField: oklabField,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: passIdentity,
            measurementPolicy: measurementPolicy,
            validatingExistingResult: true
        )
    }

    fileprivate static func measure(
        oklabField: GenerationEngine3OKLabRasterMeasurements,
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        passIdentity: GenerationEngine3OKLabDifferenceMeasurementPassIdentity,
        measurementPolicy: GenerationEngine3OKLabDifferenceMeasurementPolicy,
        validatingExistingResult: Bool
    ) throws -> GenerationEngine3OKLabDifferenceMeasurements {
        guard measurementPolicy == .oklabDifferenceMeasurementV1 else {
            throw differenceFailure(
                "OKLab difference measurement requires policy ge3.oklab-difference-measurement.v1."
            )
        }
        guard !passIdentity.isEmpty else {
            throw differenceFailure(
                "OKLab difference measurement requires a non-empty pass identity."
            )
        }
        guard oklabField.lineage.measurementPolicy == .oklabRasterMeasurementV1,
              oklabField.lineage.rasterPolicy == .physicalRasterV1
        else {
            throw differenceFailure(
                "OKLab difference measurement requires the approved OKLab raster field."
            )
        }
        guard runIdentity == oklabField.lineage.runIdentity,
              configurationIdentity == oklabField.lineage.configurationIdentity
        else {
            throw differenceFailure(
                "OKLab difference measurement run and configuration identities must match the OKLab field."
            )
        }

        let width = oklabField.width
        let height = oklabField.height
        let expectedPixels = width.multipliedReportingOverflow(by: height)
        guard width > 0, height > 0,
              !expectedPixels.overflow,
              expectedPixels.partialValue == oklabField.pixelCount,
              oklabField.samples.count == oklabField.pixelCount
        else {
            throw differenceFailure(
                "OKLab difference measurement requires a complete OKLab raster field."
            )
        }

        var deltaEOK = MetricAccumulator()
        var absoluteDeltaL = MetricAccumulator()

        for y in 0..<height {
            for x in 0..<width {
                let current = try sample(oklabField, x: x, y: y)
                if x + 1 < width {
                    let right = try sample(oklabField, x: x + 1, y: y)
                    try deltaEOK.include(
                        try GenerationEngine3OKLabDifferenceMath.deltaEOK(from: current, to: right),
                        direction: .horizontal
                    )
                    try absoluteDeltaL.include(
                        try GenerationEngine3OKLabDifferenceMath.absoluteDeltaL(from: current, to: right),
                        direction: .horizontal
                    )
                }
                if y + 1 < height {
                    let below = try sample(oklabField, x: x, y: y + 1)
                    try deltaEOK.include(
                        try GenerationEngine3OKLabDifferenceMath.deltaEOK(from: current, to: below),
                        direction: .vertical
                    )
                    try absoluteDeltaL.include(
                        try GenerationEngine3OKLabDifferenceMath.absoluteDeltaL(from: current, to: below),
                        direction: .vertical
                    )
                }
            }
        }

        let lineage = GenerationEngine3OKLabDifferenceMeasurementLineage(
            sourceIdentity: oklabField.lineage.sourceIdentity,
            rasterPolicy: oklabField.lineage.rasterPolicy,
            decoderImplementationIdentity: oklabField.lineage.decoderImplementationIdentity,
            sourceColourInterpretation: oklabField.lineage.sourceColourInterpretation,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            oklabPassIdentity: oklabField.lineage.passIdentity,
            oklabMeasurementPolicy: oklabField.lineage.measurementPolicy,
            passIdentity: passIdentity,
            measurementPolicy: measurementPolicy,
            width: width,
            height: height,
            pixelCount: oklabField.pixelCount,
            encodedByteCount: oklabField.lineage.encodedByteCount
        )
        let measurements = try GenerationEngine3OKLabDifferenceMeasurements(
            lineage: lineage,
            deltaEOK: try deltaEOK.summary(),
            absoluteDeltaL: try absoluteDeltaL.summary()
        )
        if validatingExistingResult {
            try measurements.validate(against: oklabField)
        }
        return measurements
    }

    private static func sample(
        _ field: GenerationEngine3OKLabRasterMeasurements,
        x: Int,
        y: Int
    ) throws -> GenerationEngine3OKLab {
        do {
            return try field.sample(x: x, y: y)
        } catch {
            throw differenceFailure(
                "OKLab difference measurement sample access failed closed."
            )
        }
    }
}

private enum PairDirection {
    case horizontal
    case vertical
}

private struct MetricAccumulator {
    private var horizontalPairCount: UInt64 = 0
    private var verticalPairCount: UInt64 = 0
    private var totalPairCount: UInt64 = 0
    private var minimum: Double?
    private var maximum: Double?
    private var sum: Double = 0

    mutating func include(_ value: Double, direction: PairDirection) throws {
        guard value.isFinite, value >= 0 else {
            throw differenceFailure(
                "OKLab difference measurement produced a non-finite pair value."
            )
        }
        switch direction {
        case .horizontal:
            horizontalPairCount = try increment(horizontalPairCount)
        case .vertical:
            verticalPairCount = try increment(verticalPairCount)
        }
        totalPairCount = try increment(totalPairCount)

        if let currentMinimum = minimum {
            if value < currentMinimum {
                minimum = value
            }
        } else {
            minimum = value
        }
        if let currentMaximum = maximum {
            if value > currentMaximum {
                maximum = value
            }
        } else {
            maximum = value
        }

        let next = GenerationEngine3PhysicalRasterMath.roundedAdd(sum, value)
        guard next.isFinite else {
            throw differenceFailure(
                "OKLab difference measurement mean accumulation overflowed."
            )
        }
        sum = next
    }

    func summary() throws -> GenerationEngine3OKLabDifferenceSummary {
        if totalPairCount == 0 {
            return try .empty()
        }
        let count = try GenerationEngine3OKLabDifferenceMath.exactDoubleCount(totalPairCount)
        let mean = GenerationEngine3PhysicalRasterMath.roundedDivide(sum, count)
        guard mean.isFinite else {
            throw differenceFailure(
                "OKLab difference measurement mean is invalid."
            )
        }
        return try GenerationEngine3OKLabDifferenceSummary(
            minimum: minimum,
            maximum: maximum,
            mean: mean,
            horizontalPairCount: horizontalPairCount,
            verticalPairCount: verticalPairCount,
            totalPairCount: totalPairCount
        )
    }

    private func increment(_ value: UInt64) throws -> UInt64 {
        let summed = value.addingReportingOverflow(1)
        guard !summed.overflow else {
            throw differenceFailure(
                "OKLab difference measurement pair count overflowed."
            )
        }
        return summed.partialValue
    }
}

nonisolated private func differenceFailure(_ detail: String) -> GenerationEngine3ContractError {
    GenerationEngine3ContractError(
        domain: .visualAnalysis,
        kind: .contractUnmet,
        detail: detail
    )
}
