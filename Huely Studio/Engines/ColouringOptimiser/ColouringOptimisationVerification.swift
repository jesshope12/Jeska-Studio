//
//  ColouringOptimisationVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Stage 1–4 verification for Engine 3.
enum ColouringOptimisationVerification {
    static func run() throws {
        try verifyDifficultyPresetOrdering()
        try verifyInputConstruction()
        try verifyQualityReportConstruction()
        try verifyParameterValidation()
        try verifySquareRegionMetrics()
        try verifyThinLineRegionMetrics()
        try verifyAdjacentRegionMetrics()
        try verifyMetricsDeterminism()
        try verifyAdjacentPairCandidate()
        try verifyThreeRegionChainCandidates()
        try verifyShortEdgeFiltering()
        try verifyCandidateDeterminism()
        try verifyCandidateOrdering()
        try verifyMissingEndpointSkipped()
        try verifyTinySameColourNeighbourAccepted()
        try verifyLargeDistinctColourRegionsRejected()
        try verifyThinSliverShapeImprovement()
        try verifyMasterpieceRejectsRelaxAcceptedMerge()
        try verifyScoringDeterminism()
    }

    private static func verifyDifficultyPresetOrdering() throws {
        let relax = ColouringOptimisationParameters.preset(for: .relax)
        let classic = ColouringOptimisationParameters.preset(for: .classic)
        let masterpiece = ColouringOptimisationParameters.preset(for: .masterpiece)

        guard relax.minimumMergeScore < classic.minimumMergeScore,
              classic.minimumMergeScore < masterpiece.minimumMergeScore
        else {
            throw VerificationError.mergeScoreOrdering
        }

        guard relax.minimumPaintablePixels > classic.minimumPaintablePixels,
              classic.minimumPaintablePixels > masterpiece.minimumPaintablePixels
        else {
            throw VerificationError.paintablePixelOrdering
        }

        guard relax.maximumPasses > classic.maximumPasses,
              classic.maximumPasses > masterpiece.maximumPasses
        else {
            throw VerificationError.passCountOrdering
        }

        guard relax.ruleWeights.detailPreservation < masterpiece.ruleWeights.detailPreservation else {
            throw VerificationError.detailPreservationOrdering
        }
    }

    private static func verifyInputConstruction() throws {
        let labelMap = RegionLabelMap(
            labels: [1, 1, 2, 2],
            width: 2,
            height: 2
        )

        let regions = [
            PaintableRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                boundingBox: .zero,
                centroid: .zero,
                neighborRegionIDs: [2]
            ),
            PaintableRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 2,
                boundingBox: .zero,
                centroid: .zero,
                neighborRegionIDs: [1]
            ),
        ]

        let segmentationResult = SmartSegmentationResult(
            labelMap: labelMap,
            regions: regions,
            regionCount: 2,
            adjacencyGraph: RegionAdjacencyGraph(
                edges: [
                    RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 2),
                ]
            ),
            palette: [
                PaletteColour(index: 1, red: 255, green: 0, blue: 0),
                PaletteColour(index: 2, red: 0, green: 255, blue: 0),
            ],
            quantisedImage: try makeFixtureImage(width: 2, height: 2),
            statistics: SegmentationStatistics(
                totalRegions: 2,
                regionsPerPaletteIndex: [1: 1, 2: 1],
                smallestRegionPixels: 2,
                largestRegionPixels: 2
            )
        )

        let input = ColouringOptimisationInput(segmentationResult: segmentationResult)

        guard input.regionCount == 2,
              input.regions.count == 2,
              input.adjacencyGraph.edges.count == 1,
              input.parameters == .classic
        else {
            throw VerificationError.inputConstruction
        }

        let relaxInput = ColouringOptimisationInput(
            segmentationResult: segmentationResult,
            parameters: .preset(for: .relax)
        )

        guard relaxInput.parameters == .relax else {
            throw VerificationError.inputConstruction
        }
    }

    private static func verifyQualityReportConstruction() throws {
        let report = QualityReport(
            overallQualityScore: 0.82,
            paintabilityScore: 0.90,
            visualFidelityScore: 0.85,
            complexityScore: 0.72,
            regionCount: 120,
            tinyRegionCount: 3,
            averageRegionSize: 845.5,
            largestRegion: 12_400,
            smallestRegion: 18,
            numberOfMergesApplied: 42
        )

        guard report.overallQualityScore == 0.82,
              report.regionCount == 120,
              report.numberOfMergesApplied == 42
        else {
            throw VerificationError.qualityReportConstruction
        }
    }

    private static func verifySquareRegionMetrics() throws {
        let width = 10
        let height = 10
        let labels = [UInt32](repeating: 1, count: width * height)
        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)

        let region = PaintableRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 100,
            boundingBox: CGRect(x: 0, y: 0, width: 10, height: 10),
            centroid: CGPoint(x: 4.5, y: 4.5),
            neighborRegionIDs: []
        )

        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: [region])
        guard let metrics = enriched.first?.shapeMetrics else {
            throw VerificationError.missingEnrichedRegion
        }

        guard metrics.perimeter == 36 else {
            throw VerificationError.perimeterMismatch(expected: 36, actual: metrics.perimeter)
        }

        guard abs(metrics.thinnessRatio - 12.96) < 0.1 else {
            throw VerificationError.thinnessMismatch(expected: 12.96, actual: metrics.thinnessRatio)
        }

        guard abs(metrics.compactness - 0.9698) < 0.05 else {
            throw VerificationError.compactnessMismatch(expected: 0.9698, actual: metrics.compactness)
        }

        guard abs(metrics.boundingBoxAspectRatio - 1.0) < 0.001 else {
            throw VerificationError.aspectRatioMismatch(expected: 1.0, actual: metrics.boundingBoxAspectRatio)
        }
    }

    private static func verifyThinLineRegionMetrics() throws {
        let width = 50
        let height = 1
        let labels = [UInt32](repeating: 1, count: width * height)
        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)

        let region = PaintableRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 50,
            boundingBox: CGRect(x: 0, y: 0, width: 50, height: 1),
            centroid: CGPoint(x: 24.5, y: 0),
            neighborRegionIDs: []
        )

        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: [region])
        guard let metrics = enriched.first?.shapeMetrics else {
            throw VerificationError.missingEnrichedRegion
        }

        guard metrics.perimeter == 50 else {
            throw VerificationError.perimeterMismatch(expected: 50, actual: metrics.perimeter)
        }

        guard abs(metrics.thinnessRatio - 50.0) < 0.001 else {
            throw VerificationError.thinnessMismatch(expected: 50.0, actual: metrics.thinnessRatio)
        }

        guard metrics.compactness < 0.3 else {
            throw VerificationError.compactnessMismatch(expected: 0.251, actual: metrics.compactness)
        }

        guard abs(metrics.boundingBoxAspectRatio - 50.0) < 0.001 else {
            throw VerificationError.aspectRatioMismatch(expected: 50.0, actual: metrics.boundingBoxAspectRatio)
        }
    }

    private static func verifyAdjacentRegionMetrics() throws {
        // 2x2 label map: regions 1 and 2 side by side.
        let labelMap = RegionLabelMap(
            labels: [1, 1, 2, 2],
            width: 2,
            height: 2
        )

        let regions = [
            PaintableRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                boundingBox: CGRect(x: 0, y: 0, width: 1, height: 2),
                centroid: CGPoint(x: 0, y: 0.5),
                neighborRegionIDs: [2]
            ),
            PaintableRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 2,
                boundingBox: CGRect(x: 1, y: 0, width: 1, height: 2),
                centroid: CGPoint(x: 1, y: 0.5),
                neighborRegionIDs: [1]
            ),
        ]

        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)
        guard enriched.count == 2 else {
            throw VerificationError.enrichedRegionCount(expected: 2, actual: enriched.count)
        }

        let regionOne = enriched.first { $0.id == 1 }
        let regionTwo = enriched.first { $0.id == 2 }

        guard regionOne?.shapeMetrics.perimeter == 2,
              regionTwo?.shapeMetrics.perimeter == 2
        else {
            throw VerificationError.perimeterMismatch(expected: 2, actual: regionOne?.shapeMetrics.perimeter ?? -1)
        }

        guard regionOne?.shapeMetrics.boundingBoxAspectRatio == 2.0,
              regionTwo?.shapeMetrics.boundingBoxAspectRatio == 2.0
        else {
            throw VerificationError.aspectRatioMismatch(
                expected: 2.0,
                actual: regionOne?.shapeMetrics.boundingBoxAspectRatio ?? -1
            )
        }

        // Engine 2 region metadata must remain untouched.
        guard enriched[0].region == regions[0],
              enriched[1].region == regions[1]
        else {
            throw VerificationError.regionMetadataModified
        }
    }

    private static func verifyMetricsDeterminism() throws {
        let labelMap = RegionLabelMap(
            labels: [1, 1, 2, 2, 1, 1, 2, 2, 1, 1, 2, 2],
            width: 4,
            height: 3
        )

        let regions = [
            PaintableRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 6,
                boundingBox: .zero,
                centroid: .zero,
                neighborRegionIDs: [2]
            ),
            PaintableRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 6,
                boundingBox: .zero,
                centroid: .zero,
                neighborRegionIDs: [1]
            ),
        ]

        let first = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)
        let second = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)

        guard first == second else {
            throw VerificationError.nonDeterministicMetrics
        }
    }

    private static func verifyAdjacentPairCandidate() throws {
        let labelMap = RegionLabelMap(
            labels: [1, 1, 2, 2],
            width: 2,
            height: 2
        )

        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 2),
        ]

        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)
        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 2),
            ]
        )

        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )

        guard candidates.count == 1 else {
            throw VerificationError.candidateCount(expected: 1, actual: candidates.count)
        }

        let candidate = candidates[0]
        guard candidate.regionA.id == 1,
              candidate.regionB.id == 2,
              candidate.sharedBoundaryLength == 2
        else {
            throw VerificationError.candidateContentMismatch
        }

        guard candidate.regionA.region == regions[0],
              candidate.regionB.region == regions[1]
        else {
            throw VerificationError.regionMetadataModified
        }
    }

    private static func verifyThreeRegionChainCandidates() throws {
        // Three 2-pixel-tall columns sharing vertical boundaries of length 2.
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3,
                1, 2, 3,
            ],
            width: 3,
            height: 2
        )

        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 2),
            makeFixtureRegion(id: 3, paletteIndex: 3, pixelCount: 2),
        ]

        let enriched = try RegionMetricsEnricher.enrich(labelMap: labelMap, regions: regions)
        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 2),
                RegionAdjacencyEdge(regionA: 2, regionB: 3, sharedBoundaryLength: 2),
            ]
        )

        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )

        guard candidates.count == 2 else {
            throw VerificationError.candidateCount(expected: 2, actual: candidates.count)
        }

        guard candidates[0].regionA.id == 1, candidates[0].regionB.id == 2,
              candidates[1].regionA.id == 2, candidates[1].regionB.id == 3
        else {
            throw VerificationError.candidateOrdering
        }
    }

    private static func verifyShortEdgeFiltering() throws {
        let enriched = [
            makeEnrichedFixture(id: 1, paletteIndex: 1),
            makeEnrichedFixture(id: 2, paletteIndex: 2),
        ]

        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 1),
            ]
        )

        var parameters = ColouringOptimisationParameters.classic
        let filtered = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: parameters
        )

        guard filtered.isEmpty else {
            throw VerificationError.candidateCount(expected: 0, actual: filtered.count)
        }

        // Lower threshold should admit the edge.
        parameters = ColouringOptimisationParameters(
            minimumPaintablePixels: parameters.minimumPaintablePixels,
            maximumThinnessRatio: parameters.maximumThinnessRatio,
            minimumCompactness: parameters.minimumCompactness,
            minimumSharedBoundaryPixels: 1,
            maximumPaletteDistance: parameters.maximumPaletteDistance,
            minimumMergeScore: parameters.minimumMergeScore,
            maximumMergesPerPass: parameters.maximumMergesPerPass,
            maximumPasses: parameters.maximumPasses,
            ruleWeights: parameters.ruleWeights
        )

        let admitted = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: parameters
        )

        guard admitted.count == 1 else {
            throw VerificationError.candidateCount(expected: 1, actual: admitted.count)
        }
    }

    private static func verifyCandidateDeterminism() throws {
        let enriched = [
            makeEnrichedFixture(id: 1, paletteIndex: 1),
            makeEnrichedFixture(id: 2, paletteIndex: 2),
            makeEnrichedFixture(id: 3, paletteIndex: 3),
        ]

        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 2, regionB: 3, sharedBoundaryLength: 4),
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 3),
            ]
        )

        let first = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )
        let second = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )

        guard first == second else {
            throw VerificationError.nonDeterministicCandidates
        }
    }

    private static func verifyCandidateOrdering() throws {
        let enriched = [
            makeEnrichedFixture(id: 3, paletteIndex: 3),
            makeEnrichedFixture(id: 1, paletteIndex: 1),
            makeEnrichedFixture(id: 2, paletteIndex: 2),
        ]

        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 3, regionB: 2, sharedBoundaryLength: 5),
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 3),
            ]
        )

        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )

        guard candidates.count == 2,
              candidates[0].regionA.id == 1,
              candidates[0].regionB.id == 2,
              candidates[1].regionA.id == 2,
              candidates[1].regionB.id == 3
        else {
            throw VerificationError.candidateOrdering
        }
    }

    private static func verifyMissingEndpointSkipped() throws {
        let enriched = [makeEnrichedFixture(id: 1, paletteIndex: 1)]

        let graph = RegionAdjacencyGraph(
            edges: [
                RegionAdjacencyEdge(regionA: 1, regionB: 99, sharedBoundaryLength: 10),
            ]
        )

        let candidates = MergeCandidateBuilder.build(
            adjacencyGraph: graph,
            enrichedRegions: enriched,
            parameters: .classic
        )

        guard candidates.isEmpty else {
            throw VerificationError.candidateCount(expected: 0, actual: candidates.count)
        }
    }

    private static func verifyTinySameColourNeighbourAccepted() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 12,
                perimeter: 12,
                thinnessRatio: 12,
                compactness: 0.35
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 800,
                perimeter: 120,
                thinnessRatio: 18,
                compactness: 0.70
            ),
            sharedBoundaryLength: 8
        )

        let score = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard score.accepted,
              score.colourCompatibility == 1,
              score.sizeBenefit > 0.8,
              score.totalScore >= ColouringOptimisationParameters.classic.minimumMergeScore
        else {
            throw VerificationError.tinySameColourNotAccepted(score: score)
        }
    }

    private static func verifyLargeDistinctColourRegionsRejected() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2_000,
                perimeter: 180,
                thinnessRatio: 16,
                compactness: 0.75
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 2_200,
                perimeter: 190,
                thinnessRatio: 16,
                compactness: 0.74
            ),
            sharedBoundaryLength: 20
        )

        let score = MergeScoringEngine.score(
            candidate: candidate,
            palette: distinctColourPalette,
            parameters: .classic
        )

        guard !score.accepted,
              score.colourCompatibility == 0,
              score.detailPreservation < 0.2
        else {
            throw VerificationError.largeDistinctNotRejected(score: score)
        }
    }

    private static func verifyThinSliverShapeImprovement() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 40,
                perimeter: 80,
                thinnessRatio: 160,
                compactness: 0.03
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 900,
                perimeter: 130,
                thinnessRatio: 18,
                compactness: 0.72
            ),
            sharedBoundaryLength: 40
        )

        let score = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard score.shapeImprovement > 0.8 else {
            throw VerificationError.sliverShapeImprovementTooLow(
                expectedAbove: 0.8,
                actual: score.shapeImprovement
            )
        }
    }

    private static func verifyMasterpieceRejectsRelaxAcceptedMerge() throws {
        // Borderline same-colour pair: small enough for Relax, large enough
        // that Masterpiece's higher threshold and detail weight reject it.
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 180,
                perimeter: 55,
                thinnessRatio: 17,
                compactness: 0.55
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 220,
                perimeter: 60,
                thinnessRatio: 16,
                compactness: 0.58
            ),
            sharedBoundaryLength: 18
        )

        let relaxScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .relax
        )
        let masterpieceScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .masterpiece
        )

        guard relaxScore.accepted else {
            throw VerificationError.relaxDidNotAcceptBorderlineMerge(score: relaxScore)
        }

        guard !masterpieceScore.accepted else {
            throw VerificationError.masterpieceDidNotRejectBorderlineMerge(score: masterpieceScore)
        }

        guard masterpieceScore.totalScore < relaxScore.totalScore else {
            throw VerificationError.masterpieceScoreNotStricter
        }
    }

    private static func verifyScoringDeterminism() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 30,
                perimeter: 24,
                thinnessRatio: 19,
                compactness: 0.40
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 500,
                perimeter: 100,
                thinnessRatio: 20,
                compactness: 0.65
            ),
            sharedBoundaryLength: 12
        )

        let first = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )
        let second = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard first == second else {
            throw VerificationError.nonDeterministicScoring
        }
    }

    private static let sameColourPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 200, green: 80, blue: 90),
    ]

    private static let distinctColourPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 220, green: 40, blue: 40),
        PaletteColour(index: 2, red: 40, green: 60, blue: 220),
    ]

    private static func makeScoredRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int,
        perimeter: Int,
        thinnessRatio: Double,
        compactness: Double
    ) -> EnrichedRegion {
        EnrichedRegion(
            region: makeFixtureRegion(id: id, paletteIndex: paletteIndex, pixelCount: pixelCount),
            shapeMetrics: RegionShapeMetrics(
                perimeter: perimeter,
                thinnessRatio: thinnessRatio,
                compactness: compactness,
                boundingBoxAspectRatio: 1.0
            )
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

    private static func makeEnrichedFixture(id: UInt32, paletteIndex: Int) -> EnrichedRegion {
        EnrichedRegion(
            region: makeFixtureRegion(id: id, paletteIndex: paletteIndex, pixelCount: 10),
            shapeMetrics: RegionShapeMetrics(
                perimeter: 12,
                thinnessRatio: 14.4,
                compactness: 0.87,
                boundingBoxAspectRatio: 1.0
            )
        )
    }

    private static func verifyParameterValidation() throws {
        for difficulty in Difficulty.allCases {
            let parameters = ColouringOptimisationParameters.preset(for: difficulty)

            guard parameters.minimumPaintablePixels > 0,
                  parameters.maximumMergesPerPass > 0,
                  parameters.maximumPasses > 0,
                  parameters.minimumMergeScore > 0,
                  parameters.minimumMergeScore < 1
            else {
                throw VerificationError.invalidParameters(difficulty: difficulty)
            }
        }
    }

    private static func makeFixtureImage(width: Int, height: Int) throws -> CGImage {
        var data = [UInt8](repeating: 255, count: width * height * 4)
        for index in 0..<(width * height) {
            let offset = index * 4
            data[offset] = 128
            data[offset + 1] = 64
            data[offset + 2] = 200
        }

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue
            | CGImageAlphaInfo.premultipliedFirst.rawValue

        guard let provider = CGDataProvider(data: Data(data) as CFData),
              let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGBitmapInfo(rawValue: bitmapInfo),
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

    enum VerificationError: Error, CustomStringConvertible {
        case mergeScoreOrdering
        case paintablePixelOrdering
        case passCountOrdering
        case detailPreservationOrdering
        case inputConstruction
        case qualityReportConstruction
        case invalidParameters(difficulty: Difficulty)
        case fixtureImageCreation
        case missingEnrichedRegion
        case perimeterMismatch(expected: Int, actual: Int)
        case thinnessMismatch(expected: Double, actual: Double)
        case compactnessMismatch(expected: Double, actual: Double)
        case aspectRatioMismatch(expected: Double, actual: Double)
        case enrichedRegionCount(expected: Int, actual: Int)
        case regionMetadataModified
        case nonDeterministicMetrics
        case candidateCount(expected: Int, actual: Int)
        case candidateContentMismatch
        case candidateOrdering
        case nonDeterministicCandidates
        case tinySameColourNotAccepted(score: MergeScore)
        case largeDistinctNotRejected(score: MergeScore)
        case sliverShapeImprovementTooLow(expectedAbove: Double, actual: Double)
        case relaxDidNotAcceptBorderlineMerge(score: MergeScore)
        case masterpieceDidNotRejectBorderlineMerge(score: MergeScore)
        case masterpieceScoreNotStricter
        case nonDeterministicScoring

        var description: String {
            switch self {
            case .mergeScoreOrdering:
                "Relax merge score threshold should be lower than Classic, and Classic lower than Masterpiece."
            case .paintablePixelOrdering:
                "Relax minimum paintable pixels should be higher than Classic, and Classic higher than Masterpiece."
            case .passCountOrdering:
                "Relax should allow more optimisation passes than Classic, and Classic more than Masterpiece."
            case .detailPreservationOrdering:
                "Masterpiece should weight detail preservation more heavily than Relax."
            case .inputConstruction:
                "ColouringOptimisationInput could not be constructed from a segmentation result."
            case .qualityReportConstruction:
                "QualityReport fields did not match expected fixture values."
            case .invalidParameters(let difficulty):
                "Preset parameters for \(difficulty.displayName) are invalid."
            case .fixtureImageCreation:
                "Stage 1 fixture image could not be created."
            case .missingEnrichedRegion:
                "RegionMetricsEnricher did not return an enriched region."
            case .perimeterMismatch(let expected, let actual):
                "Expected perimeter \(expected), found \(actual)."
            case .thinnessMismatch(let expected, let actual):
                "Expected thinness ratio \(expected), found \(actual)."
            case .compactnessMismatch(let expected, let actual):
                "Expected compactness \(expected), found \(actual)."
            case .aspectRatioMismatch(let expected, let actual):
                "Expected bounding-box aspect ratio \(expected), found \(actual)."
            case .enrichedRegionCount(let expected, let actual):
                "Expected \(expected) enriched regions, found \(actual)."
            case .regionMetadataModified:
                "Engine 2 PaintableRegion metadata was modified during enrichment."
            case .nonDeterministicMetrics:
                "RegionMetricsEnricher produced different results for identical input."
            case .candidateCount(let expected, let actual):
                "Expected \(expected) merge candidates, found \(actual)."
            case .candidateContentMismatch:
                "Merge candidate region IDs or shared boundary did not match the fixture."
            case .candidateOrdering:
                "Merge candidates were not returned in deterministic region-ID order."
            case .nonDeterministicCandidates:
                "MergeCandidateBuilder produced different results for identical input."
            case .tinySameColourNotAccepted(let score):
                "Tiny same-colour neighbour should be accepted; score=\(score.totalScore), accepted=\(score.accepted)."
            case .largeDistinctNotRejected(let score):
                "Large distinct-colour regions should be rejected; score=\(score.totalScore), accepted=\(score.accepted)."
            case .sliverShapeImprovementTooLow(let expectedAbove, let actual):
                "Expected shapeImprovement above \(expectedAbove), found \(actual)."
            case .relaxDidNotAcceptBorderlineMerge(let score):
                "Relax should accept the borderline same-colour merge; score=\(score.totalScore)."
            case .masterpieceDidNotRejectBorderlineMerge(let score):
                "Masterpiece should reject the borderline same-colour merge; score=\(score.totalScore)."
            case .masterpieceScoreNotStricter:
                "Masterpiece totalScore should be lower than Relax for the same borderline fixture."
            case .nonDeterministicScoring:
                "MergeScoringEngine produced different results for identical input."
            }
        }
    }
}

#endif
