//
//  SimplificationVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// DEBUG verification for the Phase 3.6 Simplification Engine and
/// Phase 3.6.1 importance-aware merge scoring integration.
nonisolated enum SimplificationVerification {
    enum VerificationError: Error, CustomStringConvertible {
        case missingAnalysis(regionID: UInt32)
        case duplicateIdentifier(regionID: UInt32)
        case regionCountMismatch(expected: Int, actual: Int)
        case cacheMiss(regionID: UInt32)
        case shapeCacheMiss(regionID: UInt32)
        case noiseCacheMiss(regionID: UInt32)
        case nonDeterministic
        case labelMapMutated
        case metricOutOfRange(regionID: UInt32, field: String, value: Double)
        case importanceDidNotInfluenceScoring
        case scoringNotDeterministic
        case optimisationFailedWithoutAnalysis
        case scoringUnstableBetweenRuns
        case missingImportanceComponent(regionID: UInt32, field: String)
        case visualImportanceNotNormalised(regionID: UInt32, value: Double)
        case weightSumInvalid(total: Double)
        case repeatedRunsUnstable

        var description: String {
            switch self {
            case let .missingAnalysis(regionID):
                "Missing importance analysis for region \(regionID)."
            case let .duplicateIdentifier(regionID):
                "Duplicate region identifier \(regionID) in simplification output."
            case let .regionCountMismatch(expected, actual):
                "Simplification analysed \(actual) regions; expected \(expected)."
            case let .cacheMiss(regionID):
                "ImportanceCache.importance(for:) missed region \(regionID)."
            case let .shapeCacheMiss(regionID):
                "ImportanceCache.shapeQuality(for:) missed region \(regionID)."
            case let .noiseCacheMiss(regionID):
                "ImportanceCache.noiseProbability(for:) missed region \(regionID)."
            case .nonDeterministic:
                "SimplificationEngine produced non-deterministic analysis."
            case .labelMapMutated:
                "SimplificationEngine mutated the source label map."
            case let .metricOutOfRange(regionID, field, value):
                "Region \(regionID) \(field)=\(value) is outside the expected range."
            case .importanceDidNotInfluenceScoring:
                "High visualImportance must reduce merge score versus low importance."
            case .scoringNotDeterministic:
                "Importance-aware merge scoring was non-deterministic."
            case .optimisationFailedWithoutAnalysis:
                "Colouring optimiser must succeed when ImportanceCache is unavailable."
            case .scoringUnstableBetweenRuns:
                "Importance-aware merge scores must be stable across identical runs."
            case let .missingImportanceComponent(regionID, field):
                "Region \(regionID) is missing importance component \(field)."
            case let .visualImportanceNotNormalised(regionID, value):
                "Region \(regionID) visualImportance=\(value) is not normalised to 0...1."
            case let .weightSumInvalid(total):
                "VisualImportanceWeights.default must sum to 1.0 (got \(total))."
            case .repeatedRunsUnstable:
                "Visual importance component scores were unstable across identical runs."
            }
        }
    }

    static func run() throws {
        try verifyCompleteCoverageAndCache()
        try verifyDeterminism()
        try verifyNoLabelMutation()
        try verifyMetricRanges()
        try verifyNoDuplicateIdentifiers()
        try verifyImportanceComponentCoverage()
        try verifyVisualImportanceNormalised()
        try verifyComponentScoresDeterministicAndStable()
        try verifyDefaultWeightSum()
        try verifyImportanceInfluencesMergeScoring()
        try verifyImportanceAwareScoringDeterminism()
        try verifyScoringStableBetweenRuns()
        try verifyOptimisationSucceedsWithoutAnalysis()
    }

    // MARK: - Tests

    private static func verifyCompleteCoverageAndCache() throws {
        let fixture = try makeFixture()
        let result = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )

        let expectedIDs = Set(fixture.regions.map(\.id))
        guard result.regionCount == fixture.regions.count,
              result.cache.count == fixture.regions.count
        else {
            throw VerificationError.regionCountMismatch(
                expected: fixture.regions.count,
                actual: result.cache.count
            )
        }

        for region in fixture.regions {
            guard let importance = result.cache.importance(for: region.id) else {
                throw VerificationError.cacheMiss(regionID: region.id)
            }
            guard result.cache.shapeQuality(for: region.id) != nil else {
                throw VerificationError.shapeCacheMiss(regionID: region.id)
            }
            guard result.cache.noiseProbability(for: region.id) != nil else {
                throw VerificationError.noiseCacheMiss(regionID: region.id)
            }
            guard importance.regionID == region.id else {
                throw VerificationError.missingAnalysis(regionID: region.id)
            }
            _ = expectedIDs
        }

        let analysedIDs = Set(result.cache.regionIDs)
        guard analysedIDs == expectedIDs else {
            let missing = expectedIDs.subtracting(analysedIDs)
            if let first = missing.min() {
                throw VerificationError.missingAnalysis(regionID: first)
            }
            throw VerificationError.regionCountMismatch(
                expected: expectedIDs.count,
                actual: analysedIDs.count
            )
        }
    }

    private static func verifyDeterminism() throws {
        let fixture = try makeFixture()
        let engine = SimplificationEngine()
        let first = try engine.process(SimplificationInput(segmentationResult: fixture))
        let second = try engine.process(SimplificationInput(segmentationResult: fixture))

        guard first == second else {
            throw VerificationError.nonDeterministic
        }
    }

    private static func verifyNoLabelMutation() throws {
        let fixture = try makeFixture()
        let before = fixture.labelMap.labels
        _ = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )
        guard fixture.labelMap.labels == before else {
            throw VerificationError.labelMapMutated
        }
    }

    private static func verifyMetricRanges() throws {
        let fixture = try makeFixture()
        let result = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )

        for importance in result.cache.allImportances {
            try assertUnitInterval(importance.visualImportance, regionID: importance.regionID, field: "visualImportance")
            try assertUnitInterval(importance.edgeStrength, regionID: importance.regionID, field: "edgeStrength")
            try assertUnitInterval(importance.colourContrast, regionID: importance.regionID, field: "colourContrast")
            try assertUnitInterval(importance.regionSizeScore, regionID: importance.regionID, field: "regionSizeScore")
            try assertUnitInterval(importance.shapeStability, regionID: importance.regionID, field: "shapeStability")
            try assertUnitInterval(
                importance.neighbourConsistency,
                regionID: importance.regionID,
                field: "neighbourConsistency"
            )
            try assertUnitInterval(importance.compactness, regionID: importance.regionID, field: "compactness")
            try assertUnitInterval(importance.isolationScore, regionID: importance.regionID, field: "isolationScore")
            try assertUnitInterval(importance.noiseProbability, regionID: importance.regionID, field: "noiseProbability")
            guard importance.elongation >= 1 else {
                throw VerificationError.metricOutOfRange(
                    regionID: importance.regionID,
                    field: "elongation",
                    value: importance.elongation
                )
            }
            guard importance.perimeterAreaRatio >= 0 else {
                throw VerificationError.metricOutOfRange(
                    regionID: importance.regionID,
                    field: "perimeterAreaRatio",
                    value: importance.perimeterAreaRatio
                )
            }
        }
    }

    private static func verifyNoDuplicateIdentifiers() throws {
        let fixture = try makeFixture()
        let result = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )
        var seen = Set<UInt32>()
        for id in result.cache.regionIDs {
            if seen.contains(id) {
                throw VerificationError.duplicateIdentifier(regionID: id)
            }
            seen.insert(id)
        }
    }

    // MARK: - Phase 3.6.1a visual importance components

    /// Every component contributing to visualImportance must be present.
    private static func verifyImportanceComponentCoverage() throws {
        let fixture = try makeFixture()
        let result = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )

        for importance in result.cache.allImportances {
            // Finite checks double as "present" for non-optional Doubles.
            let components: [(String, Double)] = [
                ("edgeStrength", importance.edgeStrength),
                ("colourContrast", importance.colourContrast),
                ("regionSizeScore", importance.regionSizeScore),
                ("shapeStability", importance.shapeStability),
                ("neighbourConsistency", importance.neighbourConsistency),
                ("visualImportance", importance.visualImportance),
            ]
            for (field, value) in components {
                guard value.isFinite else {
                    throw VerificationError.missingImportanceComponent(
                        regionID: importance.regionID,
                        field: field
                    )
                }
            }

            let recomputed = RegionImportanceAnalyser.compositeVisualImportance(
                edgeStrength: importance.edgeStrength,
                colourContrast: importance.colourContrast,
                regionSize: importance.regionSizeScore,
                shapeStability: importance.shapeStability,
                neighbourConsistency: importance.neighbourConsistency
            )
            guard abs(recomputed - importance.visualImportance) < 0.000_001 else {
                throw VerificationError.metricOutOfRange(
                    regionID: importance.regionID,
                    field: "visualImportance recomposite",
                    value: importance.visualImportance
                )
            }
        }
    }

    private static func verifyVisualImportanceNormalised() throws {
        let fixture = try makeFixture()
        let result = try SimplificationEngine().process(
            SimplificationInput(segmentationResult: fixture)
        )
        for importance in result.cache.allImportances {
            guard importance.visualImportance >= 0, importance.visualImportance <= 1 else {
                throw VerificationError.visualImportanceNotNormalised(
                    regionID: importance.regionID,
                    value: importance.visualImportance
                )
            }
        }
    }

    private static func verifyComponentScoresDeterministicAndStable() throws {
        let fixture = try makeFixture()
        let engine = SimplificationEngine()
        var results: [SimplificationResult] = []
        for _ in 0..<3 {
            results.append(try engine.process(SimplificationInput(segmentationResult: fixture)))
        }
        guard results.allSatisfy({ $0 == results[0] }) else {
            throw VerificationError.repeatedRunsUnstable
        }
    }

    private static func verifyDefaultWeightSum() throws {
        let total = VisualImportanceWeights.default.total
        guard abs(total - 1.0) < 0.000_1 else {
            throw VerificationError.weightSumInvalid(total: total)
        }
    }

    // MARK: - Phase 3.6.1 importance-aware scoring

    /// High visualImportance must lower totalScore versus low importance.
    private static func verifyImportanceInfluencesMergeScoring() throws {
        let candidate = makeScoringCandidate()
        let lowCache = makeImportanceCache(
            importanceA: 0.05,
            importanceB: 0.05
        )
        let highCache = makeImportanceCache(
            importanceA: 0.95,
            importanceB: 0.95
        )

        let lowScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic,
            importanceCache: lowCache
        )
        let highScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic,
            importanceCache: highCache
        )

        guard highScore.importancePenalty > lowScore.importancePenalty,
              highScore.totalScore < lowScore.totalScore,
              abs(highScore.baseScore - lowScore.baseScore) < 0.000_001
        else {
            throw VerificationError.importanceDidNotInfluenceScoring
        }
    }

    /// Identical inputs must produce identical importance-aware scores.
    private static func verifyImportanceAwareScoringDeterminism() throws {
        let candidate = makeScoringCandidate()
        let cache = makeImportanceCache(importanceA: 0.72, importanceB: 0.41)

        let first = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic,
            importanceCache: cache
        )
        let second = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic,
            importanceCache: cache
        )

        guard first == second else {
            throw VerificationError.scoringNotDeterministic
        }
    }

    /// Scoring remains stable across independent runs of the same fixtures.
    private static func verifyScoringStableBetweenRuns() throws {
        let candidate = makeScoringCandidate()
        let cache = makeImportanceCache(importanceA: 0.55, importanceB: 0.60)

        var scores: [MergeScore] = []
        for _ in 0..<3 {
            scores.append(
                MergeScoringEngine.score(
                    candidate: candidate,
                    palette: scoringPalette,
                    parameters: .masterpiece,
                    importanceCache: cache
                )
            )
        }

        guard scores.allSatisfy({ $0 == scores[0] }) else {
            throw VerificationError.scoringUnstableBetweenRuns
        }
    }

    /// Engine 3 must still optimise when analysis / cache is unavailable.
    private static func verifyOptimisationSucceedsWithoutAnalysis() throws {
        let fixture = try makeFixture()
        let input = ColouringOptimisationInput(
            segmentationResult: fixture,
            parameters: .classic,
            importanceCache: nil
        )
        let result = try ColouringOptimiserEngine().process(input)

        guard result.regionCount > 0,
              result.optimisationReport.importanceScoring.averageImportancePenalty == 0,
              result.optimisationReport.importanceScoring.mergesRejectedDueToImportance == 0
        else {
            throw VerificationError.optimisationFailedWithoutAnalysis
        }

        // Explicit nil-cache score must match omitted-cache score.
        let candidate = makeScoringCandidate()
        let withNil = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic,
            importanceCache: nil
        )
        let omitted = MergeScoringEngine.score(
            candidate: candidate,
            palette: scoringPalette,
            parameters: .classic
        )
        guard withNil == omitted, withNil.importancePenalty == 0 else {
            throw VerificationError.optimisationFailedWithoutAnalysis
        }
    }

    // MARK: - Scoring fixtures

    private static let scoringPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 200, green: 40, blue: 40),
    ]

    private static func makeScoringCandidate() -> MergeCandidate {
        MergeCandidate(
            regionA: EnrichedRegion(
                region: PaintableRegion(
                    id: 1,
                    paletteIndex: 1,
                    pixelCount: 40,
                    boundingBox: CGRect(x: 0, y: 0, width: 8, height: 5),
                    centroid: CGPoint(x: 3.5, y: 2),
                    neighborRegionIDs: [2]
                ),
                shapeMetrics: RegionShapeMetrics(
                    perimeter: 26,
                    thinnessRatio: 17,
                    compactness: 0.45,
                    boundingBoxAspectRatio: 1.6
                )
            ),
            regionB: EnrichedRegion(
                region: PaintableRegion(
                    id: 2,
                    paletteIndex: 1,
                    pixelCount: 600,
                    boundingBox: CGRect(x: 0, y: 5, width: 24, height: 25),
                    centroid: CGPoint(x: 11.5, y: 17),
                    neighborRegionIDs: [1]
                ),
                shapeMetrics: RegionShapeMetrics(
                    perimeter: 110,
                    thinnessRatio: 20,
                    compactness: 0.68,
                    boundingBoxAspectRatio: 1.0
                )
            ),
            sharedBoundaryLength: 8
        )
    }

    private static func makeImportanceCache(
        importanceA: Double,
        importanceB: Double
    ) -> ImportanceCache {
        ImportanceCache(
            importances: [
                makeImportance(regionID: 1, visualImportance: importanceA),
                makeImportance(regionID: 2, visualImportance: importanceB),
            ],
            shapes: [:]
        )
    }

    private static func makeImportance(
        regionID: UInt32,
        visualImportance: Double
    ) -> RegionImportance {
        RegionImportance(
            regionID: regionID,
            visualImportance: visualImportance,
            edgeStrength: 0.5,
            colourContrast: 0.5,
            regionSizeScore: 0.5,
            shapeStability: 0.5,
            neighbourConsistency: 0.5,
            compactness: 0.5,
            elongation: 1.0,
            perimeterAreaRatio: 1.0,
            isolationScore: 0.2,
            noiseProbability: 0.1
        )
    }

    // MARK: - Fixture

    /// Two adjacent coloured blocks (4×2) with distinct palette indices.
    private static func makeFixture() throws -> SmartSegmentationResult {
        let labels: [UInt32] = [
            1, 1, 1, 1,
            2, 2, 2, 2,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 2)
        let regions = [
            PaintableRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 4,
                boundingBox: CGRect(x: 0, y: 0, width: 4, height: 1),
                centroid: CGPoint(x: 1.5, y: 0),
                neighborRegionIDs: [2]
            ),
            PaintableRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 4,
                boundingBox: CGRect(x: 0, y: 1, width: 4, height: 1),
                centroid: CGPoint(x: 1.5, y: 1),
                neighborRegionIDs: [1]
            ),
        ]

        return SmartSegmentationResult(
            labelMap: labelMap,
            regions: regions,
            regionCount: 2,
            adjacencyGraph: RegionAdjacencyGraph(
                edges: [
                    RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 4),
                ]
            ),
            palette: [
                PaletteColour(index: 1, red: 220, green: 40, blue: 40),
                PaletteColour(index: 2, red: 40, green: 40, blue: 220),
            ],
            quantisedImage: try makeFixtureImage(width: 4, height: 2),
            statistics: SegmentationStatistics(
                totalRegions: 2,
                regionsPerPaletteIndex: [1: 1, 2: 1],
                smallestRegionPixels: 4,
                largestRegionPixels: 4
            )
        )
    }

    private static func assertUnitInterval(
        _ value: Double,
        regionID: UInt32,
        field: String
    ) throws {
        guard value >= 0, value <= 1 else {
            throw VerificationError.metricOutOfRange(
                regionID: regionID,
                field: field,
                value: value
            )
        }
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        let pixels = [PixelBuffer.RGBPixel](
            repeating: PixelBuffer.RGBPixel(0.5, 0.5, 0.5),
            count: width * height
        )
        return try PixelBuffer.makeImage(from: pixels, width: width, height: height)
    }
}
