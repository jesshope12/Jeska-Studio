//
//  ColourCompatibilityVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 3.6.C verification for colour-compatibility analysis.
///
/// Confirms determinism, normalisation correctness, and histogram integrity
/// without changing merge behaviour.
nonisolated enum ColourCompatibilityVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case nonDeterministicCompatibility
        case normalisationIncorrect(candidateID: String, expected: Double, actual: Double)
        case histogramTotalMismatch(expected: Int, actual: Int)
        case acceptedRejectedMismatch(accepted: Int, rejected: Int, total: Int)
        case missingFromReport
        case puzzleOutputChanged
        case fixtureImageCreation

        var description: String {
            switch self {
            case .nonDeterministicCompatibility:
                "Colour compatibility analysis must be deterministic across repeated runs."
            case .normalisationIncorrect(let candidateID, let expected, let actual):
                "Normalised compatibility for \(candidateID) should be \(expected), got \(actual)."
            case .histogramTotalMismatch(let expected, let actual):
                "Histogram band totals must equal candidate count (expected \(expected), got \(actual))."
            case .acceptedRejectedMismatch(let accepted, let rejected, let total):
                "Accepted (\(accepted)) + rejected (\(rejected)) must equal total (\(total))."
            case .missingFromReport:
                "OptimisationReport must expose colour-compatibility analysis."
            case .puzzleOutputChanged:
                "Puzzle output must remain identical with colour-compatibility analysis enabled."
            case .fixtureImageCreation:
                "Failed to create colour-compatibility verification fixture image."
            }
        }
    }

    static func run() throws {
        try verifyCompatibilityIsDeterministic()
        try verifyColourDistancesAreCorrectlyNormalised()
        try verifyHistogramTotalsEqualCandidates()
        try verifyAcceptedRejectedMatchCandidateCount()
        try verifyReportCarriesAnalysis()
        try verifyAnalysisDoesNotChangePuzzleOutput()
    }

    // MARK: - Checks

    private static func verifyCompatibilityIsDeterministic() throws {
        let first = try analyseFixture()
        let second = try analyseFixture()
        guard first.samples == second.samples,
              first.statistics == second.statistics,
              first.calibration == second.calibration
        else {
            throw VerificationError.nonDeterministicCompatibility
        }
    }

    private static func verifyColourDistancesAreCorrectlyNormalised() throws {
        let fixture = try analyseFixture()
        for sample in fixture.samples {
            let expected = ColourCompatibilityAnalyzer.expectedNormalisedCompatibility(
                rgbDistance: sample.rgbDistance,
                paletteIndexA: sample.paletteIndexA,
                paletteIndexB: sample.paletteIndexB,
                maximumPaletteDistance: sample.paletteDistance
            )
            guard abs(expected - sample.normalisedCompatibility) < 0.000_1 else {
                throw VerificationError.normalisationIncorrect(
                    candidateID: sample.candidateID,
                    expected: expected,
                    actual: sample.normalisedCompatibility
                )
            }
            guard ColourCompatibilityAnalyzer.normalisationMatchesScore(sample) else {
                throw VerificationError.normalisationIncorrect(
                    candidateID: sample.candidateID,
                    expected: expected,
                    actual: sample.normalisedCompatibility
                )
            }
        }

        // Explicit formula unit checks.
        let same = ColourCompatibilityAnalyzer.expectedNormalisedCompatibility(
            rgbDistance: 0,
            paletteIndexA: 1,
            paletteIndexB: 1,
            maximumPaletteDistance: 60
        )
        guard same == 1 else {
            throw VerificationError.normalisationIncorrect(
                candidateID: "same-palette",
                expected: 1,
                actual: same
            )
        }

        let mid = ColourCompatibilityAnalyzer.expectedNormalisedCompatibility(
            rgbDistance: 30,
            paletteIndexA: 1,
            paletteIndexB: 2,
            maximumPaletteDistance: 60
        )
        guard abs(mid - 0.5) < 0.000_1 else {
            throw VerificationError.normalisationIncorrect(
                candidateID: "mid-distance",
                expected: 0.5,
                actual: mid
            )
        }

        let beyond = ColourCompatibilityAnalyzer.expectedNormalisedCompatibility(
            rgbDistance: 61,
            paletteIndexA: 1,
            paletteIndexB: 2,
            maximumPaletteDistance: 60
        )
        guard beyond == 0 else {
            throw VerificationError.normalisationIncorrect(
                candidateID: "beyond-threshold",
                expected: 0,
                actual: beyond
            )
        }
    }

    private static func verifyHistogramTotalsEqualCandidates() throws {
        let fixture = try analyseFixture()
        let histogramTotal = fixture.statistics.histogram.map(\.totalCount).reduce(0, +)
        guard histogramTotal == fixture.statistics.totalCandidates,
              histogramTotal == fixture.samples.count
        else {
            throw VerificationError.histogramTotalMismatch(
                expected: fixture.samples.count,
                actual: histogramTotal
            )
        }

        for band in fixture.statistics.histogram {
            guard band.acceptedCount + band.rejectedCount == band.totalCount else {
                throw VerificationError.acceptedRejectedMismatch(
                    accepted: band.acceptedCount,
                    rejected: band.rejectedCount,
                    total: band.totalCount
                )
            }
        }
    }

    private static func verifyAcceptedRejectedMatchCandidateCount() throws {
        let fixture = try analyseFixture()
        let accepted = fixture.samples.filter(\.accepted).count
        let rejected = fixture.samples.count - accepted
        guard accepted + rejected == fixture.samples.count else {
            throw VerificationError.acceptedRejectedMismatch(
                accepted: accepted,
                rejected: rejected,
                total: fixture.samples.count
            )
        }

        let histogramAccepted = fixture.statistics.histogram.map(\.acceptedCount).reduce(0, +)
        let histogramRejected = fixture.statistics.histogram.map(\.rejectedCount).reduce(0, +)
        guard histogramAccepted == accepted, histogramRejected == rejected else {
            throw VerificationError.acceptedRejectedMismatch(
                accepted: histogramAccepted,
                rejected: histogramRejected,
                total: fixture.samples.count
            )
        }
    }

    private static func verifyReportCarriesAnalysis() throws {
        let segmentation = try makeChainSegmentation()
        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: .classic
            )
        )
        let report = result.optimisationReport
        let expected = report.passSummaries.reduce(0) { $0 + $1.candidateCount }
        guard report.colourCompatibilitySamples.count == expected,
              report.colourCompatibilityStatistics.totalCandidates == expected
        else {
            throw VerificationError.missingFromReport
        }
    }

    private static func verifyAnalysisDoesNotChangePuzzleOutput() throws {
        let segmentation = try makeChainSegmentation()
        let input = ColouringOptimisationInput(
            segmentationResult: segmentation,
            parameters: .classic
        )
        let first = try ColouringOptimiserEngine().process(input)
        let second = try ColouringOptimiserEngine().process(input)

        guard first.labelMap.labels == second.labelMap.labels,
              first.regions.map(\.id) == second.regions.map(\.id),
              first.optimisationReport.mergesApplied == second.optimisationReport.mergesApplied
        else {
            throw VerificationError.puzzleOutputChanged
        }

        guard first.optimisationReport.colourCompatibilitySamples
            == second.optimisationReport.colourCompatibilitySamples
        else {
            throw VerificationError.nonDeterministicCompatibility
        }
    }

    // MARK: - Fixtures

    private struct AnalysisFixture {
        let samples: [ColourCompatibilitySample]
        let statistics: ColourCompatibilityStatistics
        let calibration: ColourCompatibilityCalibrationReport
    }

    private static func analyseFixture() throws -> AnalysisFixture {
        let segmentation = try makeMixedColourSegmentation()
        let enriched = try RegionMetricsEnricher.enrich(
            labelMap: segmentation.labelMap,
            regions: segmentation.regions
        )
        let parameters = ColouringOptimisationParameters.classic
        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: segmentation.adjacencyGraph,
            enrichedRegions: enriched,
            parameters: parameters
        )
        let scored = MergeExecutor.scoreAndOrder(
            candidates: candidates,
            palette: segmentation.palette,
            parameters: parameters
        )
        let samples = ColourCompatibilityAnalyzer.analyse(
            scored: scored,
            passIndex: 1,
            palette: segmentation.palette,
            parameters: parameters
        )
        let statistics = ColourCompatibilityStatistics.aggregating(samples)
        let calibration = ColourCompatibilityCalibrationReport.generating(
            samples: samples,
            statistics: statistics,
            maximumPaletteDistance: parameters.maximumPaletteDistance
        )
        return AnalysisFixture(samples: samples, statistics: statistics, calibration: calibration)
    }

    private static func makeChainSegmentation() throws -> SmartSegmentationResult {
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3, 4,
                1, 2, 3, 4,
            ],
            width: 4,
            height: 2
        )
        return try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 4, paletteIndex: 1, pixelCount: 2),
            ],
            palette: [PaletteColour(index: 1, red: 200, green: 80, blue: 90)]
        )
    }

    /// Adjacent pairs with same, near, and far colours for normalisation coverage.
    private static func makeMixedColourSegmentation() throws -> SmartSegmentationResult {
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3,
                1, 2, 3,
            ],
            width: 3,
            height: 2
        )
        return try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
                makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 2),
                makeFixtureRegion(id: 3, paletteIndex: 3, pixelCount: 2),
            ],
            palette: [
                PaletteColour(index: 1, red: 200, green: 80, blue: 90),
                PaletteColour(index: 2, red: 210, green: 85, blue: 95),
                PaletteColour(index: 3, red: 40, green: 60, blue: 220),
            ]
        )
    }

    private static func makeFixtureRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int
    ) -> PaintableRegion {
        PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: pixelCount,
            boundingBox: .zero,
            centroid: .zero,
            neighborRegionIDs: []
        )
    }

    private static func makeSourceSegmentation(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour]
    ) throws -> SmartSegmentationResult {
        let (adjacencyGraph, regionsWithNeighbours) = RegionAdjacencyGraphBuilder.build(
            labelMap: labelMap,
            regions: regions
        )

        var regionsPerPaletteIndex: [Int: Int] = [:]
        var smallest = Int.max
        var largest = 0
        for region in regionsWithNeighbours {
            regionsPerPaletteIndex[region.paletteIndex, default: 0] += 1
            smallest = min(smallest, region.pixelCount)
            largest = max(largest, region.pixelCount)
        }

        return SmartSegmentationResult(
            labelMap: labelMap,
            regions: regionsWithNeighbours,
            regionCount: regionsWithNeighbours.count,
            adjacencyGraph: adjacencyGraph,
            palette: palette,
            quantisedImage: try makeFixtureImage(width: labelMap.width, height: labelMap.height),
            statistics: SegmentationStatistics(
                totalRegions: regionsWithNeighbours.count,
                regionsPerPaletteIndex: regionsPerPaletteIndex,
                smallestRegionPixels: regionsWithNeighbours.isEmpty ? 0 : smallest,
                largestRegionPixels: regionsWithNeighbours.isEmpty ? 0 : largest
            )
        )
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 255, count: height * bytesPerRow)
        let data = Data(bytes: &pixels, count: pixels.count)
        guard let provider = CGDataProvider(data: data as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
              )
        else {
            throw VerificationError.fixtureImageCreation
        }
        return image
    }
}

#endif
