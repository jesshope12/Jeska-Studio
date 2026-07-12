//
//  ColouringOptimisationVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Stage 1–8A verification for Engine 3 and pipeline integration.
nonisolated enum ColouringOptimisationVerification {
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
        try verifyElongatedAspectRatioShapeImprovement()
        try verifyMasterpieceRejectsRelaxAcceptedMerge()
        try verifyScoreAllAssignsEveryCandidate()
        try verifySharedEdgeStrengthOrdering()
        try verifyNearColourCompatibilityWithinThreshold()
        try verifyScoringDeterminism()
        try verifySingleMergeLabelMapRewrite()
        try verifyMergeDoesNotMutateSourceLabelMap()
        try verifyDeterministicMergeOrdering()
        try verifyConflictingMergesSkipped()
        try verifyMergeAuditTrail()
        try verifyRegionCountReduction()
        try verifyUnaffectedRegionsPreserved()
        try verifyRegionGraphBuilderIdentityRebuild()
        try verifyRegionGraphBuilderAfterMerge()
        try verifyRegionGraphBuilderDoesNotMutateSource()
        try verifyRegionGraphBuilderPalettePreservation()
        // Stage 6 — Region Merge Engine
        try verifyRegionMergeEngineAppliesAcceptedCandidate()
        try verifyRegionMergeEngineLabelConsistency()
        try verifyRegionMergeEngineAdjacencyAfterMerge()
        try verifyRegionMergeEngineRejectsDisconnectedRegions()
        try verifyRegionMergeEnginePreservesConnectivity()
        try verifyRegionMergeEngineDeterminism()
        try verifyRegionMergeEngineSkipsConflictsAndRejected()
        // Stage 7 — multi-pass orchestrator
        try verifyMultiPassExecution()
        try verifyPassOutputFeedsNextPass()
        try verifyConvergenceStopsNaturally()
        try verifyStopNoMergeCandidates()
        try verifyStopNoCandidateAboveMinimumScore()
        try verifyStopNoFurtherImprovement()
        try verifyStopMaximumPassesReached()
        try verifyStopTargetQualityReached()
        try verifyPassImprovementStatistics()
        try verifyOptimiserDeterminism()
        try verifyRegionCountNeverIncreases()
        try verifyEngine2ImmutabilityAcrossOptimisation()
        try verifyOptimisationReportConsistency()
        try verifyOptimisationCompletesWithinPassLimits()
        try verifyStableFinalOutput()
        // Stage 8A — pipeline integration
        try verifyFullGenerationPipeline()
        try verifyPreviewUsesOptimisedSegmentation()
        try verifyPipelineOptimiserDeterminism()
        try verifyPipelineEngine2Immutability()
        try verifyPipelineOptimisationReporting()
        // Stage 3.3 — merge quality improvements
        try verifyMergeQualityFactorWeights()
        try verifyMergedShapeBenefitPrefersImprovingUnions()
        try verifyFragmentationGateRejectsWorseningSlivers()
        try verifyMergeQualityReasonsAreDeterministic()
        try verifyMergeQualityDiagnosticsPopulateReport()
        try verifyMergeQualityReducesUndesirableRegions()
        // Phase 3.6.B — merge decision audit (diagnostics only)
        try MergeDecisionVerification.run()
        // Phase 3.6.C — colour compatibility analysis (diagnostics only)
        try ColourCompatibilityVerification.run()
        // Phase 4.0 / 4.1 — paintability pipeline + noise removal
        try PaintabilityPipelineVerification.run()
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
            targetOptimisationQuality: parameters.targetOptimisationQuality,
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
                compactness: 0.03,
                aspectRatio: 20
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

    private static func verifyElongatedAspectRatioShapeImprovement() throws {
        // Compact metrics but extreme aspect ratio should still raise shape need.
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 80,
                perimeter: 40,
                thinnessRatio: 20,
                compactness: 0.50,
                aspectRatio: 8
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 600,
                perimeter: 100,
                thinnessRatio: 16,
                compactness: 0.70,
                aspectRatio: 1
            ),
            sharedBoundaryLength: 10
        )

        let score = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard score.shapeImprovement >= 0.95 else {
            throw VerificationError.aspectRatioShapeImprovementTooLow(
                expectedAtLeast: 0.95,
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

    private static func verifyScoreAllAssignsEveryCandidate() throws {
        let candidates = [
            MergeCandidate(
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
            ),
            MergeCandidate(
                regionA: makeScoredRegion(
                    id: 3,
                    paletteIndex: 1,
                    pixelCount: 2_000,
                    perimeter: 180,
                    thinnessRatio: 16,
                    compactness: 0.75
                ),
                regionB: makeScoredRegion(
                    id: 4,
                    paletteIndex: 2,
                    pixelCount: 2_200,
                    perimeter: 190,
                    thinnessRatio: 16,
                    compactness: 0.74
                ),
                sharedBoundaryLength: 20
            ),
            MergeCandidate(
                regionA: makeScoredRegion(
                    id: 5,
                    paletteIndex: 1,
                    pixelCount: 40,
                    perimeter: 80,
                    thinnessRatio: 160,
                    compactness: 0.03,
                    aspectRatio: 20
                ),
                regionB: makeScoredRegion(
                    id: 6,
                    paletteIndex: 1,
                    pixelCount: 900,
                    perimeter: 130,
                    thinnessRatio: 18,
                    compactness: 0.72
                ),
                sharedBoundaryLength: 40
            ),
        ]

        let scores = MergeScoringEngine.scoreAll(
            candidates: candidates,
            palette: distinctColourPalette,
            parameters: .classic
        )

        guard scores.count == candidates.count else {
            throw VerificationError.scoreAllCountMismatch(
                expected: candidates.count,
                actual: scores.count
            )
        }

        // Accepted/rejected outcomes must still be assigned for every candidate.
        guard scores[0].accepted,
              !scores[1].accepted,
              scores[2].accepted
        else {
            throw VerificationError.scoreAllOutcomesUnexpected
        }
    }

    private static func verifySharedEdgeStrengthOrdering() throws {
        let weak = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 50,
                perimeter: 40,
                thinnessRatio: 32,
                compactness: 0.40
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 400,
                perimeter: 90,
                thinnessRatio: 20,
                compactness: 0.65
            ),
            sharedBoundaryLength: 4
        )

        let strong = MergeCandidate(
            regionA: weak.regionA,
            regionB: weak.regionB,
            sharedBoundaryLength: 36
        )

        let weakScore = MergeScoringEngine.score(
            candidate: weak,
            palette: sameColourPalette,
            parameters: .classic
        )
        let strongScore = MergeScoringEngine.score(
            candidate: strong,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard strongScore.sharedEdgeStrength > weakScore.sharedEdgeStrength,
              strongScore.totalScore > weakScore.totalScore
        else {
            throw VerificationError.sharedEdgeOrdering
        }
    }

    private static func verifyNearColourCompatibilityWithinThreshold() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 20,
                perimeter: 16,
                thinnessRatio: 12.8,
                compactness: 0.40
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 500,
                perimeter: 100,
                thinnessRatio: 20,
                compactness: 0.65
            ),
            sharedBoundaryLength: 10
        )

        let nearScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: nearColourPalette,
            parameters: .classic
        )
        let farScore = MergeScoringEngine.score(
            candidate: candidate,
            palette: distinctColourPalette,
            parameters: .classic
        )

        guard nearScore.colourCompatibility > 0,
              nearScore.colourCompatibility < 1,
              farScore.colourCompatibility == 0,
              !farScore.accepted
        else {
            throw VerificationError.nearColourCompatibilityUnexpected(
                near: nearScore.colourCompatibility,
                far: farScore.colourCompatibility
            )
        }
    }

    // MARK: - Stage 5: Merge Executor

    private static func verifySingleMergeLabelMapRewrite() throws {
        // 2x2: left column region 1, right column region 2.
        let sourceLabels: [UInt32] = [1, 2, 1, 2]
        let labelMap = RegionLabelMap(labels: sourceLabels, width: 2, height: 2)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]
        let candidates = [
            MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 2),
        ]

        let result = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: candidates,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 2, height: 2),
            parameters: .classic
        )

        guard result.decisions.count == 1 else {
            throw VerificationError.mergeDecisionCount(expected: 1, actual: result.decisions.count)
        }

        // Equal size → lower ID survives.
        guard result.decisions[0].survivingRegionID == 1,
              result.decisions[0].absorbedRegionID == 2
        else {
            throw VerificationError.mergeSurvivorMismatch
        }

        guard result.segmentationResult.labelMap.labels == [1, 1, 1, 1] else {
            throw VerificationError.labelMapIncorrect(
                expected: [1, 1, 1, 1],
                actual: result.segmentationResult.labelMap.labels
            )
        }

        guard result.segmentationResult.regionCount == 1 else {
            throw VerificationError.regionCountAfterMerge(
                expected: 1,
                actual: result.segmentationResult.regionCount
            )
        }
    }

    private static func verifyMergeDoesNotMutateSourceLabelMap() throws {
        let sourceLabels: [UInt32] = [1, 2, 1, 2]
        let labelMap = RegionLabelMap(labels: sourceLabels, width: 2, height: 2)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]

        _ = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: [
                MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 2),
            ],
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 2, height: 2),
            parameters: .classic
        )

        guard labelMap.labels == sourceLabels else {
            throw VerificationError.sourceLabelMapMutated
        }
    }

    private static func verifyDeterministicMergeOrdering() throws {
        // Three same-colour columns. Tiny region 2 should merge into 1 before
        // the weaker 1–3 pair is considered (and then conflict-skip 1–3 if needed).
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
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 2),
        ]

        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 400,
                perimeter: 40,
                thinnessRatio: 4,
                compactness: 0.7
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 8,
                perimeter: 12,
                thinnessRatio: 18,
                compactness: 0.3
            ),
            makeScoredRegion(
                id: 3,
                paletteIndex: 1,
                pixelCount: 350,
                perimeter: 38,
                thinnessRatio: 4,
                compactness: 0.68
            ),
        ]

        // Candidate pixel counts above are for scoring; label map still has 2 px each.
        // Rebuild regions to match scoring fixtures for executor survivor choice.
        let scoringRegions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 400),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 8),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 350),
        ]

        let candidates = [
            MergeCandidate(regionA: enriched[0], regionB: enriched[2], sharedBoundaryLength: 2),
            MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 8),
            MergeCandidate(regionA: enriched[1], regionB: enriched[2], sharedBoundaryLength: 2),
        ]

        let ordered = MergeExecutor.scoreAndOrder(
            candidates: candidates,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard ordered.count == 3 else {
            throw VerificationError.mergeOrderingCount
        }

        // Highest size-benefit pair (tiny 2 into large 1) should rank first.
        let firstPair = Set([ordered[0].candidate.regionA.id, ordered[0].candidate.regionB.id])
        guard firstPair == Set([UInt32(1), UInt32(2)]) else {
            throw VerificationError.mergeOrderingIncorrect
        }

        let first = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: scoringRegions,
            candidates: candidates,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            parameters: .classic
        )
        let second = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: scoringRegions,
            candidates: candidates,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            parameters: .classic
        )

        guard first.decisions == second.decisions,
              first.segmentationResult.labelMap.labels == second.segmentationResult.labelMap.labels
        else {
            throw VerificationError.nonDeterministicMerges
        }

        // Silence unused warning for structural regions fixture.
        _ = regions
    }

    private static func verifyConflictingMergesSkipped() throws {
        // Region 2 is the hub adjacent to both 1 and 3. After either 1←2 or
        // 3←2 applies, the other candidate that still references region 2 must
        // be skipped because 2 was absorbed.
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3,
                1, 2, 3,
            ],
            width: 3,
            height: 2
        )

        let tiny = makeScoredRegion(
            id: 2,
            paletteIndex: 1,
            pixelCount: 5,
            perimeter: 10,
            thinnessRatio: 20,
            compactness: 0.25
        )
        let left = makeScoredRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 500,
            perimeter: 50,
            thinnessRatio: 5,
            compactness: 0.7
        )
        let right = makeScoredRegion(
            id: 3,
            paletteIndex: 1,
            pixelCount: 480,
            perimeter: 48,
            thinnessRatio: 5,
            compactness: 0.68
        )

        let candidates = [
            MergeCandidate(regionA: left, regionB: tiny, sharedBoundaryLength: 8),
            MergeCandidate(regionA: tiny, regionB: right, sharedBoundaryLength: 8),
        ]

        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 500),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 5),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 480),
        ]

        let result = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: candidates,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            parameters: .classic
        )

        guard result.decisions.count == 1 else {
            throw VerificationError.conflictHandlingFailed(
                expectedDecisions: 1,
                actual: result.decisions.count
            )
        }

        let decision = result.decisions[0]
        guard decision.absorbedRegionID == 2,
              decision.survivingRegionID == 1 || decision.survivingRegionID == 3
        else {
            throw VerificationError.mergeSurvivorMismatch
        }

        // Absorbed hub must be gone; the non-surviving neighbour must remain.
        let labels = result.segmentationResult.labelMap.labels
        guard !labels.contains(2) else {
            throw VerificationError.labelMapIncorrect(
                expected: [decision.survivingRegionID],
                actual: labels
            )
        }

        let otherNeighbour: UInt32 = decision.survivingRegionID == 1 ? 3 : 1
        guard labels.contains(otherNeighbour) else {
            throw VerificationError.unaffectedRegionLost
        }
    }

    private static func verifyMergeAuditTrail() throws {
        let labelMap = RegionLabelMap(labels: [1, 2, 1, 2], width: 2, height: 2)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 10),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 10,
                perimeter: 8,
                thinnessRatio: 6.4,
                compactness: 0.6
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 4,
                thinnessRatio: 8,
                compactness: 0.4
            ),
        ]

        let result = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: [
                MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 2),
            ],
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 2, height: 2),
            parameters: .classic
        )

        let report = result.optimisationReport
        guard report.numberOfMergesApplied == 1,
              report.mergesApplied.count == 1,
              report.regionsBefore == 2,
              report.regionsAfter == 1,
              report.passesCompleted == 1,
              report.mergesApplied[0].mergeScore > 0
        else {
            throw VerificationError.auditTrailIncomplete
        }
    }

    private static func verifyRegionCountReduction() throws {
        // Four regions in a row; merge tiny noise into neighbours.
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3, 4,
                1, 2, 3, 4,
            ],
            width: 4,
            height: 2
        )

        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 300),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 5),
            makeFixtureRegion(id: 4, paletteIndex: 1, pixelCount: 280),
        ]

        let enriched = regions.map { region in
            makeScoredRegion(
                id: region.id,
                paletteIndex: region.paletteIndex,
                pixelCount: region.pixelCount,
                perimeter: max(region.pixelCount / 2, 4),
                thinnessRatio: region.pixelCount < 10 ? 40 : 8,
                compactness: region.pixelCount < 10 ? 0.2 : 0.7
            )
        }

        let candidates = [
            MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 6),
            MergeCandidate(regionA: enriched[1], regionB: enriched[2], sharedBoundaryLength: 2),
            MergeCandidate(regionA: enriched[2], regionB: enriched[3], sharedBoundaryLength: 6),
        ]

        let result = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: candidates,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 4, height: 2),
            parameters: .classic
        )

        guard result.optimisationReport.regionsBefore == 4,
              result.segmentationResult.regionCount < 4,
              result.optimisationReport.regionsAfter == result.segmentationResult.regionCount,
              result.optimisationReport.numberOfMergesApplied ==
                (4 - result.segmentationResult.regionCount)
        else {
            throw VerificationError.regionCountNotReduced(
                before: 4,
                after: result.segmentationResult.regionCount,
                merges: result.optimisationReport.numberOfMergesApplied
            )
        }
    }

    private static func verifyUnaffectedRegionsPreserved() throws {
        // Regions 1 and 2 merge; region 3 is separate and must be untouched.
        let labelMap = RegionLabelMap(
            labels: [
                1, 2, 3,
                1, 2, 3,
            ],
            width: 3,
            height: 2
        )

        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 200),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 3, paletteIndex: 2, pixelCount: 200),
        ]

        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 200,
                perimeter: 30,
                thinnessRatio: 4.5,
                compactness: 0.7
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 8,
                thinnessRatio: 16,
                compactness: 0.3
            ),
            makeScoredRegion(
                id: 3,
                paletteIndex: 2,
                pixelCount: 200,
                perimeter: 30,
                thinnessRatio: 4.5,
                compactness: 0.7
            ),
        ]

        // Only offer the same-colour 1–2 merge.
        let result = try MergeExecutor.executePass(
            labelMap: labelMap,
            regions: regions,
            candidates: [
                MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 4),
            ],
            palette: distinctColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            parameters: .classic
        )

        let labels = result.segmentationResult.labelMap.labels
        guard labels[2] == 3, labels[5] == 3 else {
            throw VerificationError.unaffectedRegionLost
        }

        guard result.segmentationResult.regions.contains(where: { $0.id == 3 }) else {
            throw VerificationError.unaffectedRegionLost
        }
    }

    // MARK: - Stage 6: Region Graph Builder

    private static func verifyRegionGraphBuilderIdentityRebuild() throws {
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2, 2,
                1, 1, 2, 2,
                3, 3, 3, 3,
            ],
            width: 4,
            height: 3
        )

        let source = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
                makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 4),
                makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 4),
            ],
            palette: distinctColourPalette
        )

        let rebuilt = try RegionGraphBuilder.rebuild(from: labelMap, sourceResult: source)

        guard rebuilt.regionCount == 3,
              rebuilt.regions.count == 3,
              rebuilt.statistics.totalRegions == 3
        else {
            throw VerificationError.regionGraphCountMismatch(
                expected: 3,
                actual: rebuilt.regionCount
            )
        }

        guard rebuilt.regions.map(\.id) == [1, 2, 3] else {
            throw VerificationError.regionGraphRegionIDsIncorrect
        }

        for region in rebuilt.regions {
            guard region.pixelCount == 4 else {
                throw VerificationError.regionGraphPixelCountMismatch
            }
        }

        // Horizontal adjacencies: 1–2 (length 2), 1–3 (length 2), 2–3 (length 2).
        guard rebuilt.adjacencyGraph.edges.count == 3 else {
            throw VerificationError.regionGraphAdjacencyMismatch(
                expected: 3,
                actual: rebuilt.adjacencyGraph.edges.count
            )
        }

        guard rebuilt.statistics.smallestRegionPixels == 4,
              rebuilt.statistics.largestRegionPixels == 4,
              rebuilt.statistics.regionsPerPaletteIndex[1] == 2,
              rebuilt.statistics.regionsPerPaletteIndex[2] == 1
        else {
            throw VerificationError.regionGraphStatisticsMismatch
        }
    }

    private static func verifyRegionGraphBuilderAfterMerge() throws {
        let sourceLabels: [UInt32] = [1, 2, 1, 2]
        let sourceMap = RegionLabelMap(labels: sourceLabels, width: 2, height: 2)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let source = try makeSourceSegmentation(
            labelMap: sourceMap,
            regions: regions,
            palette: sameColourPalette
        )

        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]

        let pass = try MergeExecutor.executePass(
            labelMap: sourceMap,
            regions: regions,
            candidates: [
                MergeCandidate(regionA: enriched[0], regionB: enriched[1], sharedBoundaryLength: 2),
            ],
            palette: sameColourPalette,
            quantisedImage: source.quantisedImage,
            parameters: .classic
        )

        // Rebuild independently from the same updated label map and compare.
        let independent = try RegionGraphBuilder.rebuild(
            from: pass.segmentationResult.labelMap,
            sourceResult: source
        )

        guard independent.regionCount == pass.segmentationResult.regionCount,
              independent.regions.map(\.id) == pass.segmentationResult.regions.map(\.id),
              independent.regions.map(\.pixelCount) == pass.segmentationResult.regions.map(\.pixelCount),
              independent.regions.map(\.paletteIndex) == pass.segmentationResult.regions.map(\.paletteIndex),
              independent.adjacencyGraph.edges == pass.segmentationResult.adjacencyGraph.edges,
              independent.statistics.totalRegions == pass.segmentationResult.statistics.totalRegions,
              independent.statistics.smallestRegionPixels
                == pass.segmentationResult.statistics.smallestRegionPixels,
              independent.statistics.largestRegionPixels
                == pass.segmentationResult.statistics.largestRegionPixels,
              independent.statistics.regionsPerPaletteIndex
                == pass.segmentationResult.statistics.regionsPerPaletteIndex
        else {
            throw VerificationError.regionGraphParityMismatch
        }
    }

    private static func verifyRegionGraphBuilderDoesNotMutateSource() throws {
        let labelMap = RegionLabelMap(labels: [1, 2, 1, 2], width: 2, height: 2)
        let sourceLabels = labelMap.labels
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 2),
        ]
        let source = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: regions,
            palette: distinctColourPalette
        )
        let sourceRegionIDs = source.regions.map(\.id)
        let sourcePalette = source.palette

        var mergedLabels = labelMap.labels
        MergeExecutor.applyMerge(absorbing: 2, into: 1, labels: &mergedLabels)
        let updated = RegionLabelMap(labels: mergedLabels, width: 2, height: 2)

        _ = try RegionGraphBuilder.rebuild(from: updated, sourceResult: source)

        guard labelMap.labels == sourceLabels,
              source.regions.map(\.id) == sourceRegionIDs,
              source.palette == sourcePalette
        else {
            throw VerificationError.regionGraphSourceMutated
        }
    }

    private static func verifyRegionGraphBuilderPalettePreservation() throws {
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2,
                1, 1, 2,
            ],
            width: 3,
            height: 2
        )

        let source = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
                makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 2),
            ],
            palette: distinctColourPalette
        )

        // Absorb region 2 into 1; surviving region 1 must keep palette index 1.
        var mergedLabels = labelMap.labels
        MergeExecutor.applyMerge(absorbing: 2, into: 1, labels: &mergedLabels)
        let updated = RegionLabelMap(labels: mergedLabels, width: 3, height: 2)

        let rebuilt = try RegionGraphBuilder.rebuild(from: updated, sourceResult: source)

        guard rebuilt.regionCount == 1,
              let only = rebuilt.regions.first,
              only.id == 1,
              only.paletteIndex == 1,
              only.pixelCount == 6
        else {
            throw VerificationError.regionGraphPaletteNotPreserved
        }

        guard rebuilt.palette == source.palette else {
            throw VerificationError.regionGraphPaletteNotPreserved
        }
    }

    // MARK: - Stage 6: Region Merge Engine

    private static func verifyRegionMergeEngineAppliesAcceptedCandidate() throws {
        // 2×2: left column region 1, right column region 2 (equal size → ID 1 survives).
        let labelMap = RegionLabelMap(labels: [1, 2, 1, 2], width: 2, height: 2)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.80)
            ),
        ]

        let result = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 2, height: 2),
            maximumMerges: 10
        )

        guard result.decisions.count == 1,
              result.decisions[0].survivingRegionID == 1,
              result.decisions[0].absorbedRegionID == 2
        else {
            throw VerificationError.mergeSurvivorMismatch
        }

        guard result.segmentationResult.labelMap.labels == [1, 1, 1, 1] else {
            throw VerificationError.labelMapIncorrect(
                expected: [1, 1, 1, 1],
                actual: result.segmentationResult.labelMap.labels
            )
        }

        guard result.segmentationResult.regionCount == 1 else {
            throw VerificationError.regionCountAfterMerge(
                expected: 1,
                actual: result.segmentationResult.regionCount
            )
        }
    }

    private static func verifyRegionMergeEngineLabelConsistency() throws {
        // Three horizontal blocks; merge 1←2, leave 3.
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2, 2, 3, 3,
                1, 1, 2, 2, 3, 3,
            ],
            width: 6,
            height: 2
        )
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 3, paletteIndex: 2, pixelCount: 4),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 4,
                thinnessRatio: 4,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 4,
                thinnessRatio: 4,
                compactness: 0.5
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.75)
            ),
        ]

        let result = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: distinctColourPalette,
            quantisedImage: try makeFixtureImage(width: 6, height: 2),
            maximumMerges: 10
        )

        let labels = result.segmentationResult.labelMap.labels
        guard labels == [1, 1, 1, 1, 3, 3, 1, 1, 1, 1, 3, 3] else {
            throw VerificationError.labelMapIncorrect(
                expected: [1, 1, 1, 1, 3, 3, 1, 1, 1, 1, 3, 3],
                actual: labels
            )
        }

        let regionIDs = Set(result.segmentationResult.regions.map(\.id))
        guard regionIDs == Set([1, 3]) else {
            throw VerificationError.regionMergeLabelInconsistent
        }

        for region in result.segmentationResult.regions {
            let counted = labels.filter { $0 == region.id }.count
            guard counted == region.pixelCount else {
                throw VerificationError.regionMergeLabelInconsistent
            }
        }

        // Absorbed ID must not appear in the label map or region list.
        guard !labels.contains(2),
              !result.segmentationResult.regions.contains(where: { $0.id == 2 })
        else {
            throw VerificationError.regionMergeLabelInconsistent
        }
    }

    private static func verifyRegionMergeEngineAdjacencyAfterMerge() throws {
        // 3×2: regions 1 | 2 | 3. Merge 1←2 → adjacency should be only 1–3.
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
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 3, paletteIndex: 2, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.70)
            ),
        ]

        let result = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: distinctColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            maximumMerges: 10
        )

        guard result.segmentationResult.adjacencyGraph.edges.count == 1,
              let edge = result.segmentationResult.adjacencyGraph.edges.first,
              edge.regionA == 1,
              edge.regionB == 3,
              edge.sharedBoundaryLength == 2
        else {
            throw VerificationError.regionMergeAdjacencyIncorrect
        }

        guard let region1 = result.segmentationResult.regions.first(where: { $0.id == 1 }),
              region1.neighborRegionIDs == [3],
              let region3 = result.segmentationResult.regions.first(where: { $0.id == 3 }),
              region3.neighborRegionIDs == [1]
        else {
            throw VerificationError.regionMergeAdjacencyIncorrect
        }
    }

    private static func verifyRegionMergeEngineRejectsDisconnectedRegions() throws {
        // Artificially disconnected label map for region 1 (two separate pixels).
        // RegionMergeEngine must refuse this as a post-merge result.
        let disconnectedMap = RegionLabelMap(
            labels: [
                1, 0, 1,
                0, 0, 0,
            ],
            width: 3,
            height: 2
        )
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 2),
        ]

        do {
            _ = try RegionMergeEngine.apply(
                scoredCandidates: [],
                labelMap: disconnectedMap,
                regions: regions,
                palette: sameColourPalette,
                quantisedImage: try makeFixtureImage(width: 3, height: 2),
                maximumMerges: 0
            )
            throw VerificationError.regionMergeDidNotDetectDisconnect
        } catch ColouringOptimisationError.disconnectedRegion(let regionID) {
            guard regionID == 1 else {
                throw VerificationError.regionMergeDidNotDetectDisconnect
            }
        }
    }

    private static func verifyRegionMergeEnginePreservesConnectivity() throws {
        // L-shaped region 1 adjacent to region 2; merge must stay 4-connected.
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2,
                1, 0, 2,
                1, 0, 0,
            ],
            width: 3,
            height: 3
        )
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 8,
                thinnessRatio: 16,
                compactness: 0.3
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 4,
                thinnessRatio: 8,
                compactness: 0.4
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 1
                ),
                score: makeAcceptedScore(total: 0.85)
            ),
        ]

        let result = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 3),
            maximumMerges: 10
        )

        guard result.segmentationResult.regionCount == 1,
              let only = result.segmentationResult.regions.first,
              only.id == 1,
              only.pixelCount == 6
        else {
            throw VerificationError.regionMergeConnectivityLost
        }

        // Connectivity validator inside apply already passed; double-check footprint.
        let ones = result.segmentationResult.labelMap.labels.filter { $0 == 1 }.count
        guard ones == 6,
              !result.segmentationResult.labelMap.labels.contains(2)
        else {
            throw VerificationError.regionMergeConnectivityLost
        }
    }

    private static func verifyRegionMergeEngineDeterminism() throws {
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2, 2,
                1, 1, 2, 2,
                3, 3, 3, 3,
            ],
            width: 4,
            height: 3
        )
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 4),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 4,
                thinnessRatio: 4,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 4,
                thinnessRatio: 4,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 3,
                paletteIndex: 1,
                pixelCount: 4,
                perimeter: 4,
                thinnessRatio: 4,
                compactness: 0.5
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.90)
            ),
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[1],
                    regionB: enriched[2],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.80)
            ),
        ]
        let image = try makeFixtureImage(width: 4, height: 3)

        let first = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette,
            quantisedImage: image,
            maximumMerges: 10
        )
        let second = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette,
            quantisedImage: image,
            maximumMerges: 10
        )

        guard first.decisions == second.decisions,
              first.segmentationResult.labelMap.labels
                == second.segmentationResult.labelMap.labels,
              first.segmentationResult.regions.map(\.id)
                == second.segmentationResult.regions.map(\.id),
              first.segmentationResult.adjacencyGraph.edges
                == second.segmentationResult.adjacencyGraph.edges
        else {
            throw VerificationError.regionMergeNonDeterministic
        }
    }

    private static func verifyRegionMergeEngineSkipsConflictsAndRejected() throws {
        // Hub region 2 adjacent to 1 and 3. Highest score absorbs 2 into 1;
        // second accepted candidate involving 2 must be skipped as conflict.
        // A rejected candidate must never apply.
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
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 2),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 2),
        ]
        let enriched = [
            makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
            makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 4,
                thinnessRatio: 8,
                compactness: 0.3
            ),
            makeScoredRegion(
                id: 3,
                paletteIndex: 1,
                pixelCount: 2,
                perimeter: 2,
                thinnessRatio: 2,
                compactness: 0.5
            ),
        ]
        let scored = [
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[1],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.95)
            ),
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[1],
                    regionB: enriched[2],
                    sharedBoundaryLength: 2
                ),
                score: makeAcceptedScore(total: 0.90)
            ),
            ScoredMergeCandidate(
                candidate: MergeCandidate(
                    regionA: enriched[0],
                    regionB: enriched[2],
                    sharedBoundaryLength: 0
                ),
                score: makeRejectedScore(total: 0.99)
            ),
        ]

        let result = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette,
            quantisedImage: try makeFixtureImage(width: 3, height: 2),
            maximumMerges: 10
        )

        guard result.decisions.count == 1,
              result.decisions[0].survivingRegionID == 1,
              result.decisions[0].absorbedRegionID == 2
        else {
            throw VerificationError.conflictHandlingFailed(
                expectedDecisions: 1,
                actual: result.decisions.count
            )
        }

        guard result.segmentationResult.labelMap.labels == [1, 1, 3, 1, 1, 3],
              result.segmentationResult.regionCount == 2
        else {
            throw VerificationError.labelMapIncorrect(
                expected: [1, 1, 3, 1, 1, 3],
                actual: result.segmentationResult.labelMap.labels
            )
        }
    }

    private static func makeAcceptedScore(total: Double) -> MergeScore {
        MergeScore(
            sizeBenefit: total,
            sharedEdgeStrength: total,
            colourCompatibility: 1.0,
            shapeImprovement: total,
            visualImpactPenalty: 0.0,
            detailPreservation: total,
            mergedShapeBenefit: total,
            placementSuitabilityBenefit: total,
            importancePenalty: 0.0,
            baseScore: total,
            totalScore: total,
            accepted: true,
            primaryReason: .balancedQualityGain
        )
    }

    private static func makeRejectedScore(total: Double) -> MergeScore {
        MergeScore(
            sizeBenefit: total,
            sharedEdgeStrength: total,
            colourCompatibility: 0.0,
            shapeImprovement: total,
            visualImpactPenalty: 0.0,
            detailPreservation: total,
            mergedShapeBenefit: total,
            placementSuitabilityBenefit: total,
            importancePenalty: 0.0,
            baseScore: total,
            totalScore: total,
            accepted: false,
            primaryReason: .excessiveColourDifference
        )
    }

    // MARK: - Stage 7: Multi-Pass Colouring Optimiser Engine

    private static func verifyMultiPassExecution() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 1,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.passesCompleted >= 2,
              result.optimisationReport.passSummaries.count == result.optimisationReport.passesCompleted,
              result.optimisationReport.numberOfMergesApplied >= 2
        else {
            throw VerificationError.multiPassDidNotExecuteMultiplePasses(
                passes: result.optimisationReport.passesCompleted,
                merges: result.optimisationReport.numberOfMergesApplied
            )
        }
    }

    private static func verifyPassOutputFeedsNextPass() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 4,
            maximumMergesPerPass: 1,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        let summaries = result.optimisationReport.passSummaries
        guard summaries.count >= 2 else {
            throw VerificationError.passChainingFailed
        }

        for index in 1..<summaries.count {
            let previous = summaries[index - 1]
            let current = summaries[index]
            guard current.regionsBefore == previous.regionsAfter,
                  current.passIndex == previous.passIndex + 1
            else {
                throw VerificationError.passChainingFailed
            }
        }
    }

    private static func verifyConvergenceStopsNaturally() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 20,
            maximumMergesPerPass: 10,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.passesCompleted < parameters.maximumPasses,
              result.optimisationReport.stopReason != .maximumPassesReached
        else {
            throw VerificationError.didNotConvergeNaturally(
                passes: result.optimisationReport.passesCompleted,
                reason: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyStopNoMergeCandidates() throws {
        let labelMap = RegionLabelMap(
            labels: [UInt32](repeating: 1, count: 16),
            width: 4,
            height: 4
        )
        let segmentation = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 16)],
            palette: sameColourPalette
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: makeParameters(basedOn: .classic, maximumPasses: 5)
            )
        )

        guard result.optimisationReport.stopReason == .noMergeCandidates,
              result.optimisationReport.passesCompleted == 0,
              result.optimisationReport.numberOfMergesApplied == 0,
              result.regionCount == 1
        else {
            throw VerificationError.stopReasonMismatch(
                expected: .noMergeCandidates,
                actual: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyStopNoCandidateAboveMinimumScore() throws {
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2, 2,
                1, 1, 2, 2,
                1, 1, 2, 2,
                1, 1, 2, 2,
            ],
            width: 4,
            height: 4
        )
        let segmentation = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: [
                makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 8),
                makeFixtureRegion(id: 2, paletteIndex: 2, pixelCount: 8),
            ],
            palette: distinctColourPalette
        )

        let parameters = makeParameters(
            basedOn: .masterpiece,
            maximumPasses: 5,
            minimumMergeScore: 0.95
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.stopReason == .noCandidateAboveMinimumScore,
              result.optimisationReport.passesCompleted == 0,
              result.optimisationReport.numberOfMergesApplied == 0,
              result.regionCount == 2
        else {
            throw VerificationError.stopReasonMismatch(
                expected: .noCandidateAboveMinimumScore,
                actual: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyStopNoFurtherImprovement() throws {
        // `maximumMergesPerPass: 0` yields accepted candidates but zero applied merges.
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 3,
            maximumMergesPerPass: 0,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.stopReason == .noFurtherImprovement,
              result.optimisationReport.passesCompleted == 1,
              result.optimisationReport.numberOfMergesApplied == 0,
              result.optimisationReport.passSummaries.first?.improvementAchieved == 0
        else {
            throw VerificationError.stopReasonMismatch(
                expected: .noFurtherImprovement,
                actual: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyStopMaximumPassesReached() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 2,
            maximumMergesPerPass: 1,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.stopReason == .maximumPassesReached,
              result.optimisationReport.passesCompleted == 2,
              result.optimisationReport.passSummaries.count == 2,
              result.optimisationReport.numberOfMergesApplied == 2
        else {
            throw VerificationError.stopReasonMismatch(
                expected: .maximumPassesReached,
                actual: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyStopTargetQualityReached() throws {
        let segmentation = try makeChainSegmentation()
        // Target 0.0 is always satisfied by the initial quality score.
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40,
            targetOptimisationQuality: 0.0
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.stopReason == .targetQualityReached,
              result.optimisationReport.passesCompleted == 0,
              result.optimisationReport.numberOfMergesApplied == 0,
              result.regionCount == segmentation.regionCount
        else {
            throw VerificationError.stopReasonMismatch(
                expected: .targetQualityReached,
                actual: result.optimisationReport.stopReason
            )
        }
    }

    private static func verifyPassImprovementStatistics() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 1,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        let summaries = result.optimisationReport.passSummaries
        guard !summaries.isEmpty else {
            throw VerificationError.optimisationReportInconsistent
        }

        for summary in summaries {
            let expectedImprovement = summary.regionsBefore - summary.regionsAfter
            guard summary.improvementAchieved == expectedImprovement,
                  summary.improvementAchieved == summary.mergesApplied,
                  summary.candidateCount >= summary.acceptedCandidateCount,
                  summary.acceptedCandidateCount >= summary.mergesApplied
            else {
                throw VerificationError.passImprovementStatisticsInvalid(
                    passIndex: summary.passIndex,
                    improvement: summary.improvementAchieved,
                    expected: expectedImprovement
                )
            }
        }
    }

    private static func verifyOptimiserDeterminism() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )
        let input = ColouringOptimisationInput(
            segmentationResult: segmentation,
            parameters: parameters
        )
        let engine = ColouringOptimiserEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.regions.map(\.id) == second.regions.map(\.id),
              first.optimisationReport.mergesApplied == second.optimisationReport.mergesApplied,
              first.optimisationReport.passesCompleted == second.optimisationReport.passesCompleted,
              first.optimisationReport.stopReason == second.optimisationReport.stopReason,
              first.optimisationReport.passSummaries == second.optimisationReport.passSummaries,
              first.qualityReport == second.qualityReport
        else {
            throw VerificationError.nonDeterministicOptimiser
        }
    }

    private static func verifyRegionCountNeverIncreases() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 8,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        let report = result.optimisationReport
        guard result.regionCount <= report.regionsBefore,
              report.regionsAfter == result.regionCount
        else {
            throw VerificationError.regionCountIncreased(
                before: report.regionsBefore,
                after: result.regionCount
            )
        }

        for summary in report.passSummaries {
            guard summary.regionsAfter <= summary.regionsBefore else {
                throw VerificationError.regionCountIncreased(
                    before: summary.regionsBefore,
                    after: summary.regionsAfter
                )
            }
            let expectedReduction = summary.regionsBefore - summary.regionsAfter
            guard summary.mergesApplied == expectedReduction else {
                throw VerificationError.regionCountMergeMismatch(
                    merges: summary.mergesApplied,
                    reduction: expectedReduction
                )
            }
        }

        let noiseMerges = report.paintabilityPipeline.noiseRemoval.mergesPerformed
        let shapeMerges = report.paintabilityPipeline.shapeRecoveryReport.regionsMerged
        let totalMerges = report.numberOfMergesApplied + noiseMerges + shapeMerges
        guard totalMerges == (report.regionsBefore - report.regionsAfter) else {
            throw VerificationError.regionCountMergeMismatch(
                merges: totalMerges,
                reduction: report.regionsBefore - report.regionsAfter
            )
        }
    }

    private static func verifyEngine2ImmutabilityAcrossOptimisation() throws {
        let segmentation = try makeChainSegmentation()
        let originalLabels = segmentation.labelMap.labels
        let originalRegionIDs = segmentation.regions.map(\.id)
        let originalRegionCount = segmentation.regionCount
        let originalPalette = segmentation.palette
        let originalEdges = segmentation.adjacencyGraph.edges

        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )

        _ = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard segmentation.labelMap.labels == originalLabels,
              segmentation.regions.map(\.id) == originalRegionIDs,
              segmentation.regionCount == originalRegionCount,
              segmentation.palette == originalPalette,
              segmentation.adjacencyGraph.edges == originalEdges
        else {
            throw VerificationError.engine2MutatedByOptimiser
        }
    }

    private static func verifyOptimisationReportConsistency() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        let report = result.optimisationReport
        let summaryMerges = report.passSummaries.reduce(0) { $0 + $1.mergesApplied }
        let noiseMerges = report.paintabilityPipeline.noiseRemoval.mergesPerformed
        let shapeMerges = report.paintabilityPipeline.shapeRecoveryReport.regionsMerged

        guard report.passesCompleted == report.passSummaries.count,
              report.numberOfMergesApplied == summaryMerges,
              report.numberOfMergesApplied == report.mergesApplied.count,
              report.regionsBefore == segmentation.regionCount,
              report.regionsAfter == result.regionCount,
              result.qualityReport.regionCount == result.regionCount,
              result.qualityReport.numberOfMergesApplied
                == report.numberOfMergesApplied + noiseMerges + shapeMerges
        else {
            throw VerificationError.optimisationReportInconsistent
        }

        let expectedReduction = Double(report.regionsBefore - report.regionsAfter)
            / Double(report.regionsBefore) * 100.0
        guard abs(report.percentageReduction - expectedReduction) < 0.0001 else {
            throw VerificationError.optimisationReportInconsistent
        }

        for (index, summary) in report.passSummaries.enumerated() {
            guard summary.passIndex == index + 1,
                  summary.improvementAchieved == summary.regionsBefore - summary.regionsAfter,
                  summary.improvementAchieved == summary.mergesApplied
            else {
                throw VerificationError.optimisationReportInconsistent
            }
        }
    }

    private static func verifyOptimisationCompletesWithinPassLimits() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 10,
            minimumMergeScore: 0.40
        )

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        guard result.optimisationReport.passesCompleted <= parameters.maximumPasses,
              result.optimisationReport.passSummaries.count <= parameters.maximumPasses
        else {
            throw VerificationError.exceededPassLimit(
                completed: result.optimisationReport.passesCompleted,
                limit: parameters.maximumPasses
            )
        }
    }

    private static func verifyStableFinalOutput() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 8,
            maximumMergesPerPass: 10,
            minimumMergeScore: 0.40
        )
        let input = ColouringOptimisationInput(
            segmentationResult: segmentation,
            parameters: parameters
        )
        let engine = ColouringOptimiserEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        // Converged output must be identical across runs and internally consistent.
        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.regions.map(\.id) == second.regions.map(\.id),
              first.adjacencyGraph.edges == second.adjacencyGraph.edges,
              first.optimisationReport.stopReason == second.optimisationReport.stopReason,
              first.optimisationReport.stopReason != .maximumPassesReached
                || first.optimisationReport.passesCompleted == parameters.maximumPasses,
              first.qualityReport.overallQualityScore == second.qualityReport.overallQualityScore
        else {
            throw VerificationError.unstableFinalOutput
        }
    }

    // MARK: - Stage 8A: Pipeline Integration

    private static func verifyFullGenerationPipeline() throws {
        let image = try makeTwoColourFixtureImage(width: 16, height: 8)
        let quantisation = try KMeansColourQuantisationEngine().process(
            ColourQuantisationInput(image: image, colourCount: 8)
        )
        let segmentation = try ConnectedComponentSmartSegmentationEngine().process(
            SmartSegmentationInput(quantisationResult: quantisation)
        )
        let sourceLabels = segmentation.labelMap.labels

        let optimisation = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: .preset(for: .classic)
            )
        )
        let preview = try RegionPreviewRenderer.render(labelMap: optimisation.labelMap)

        guard segmentation.regionCount > 0,
              optimisation.regionCount > 0,
              optimisation.regionCount <= segmentation.regionCount,
              preview.width == optimisation.labelMap.width,
              preview.height == optimisation.labelMap.height,
              segmentation.labelMap.labels == sourceLabels
        else {
            throw VerificationError.pipelineIntegrationFailed
        }
    }

    private static func verifyPreviewUsesOptimisedSegmentation() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )

        let optimisation = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )

        let optimisedPreview = try RegionPreviewRenderer.render(labelMap: optimisation.labelMap)
        let rawPreview = try RegionPreviewRenderer.render(labelMap: segmentation.labelMap)

        guard optimisedPreview.width == optimisation.labelMap.width,
              optimisedPreview.height == optimisation.labelMap.height,
              optimisation.regionCount < segmentation.regionCount
        else {
            throw VerificationError.previewNotFromOptimisedSegmentation
        }

        // When merges reduce region count, the optimised label map must differ from Engine 2.
        guard optimisation.labelMap.labels != segmentation.labelMap.labels else {
            throw VerificationError.previewNotFromOptimisedSegmentation
        }

        // Sanity: both previews are valid images of the same dimensions.
        guard rawPreview.width == optimisedPreview.width,
              rawPreview.height == optimisedPreview.height
        else {
            throw VerificationError.previewNotFromOptimisedSegmentation
        }
    }

    private static func verifyPipelineOptimiserDeterminism() throws {
        let image = try makeTwoColourFixtureImage(width: 16, height: 8)
        let quantisation = try KMeansColourQuantisationEngine().process(
            ColourQuantisationInput(image: image, colourCount: 8)
        )
        let segmentation = try ConnectedComponentSmartSegmentationEngine().process(
            SmartSegmentationInput(quantisationResult: quantisation)
        )
        let input = ColouringOptimisationInput(
            segmentationResult: segmentation,
            parameters: .preset(for: .classic)
        )
        let engine = ColouringOptimiserEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.labelMap.labels == second.labelMap.labels,
              first.regionCount == second.regionCount,
              first.optimisationReport.mergesApplied == second.optimisationReport.mergesApplied,
              first.optimisationReport.stopReason == second.optimisationReport.stopReason
        else {
            throw VerificationError.nonDeterministicPipelineOptimiser
        }
    }

    private static func verifyPipelineEngine2Immutability() throws {
        let image = try makeTwoColourFixtureImage(width: 16, height: 8)
        let quantisation = try KMeansColourQuantisationEngine().process(
            ColourQuantisationInput(image: image, colourCount: 8)
        )
        let segmentation = try ConnectedComponentSmartSegmentationEngine().process(
            SmartSegmentationInput(quantisationResult: quantisation)
        )

        let originalLabels = segmentation.labelMap.labels
        let originalRegionCount = segmentation.regionCount
        let originalRegionIDs = segmentation.regions.map(\.id)

        _ = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: .preset(for: .classic)
            )
        )

        guard segmentation.labelMap.labels == originalLabels,
              segmentation.regionCount == originalRegionCount,
              segmentation.regions.map(\.id) == originalRegionIDs
        else {
            throw VerificationError.pipelineEngine2Mutated
        }
    }

    private static func verifyPipelineOptimisationReporting() throws {
        let segmentation = try makeChainSegmentation()
        let parameters = makeParameters(
            basedOn: .classic,
            maximumPasses: 5,
            maximumMergesPerPass: 2,
            minimumMergeScore: 0.40
        )

        let optimisation = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: parameters
            )
        )
        let report = optimisation.optimisationReport

        guard report.regionsBefore == segmentation.regionCount,
              report.regionsAfter == optimisation.regionCount,
              report.passesCompleted >= 1,
              report.numberOfMergesApplied == report.mergesApplied.count,
              report.numberOfMergesApplied == (report.regionsBefore - report.regionsAfter)
        else {
            throw VerificationError.pipelineReportIncomplete
        }

        // Stop reason must be one of the known cases (description non-empty).
        guard !report.stopReason.description.isEmpty else {
            throw VerificationError.pipelineReportIncomplete
        }
    }

    /// Left half one colour, right half another — yields multiple Engine 2 regions.
    private static func makeTwoColourFixtureImage(width: Int, height: Int) throws -> CGImage {
        var data = [UInt8](repeating: 255, count: width * height * 4)
        let midX = width / 2

        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                if x < midX {
                    data[offset] = 40
                    data[offset + 1] = 80
                    data[offset + 2] = 220
                } else {
                    data[offset] = 220
                    data[offset + 1] = 60
                    data[offset + 2] = 50
                }
            }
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

    /// Four same-colour regions in a row — multiple passes when merges-per-pass is 1.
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
            palette: sameColourPalette
        )
    }

    private static func makeParameters(
        basedOn base: ColouringOptimisationParameters,
        maximumPasses: Int? = nil,
        maximumMergesPerPass: Int? = nil,
        minimumMergeScore: Double? = nil,
        minimumPaintablePixels: Int? = nil,
        targetOptimisationQuality: Double? = nil
    ) -> ColouringOptimisationParameters {
        ColouringOptimisationParameters(
            minimumPaintablePixels: minimumPaintablePixels ?? base.minimumPaintablePixels,
            maximumThinnessRatio: base.maximumThinnessRatio,
            minimumCompactness: base.minimumCompactness,
            minimumSharedBoundaryPixels: base.minimumSharedBoundaryPixels,
            maximumPaletteDistance: base.maximumPaletteDistance,
            minimumMergeScore: minimumMergeScore ?? base.minimumMergeScore,
            maximumMergesPerPass: maximumMergesPerPass ?? base.maximumMergesPerPass,
            maximumPasses: maximumPasses ?? base.maximumPasses,
            targetOptimisationQuality: targetOptimisationQuality ?? base.targetOptimisationQuality,
            ruleWeights: base.ruleWeights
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

    private static let sameColourPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 200, green: 80, blue: 90),
    ]

    private static let distinctColourPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 220, green: 40, blue: 40),
        PaletteColour(index: 2, red: 40, green: 60, blue: 220),
    ]

    /// Two colours within Classic `maximumPaletteDistance` (60).
    private static let nearColourPalette: [PaletteColour] = [
        PaletteColour(index: 1, red: 200, green: 80, blue: 90),
        PaletteColour(index: 2, red: 210, green: 85, blue: 95),
    ]

    private static func makeScoredRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int,
        perimeter: Int,
        thinnessRatio: Double,
        compactness: Double,
        aspectRatio: Double = 1.0
    ) -> EnrichedRegion {
        EnrichedRegion(
            region: makeFixtureRegion(id: id, paletteIndex: paletteIndex, pixelCount: pixelCount),
            shapeMetrics: RegionShapeMetrics(
                perimeter: perimeter,
                thinnessRatio: thinnessRatio,
                compactness: compactness,
                boundingBoxAspectRatio: aspectRatio
            )
        )
    }

    // MARK: - Stage 3.3 Merge Quality

    private static func verifyMergeQualityFactorWeights() throws {
        for parameters in [
            ColouringOptimisationParameters.relax,
            .classic,
            .masterpiece,
        ] {
            let total = parameters.ruleWeights.total
            guard abs(total - 1.0) < 0.0001 else {
                throw VerificationError.mergeQualityWeightsInvalid(total: total)
            }
            guard parameters.ruleWeights.mergedShapeBenefit > 0,
                  parameters.ruleWeights.placementSuitabilityBenefit > 0
            else {
                throw VerificationError.mergeQualityWeightsInvalid(total: total)
            }
        }

        guard ColouringOptimisationParameters.relax.ruleWeights.detailPreservation
            < ColouringOptimisationParameters.masterpiece.ruleWeights.detailPreservation
        else {
            throw VerificationError.detailPreservationOrdering
        }

        guard ColouringOptimisationParameters.relax.ruleWeights.importancePenalty
            < ColouringOptimisationParameters.classic.ruleWeights.importancePenalty,
              ColouringOptimisationParameters.classic.ruleWeights.importancePenalty
            < ColouringOptimisationParameters.masterpiece.ruleWeights.importancePenalty
        else {
            throw VerificationError.detailPreservationOrdering
        }
    }

    private static func verifyMergedShapeBenefitPrefersImprovingUnions() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 40,
                perimeter: 80,
                thinnessRatio: 160,
                compactness: 0.03,
                aspectRatio: 12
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

        guard score.mergedShapeBenefit > 0.2,
              score.placementSuitabilityBenefit >= 0,
              score.accepted
        else {
            throw VerificationError.mergedShapeBenefitTooLow(
                actual: score.mergedShapeBenefit
            )
        }
    }

    private static func verifyFragmentationGateRejectsWorseningSlivers() throws {
        let candidate = MergeCandidate(
            regionA: makeScoredRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 50,
                perimeter: 100,
                thinnessRatio: 200,
                compactness: 0.06
            ),
            regionB: makeScoredRegion(
                id: 2,
                paletteIndex: 1,
                pixelCount: 50,
                perimeter: 100,
                thinnessRatio: 200,
                compactness: 0.06
            ),
            sharedBoundaryLength: 2
        )

        let score = MergeScoringEngine.score(
            candidate: candidate,
            palette: sameColourPalette,
            parameters: .classic
        )

        guard !score.accepted,
              score.primaryReason == .increasedFragmentation
        else {
            throw VerificationError.fragmentationGateFailed(
                accepted: score.accepted,
                reason: score.primaryReason
            )
        }
    }

    private static func verifyMergeQualityReasonsAreDeterministic() throws {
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

        guard first == second,
              first.primaryReason.isAcceptance
        else {
            throw VerificationError.mergeQualityReasonsNonDeterministic
        }
    }

    private static func verifyMergeQualityDiagnosticsPopulateReport() throws {
        let segmentation = try makeChainSegmentation()
        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: makeParameters(
                    basedOn: .classic,
                    maximumPasses: 3,
                    maximumMergesPerPass: 2,
                    minimumMergeScore: 0.40
                )
            )
        )

        let report = result.optimisationReport
        guard report.reasonCounts.totalAcceptedReasons + report.reasonCounts.totalRejectedReasons > 0
            || report.numberOfMergesApplied == 0
        else {
            throw VerificationError.mergeQualityDiagnosticsMissing
        }

        for decision in report.mergesApplied {
            guard decision.primaryReason.isAcceptance else {
                throw VerificationError.mergeQualityDiagnosticsMissing
            }
        }
    }

    private static func verifyMergeQualityReducesUndesirableRegions() throws {
        // 4×4 grid with many tiny same-colour cells that should merge.
        let labels: [UInt32] = [
            1, 1, 2, 2,
            1, 1, 2, 2,
            3, 3, 4, 4,
            3, 3, 4, 4,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 4, height: 4)
        let regions = [
            makeFixtureRegion(id: 1, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 2, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 3, paletteIndex: 1, pixelCount: 4),
            makeFixtureRegion(id: 4, paletteIndex: 1, pixelCount: 4),
        ]
        let segmentation = try makeSourceSegmentation(
            labelMap: labelMap,
            regions: regions,
            palette: sameColourPalette
        )

        let beforeEnriched = try RegionMetricsEnricher.enrich(
            labelMap: segmentation.labelMap,
            regions: segmentation.regions
        )
        let beforeTiny = beforeEnriched.filter {
            $0.region.pixelCount < ColouringOptimisationParameters.classic.minimumPaintablePixels
        }.count

        let result = try ColouringOptimiserEngine().process(
            ColouringOptimisationInput(
                segmentationResult: segmentation,
                parameters: makeParameters(
                    basedOn: .classic,
                    maximumPasses: 4,
                    maximumMergesPerPass: 4,
                    minimumMergeScore: 0.40,
                    minimumPaintablePixels: 8
                )
            )
        )

        let afterTiny = result.regions.filter {
            $0.pixelCount < 8
        }.count

        guard result.regionCount <= segmentation.regionCount,
              afterTiny <= beforeTiny,
              result.optimisationReport.reasonCounts.totalAcceptedReasons
                + result.optimisationReport.reasonCounts.totalRejectedReasons >= 0
        else {
            throw VerificationError.mergeQualityDidNotImprove(
                beforeTiny: beforeTiny,
                afterTiny: afterTiny,
                beforeRegions: segmentation.regionCount,
                afterRegions: result.regionCount
            )
        }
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
                  parameters.minimumMergeScore < 1,
                  parameters.targetOptimisationQuality >= 0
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

    nonisolated enum VerificationError: Error, CustomStringConvertible {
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
        case aspectRatioShapeImprovementTooLow(expectedAtLeast: Double, actual: Double)
        case relaxDidNotAcceptBorderlineMerge(score: MergeScore)
        case masterpieceDidNotRejectBorderlineMerge(score: MergeScore)
        case masterpieceScoreNotStricter
        case nonDeterministicScoring
        case scoreAllCountMismatch(expected: Int, actual: Int)
        case scoreAllOutcomesUnexpected
        case sharedEdgeOrdering
        case nearColourCompatibilityUnexpected(near: Double, far: Double)
        case mergeDecisionCount(expected: Int, actual: Int)
        case mergeSurvivorMismatch
        case labelMapIncorrect(expected: [UInt32], actual: [UInt32])
        case regionCountAfterMerge(expected: Int, actual: Int)
        case sourceLabelMapMutated
        case mergeOrderingCount
        case mergeOrderingIncorrect
        case nonDeterministicMerges
        case conflictHandlingFailed(expectedDecisions: Int, actual: Int)
        case auditTrailIncomplete
        case regionCountNotReduced(before: Int, after: Int, merges: Int)
        case unaffectedRegionLost
        case regionGraphCountMismatch(expected: Int, actual: Int)
        case regionGraphRegionIDsIncorrect
        case regionGraphPixelCountMismatch
        case regionGraphAdjacencyMismatch(expected: Int, actual: Int)
        case regionGraphStatisticsMismatch
        case regionGraphParityMismatch
        case regionGraphSourceMutated
        case regionGraphPaletteNotPreserved
        case regionMergeLabelInconsistent
        case regionMergeAdjacencyIncorrect
        case regionMergeDidNotDetectDisconnect
        case regionMergeConnectivityLost
        case regionMergeNonDeterministic
        case multiPassDidNotExecuteMultiplePasses(passes: Int, merges: Int)
        case passChainingFailed
        case didNotConvergeNaturally(passes: Int, reason: OptimisationStopReason)
        case stopReasonMismatch(expected: OptimisationStopReason, actual: OptimisationStopReason)
        case nonDeterministicOptimiser
        case regionCountIncreased(before: Int, after: Int)
        case regionCountMergeMismatch(merges: Int, reduction: Int)
        case engine2MutatedByOptimiser
        case optimisationReportInconsistent
        case exceededPassLimit(completed: Int, limit: Int)
        case passImprovementStatisticsInvalid(passIndex: Int, improvement: Int, expected: Int)
        case unstableFinalOutput
        case pipelineIntegrationFailed
        case previewNotFromOptimisedSegmentation
        case nonDeterministicPipelineOptimiser
        case pipelineEngine2Mutated
        case pipelineReportIncomplete
        case mergeQualityWeightsInvalid(total: Double)
        case mergedShapeBenefitTooLow(actual: Double)
        case fragmentationGateFailed(accepted: Bool, reason: MergeQualityReason)
        case mergeQualityReasonsNonDeterministic
        case mergeQualityDiagnosticsMissing
        case mergeQualityDidNotImprove(
            beforeTiny: Int,
            afterTiny: Int,
            beforeRegions: Int,
            afterRegions: Int
        )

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
            case .aspectRatioShapeImprovementTooLow(let expectedAtLeast, let actual):
                "Expected shapeImprovement at least \(expectedAtLeast) from aspect ratio, found \(actual)."
            case .relaxDidNotAcceptBorderlineMerge(let score):
                "Relax should accept the borderline same-colour merge; score=\(score.totalScore)."
            case .masterpieceDidNotRejectBorderlineMerge(let score):
                "Masterpiece should reject the borderline same-colour merge; score=\(score.totalScore)."
            case .masterpieceScoreNotStricter:
                "Masterpiece totalScore should be lower than Relax for the same borderline fixture."
            case .nonDeterministicScoring:
                "MergeScoringEngine produced different results for identical input."
            case .scoreAllCountMismatch(let expected, let actual):
                "scoreAll should return \(expected) scores, found \(actual)."
            case .scoreAllOutcomesUnexpected:
                "scoreAll accept/reject outcomes did not match the fixture expectations."
            case .sharedEdgeOrdering:
                "Stronger shared boundaries should produce higher sharedEdgeStrength and totalScore."
            case .nearColourCompatibilityUnexpected(let near, let far):
                "Near colours should score between 0 and 1 (\(near)); far colours should score 0 (\(far))."
            case .mergeDecisionCount(let expected, let actual):
                "Expected \(expected) merge decisions, found \(actual)."
            case .mergeSurvivorMismatch:
                "Merge survivor/absorbed region IDs did not match the expected deterministic rule."
            case .labelMapIncorrect(let expected, let actual):
                "Label map after merge expected \(expected), found \(actual)."
            case .regionCountAfterMerge(let expected, let actual):
                "Expected \(expected) regions after merge, found \(actual)."
            case .sourceLabelMapMutated:
                "MergeExecutor mutated the source RegionLabelMap instead of working from a copy."
            case .mergeOrderingCount:
                "scoreAndOrder did not return one entry per candidate."
            case .mergeOrderingIncorrect:
                "Highest-scoring merge candidate was not ordered first."
            case .nonDeterministicMerges:
                "MergeExecutor produced different decisions or label maps for identical input."
            case .conflictHandlingFailed(let expectedDecisions, let actual):
                "Expected \(expectedDecisions) non-conflicting merges, found \(actual)."
            case .auditTrailIncomplete:
                "OptimisationReport did not record a complete merge audit trail."
            case .regionCountNotReduced(let before, let after, let merges):
                "Expected region count to fall from \(before); after=\(after), merges=\(merges)."
            case .unaffectedRegionLost:
                "A region that was not part of any applied merge was modified or removed."
            case .regionGraphCountMismatch(let expected, let actual):
                "RegionGraphBuilder expected \(expected) regions, found \(actual)."
            case .regionGraphRegionIDsIncorrect:
                "RegionGraphBuilder region IDs were not the expected sorted surviving set."
            case .regionGraphPixelCountMismatch:
                "RegionGraphBuilder pixel counts did not match the label map footprint."
            case .regionGraphAdjacencyMismatch(let expected, let actual):
                "RegionGraphBuilder expected \(expected) adjacency edges, found \(actual)."
            case .regionGraphStatisticsMismatch:
                "RegionGraphBuilder statistics did not match the rebuilt regions."
            case .regionGraphParityMismatch:
                "RegionGraphBuilder output did not match MergeExecutor's rebuilt SmartSegmentationResult."
            case .regionGraphSourceMutated:
                "RegionGraphBuilder mutated its source SmartSegmentationResult or label map."
            case .regionGraphPaletteNotPreserved:
                "RegionGraphBuilder did not preserve surviving region palette assignments."
            case .regionMergeLabelInconsistent:
                "RegionMergeEngine left the label map inconsistent with region metadata."
            case .regionMergeAdjacencyIncorrect:
                "RegionMergeEngine adjacency graph or neighbour lists were incorrect after merge."
            case .regionMergeDidNotDetectDisconnect:
                "RegionMergeEngine accepted a disconnected region instead of throwing."
            case .regionMergeConnectivityLost:
                "RegionMergeEngine produced a merge that lost 4-connectivity."
            case .regionMergeNonDeterministic:
                "RegionMergeEngine produced different results for identical input."
            case .multiPassDidNotExecuteMultiplePasses(let passes, let merges):
                "Expected multiple optimisation passes; completed=\(passes), merges=\(merges)."
            case .passChainingFailed:
                "Pass summaries do not show each pass consuming the previous pass output."
            case .didNotConvergeNaturally(let passes, let reason):
                "Optimisation should stop before maximumPasses; completed=\(passes), reason=\(reason)."
            case .stopReasonMismatch(let expected, let actual):
                "Expected stop reason \(expected), found \(actual)."
            case .nonDeterministicOptimiser:
                "ColouringOptimiserEngine produced different results for identical input."
            case .regionCountIncreased(let before, let after):
                "Region count increased from \(before) to \(after) during optimisation."
            case .regionCountMergeMismatch(let merges, let reduction):
                "Merge count \(merges) does not match region reduction \(reduction)."
            case .engine2MutatedByOptimiser:
                "ColouringOptimiserEngine mutated the original Engine 2 SmartSegmentationResult."
            case .optimisationReportInconsistent:
                "OptimisationReport fields are inconsistent with pass summaries or final result."
            case .exceededPassLimit(let completed, let limit):
                "Optimisation completed \(completed) passes, exceeding limit \(limit)."
            case .passImprovementStatisticsInvalid(let passIndex, let improvement, let expected):
                "Pass \(passIndex) improvementAchieved=\(improvement), expected \(expected)."
            case .unstableFinalOutput:
                "Optimisation final output was not stable across identical runs."
            case .pipelineIntegrationFailed:
                "Engine 1 → Engine 2 → Optimiser → Renderer pipeline failed verification."
            case .previewNotFromOptimisedSegmentation:
                "Region preview was not generated from the optimised segmentation label map."
            case .nonDeterministicPipelineOptimiser:
                "Full pipeline optimisation produced different results for identical input."
            case .pipelineEngine2Mutated:
                "Pipeline integration mutated the Engine 2 SmartSegmentationResult."
            case .pipelineReportIncomplete:
                "Pipeline optimisation report was missing required before/after/pass/merge/stop fields."
            case .mergeQualityWeightsInvalid(let total):
                "Merge quality rule weights must include new factors and sum to 1.0; found \(total)."
            case .mergedShapeBenefitTooLow(let actual):
                "Expected mergedShapeBenefit to reward improving unions; found \(actual)."
            case .fragmentationGateFailed(let accepted, let reason):
                "Fragmentation gate should reject worsening slivers; accepted=\(accepted), reason=\(reason)."
            case .mergeQualityReasonsNonDeterministic:
                "Merge quality primary reasons were not deterministic for identical input."
            case .mergeQualityDiagnosticsMissing:
                "OptimisationReport is missing merge quality reason diagnostics."
            case .mergeQualityDidNotImprove(let beforeTiny, let afterTiny, let beforeRegions, let afterRegions):
                "Expected tiny/region counts not to worsen; tiny \(beforeTiny)→\(afterTiny), regions \(beforeRegions)→\(afterRegions)."
            }
        }
    }
}

#endif
