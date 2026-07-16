//
//  NumberPlacementVerification.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Stage 8 verification for Engine 4: Number Placement.
nonisolated enum NumberPlacementVerification {
    static func run() throws {
        try verifyConvexRegionPlacement()
        try verifyConcaveRegionPlacement()
        try verifyVerySmallRegionPlacement()
        try verifyLongThinRegionPlacement()
        try verifyRegionWithHolePlacement()
        try verifyPlacementDeterminism()
        try verifyEveryLabelInsideRegion()
        try verifyEveryRegionReceivesPlacement()
        try verifyPlacementMetadataRecorded()
        try verifyFallbackForTinyRegions()
        try verifyPrimaryForLargeInterior()
        try verifyDoesNotMutateSourceLabelMap()
        try verifyInputFromOptimisationResult()
        // Phase 3.4 — placement quality + performance
        try verifyPixelIndexMatchesFullScan()
        try verifyParameterWeights()
        try verifyCandidatePruningIsDeterministic()
        try verifyPlacementReportAggregates()
        try verifySinglePassIndexImprovesScanCost()
        print("NumberPlacementVerification: all Stage 8 checks passed.")
    }

    // MARK: - Convex

    private static func verifyConvexRegionPlacement() throws {
        // 6×6 solid square — centroid and deepest interior should coincide near centre.
        let labelMap = RegionLabelMap(
            labels: [UInt32](repeating: 1, count: 36),
            width: 6,
            height: 6
        )
        let region = makeRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 36,
            boundingBox: CGRect(x: 0, y: 0, width: 6, height: 6),
            centroid: CGPoint(x: 2.5, y: 2.5)
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first else {
            throw VerificationError.missingPlacement(regionID: 1)
        }

        guard isInside(placement.position, regionID: 1, labelMap: labelMap) else {
            throw VerificationError.labelOutsideRegion(regionID: 1, position: placement.position)
        }

        // Deepest interior of a 6×6 block has clearance 2 at pixels (2,2),(2,3),(3,2),(3,3).
        // Deterministic tie-break picks lowest y then lowest x → (2, 2).
        guard placement.position.x == 2, placement.position.y == 2 else {
            throw VerificationError.unexpectedPosition(
                regionID: 1,
                expected: CGPoint(x: 2, y: 2),
                actual: placement.position
            )
        }

        guard placement.method == .primary, placement.qualityScore > 0 else {
            throw VerificationError.unexpectedMethod(
                regionID: 1,
                expected: .primary,
                actual: placement.method
            )
        }
    }

    // MARK: - Concave

    private static func verifyConcaveRegionPlacement() throws {
        // C-shaped region (concave). Arithmetic centroid can fall in the gap;
        // placement must still land on a region pixel.
        //
        // Labels (8×6):
        // 1 1 1 1 1 1 0 0
        // 1 1 1 1 1 1 0 0
        // 1 1 0 0 0 0 0 0
        // 1 1 0 0 0 0 0 0
        // 1 1 1 1 1 1 0 0
        // 1 1 1 1 1 1 0 0
        let labels: [UInt32] = [
            1, 1, 1, 1, 1, 1, 0, 0,
            1, 1, 1, 1, 1, 1, 0, 0,
            1, 1, 0, 0, 0, 0, 0, 0,
            1, 1, 0, 0, 0, 0, 0, 0,
            1, 1, 1, 1, 1, 1, 0, 0,
            1, 1, 1, 1, 1, 1, 0, 0,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 8, height: 6)
        let pixelCount = labels.filter { $0 == 1 }.count
        let centroid = arithmeticCentroid(labels: labels, width: 8, height: 6, regionID: 1)
        let region = makeRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: pixelCount,
            boundingBox: CGRect(x: 0, y: 0, width: 6, height: 6),
            centroid: centroid
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first else {
            throw VerificationError.missingPlacement(regionID: 1)
        }

        guard isInside(placement.position, regionID: 1, labelMap: labelMap) else {
            throw VerificationError.labelOutsideRegion(regionID: 1, position: placement.position)
        }

        // Centroid of this C-shape typically falls near the open mouth (outside).
        // Placement must not use the raw centroid if it is outside.
        let centroidInside = isInside(centroid, regionID: 1, labelMap: labelMap)
        if !centroidInside {
            guard placement.position != CGPoint(x: centroid.x.rounded(.towardZero), y: centroid.y.rounded(.towardZero))
                || isInside(placement.position, regionID: 1, labelMap: labelMap)
            else {
                throw VerificationError.concaveUsedExteriorCentroid
            }
        }
    }

    // MARK: - Very small

    private static func verifyVerySmallRegionPlacement() throws {
        let labelMap = RegionLabelMap(
            labels: [
                0, 0, 0,
                0, 1, 0,
                0, 0, 0,
            ],
            width: 3,
            height: 3
        )
        let region = makeRegion(
            id: 1,
            paletteIndex: 2,
            pixelCount: 1,
            boundingBox: CGRect(x: 1, y: 1, width: 1, height: 1),
            centroid: CGPoint(x: 1, y: 1)
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first,
              placement.position == CGPoint(x: 1, y: 1),
              placement.method == .fallback,
              isInside(placement.position, regionID: 1, labelMap: labelMap)
        else {
            throw VerificationError.smallRegionPlacementFailed
        }
    }

    // MARK: - Long thin

    private static func verifyLongThinRegionPlacement() throws {
        // 1×10 horizontal strip — every pixel is a boundary pixel.
        var labels = [UInt32](repeating: 0, count: 10 * 3)
        for x in 0..<10 {
            labels[1 * 10 + x] = 1
        }
        let labelMap = RegionLabelMap(labels: labels, width: 10, height: 3)
        let region = makeRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 10,
            boundingBox: CGRect(x: 0, y: 1, width: 10, height: 1),
            centroid: CGPoint(x: 4.5, y: 1)
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first,
              isInside(placement.position, regionID: 1, labelMap: labelMap),
              placement.position.y == 1,
              placement.method == .fallback
        else {
            throw VerificationError.thinRegionPlacementFailed
        }

        // Closest to centroid (4.5, 1) among integer pixels → x=4 or x=5;
        // tie-break prefers lower x → 4.
        guard placement.position.x == 4 else {
            throw VerificationError.unexpectedPosition(
                regionID: 1,
                expected: CGPoint(x: 4, y: 1),
                actual: placement.position
            )
        }
    }

    // MARK: - Hole

    private static func verifyRegionWithHolePlacement() throws {
        // Donut: region 1 surrounds a 2×2 hole of unassigned (0) pixels.
        //
        // 1 1 1 1 1 1
        // 1 1 1 1 1 1
        // 1 1 0 0 1 1
        // 1 1 0 0 1 1
        // 1 1 1 1 1 1
        // 1 1 1 1 1 1
        let labels: [UInt32] = [
            1, 1, 1, 1, 1, 1,
            1, 1, 1, 1, 1, 1,
            1, 1, 0, 0, 1, 1,
            1, 1, 0, 0, 1, 1,
            1, 1, 1, 1, 1, 1,
            1, 1, 1, 1, 1, 1,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 6, height: 6)
        let pixelCount = labels.filter { $0 == 1 }.count
        let centroid = arithmeticCentroid(labels: labels, width: 6, height: 6, regionID: 1)
        let region = makeRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: pixelCount,
            boundingBox: CGRect(x: 0, y: 0, width: 6, height: 6),
            centroid: centroid
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first else {
            throw VerificationError.missingPlacement(regionID: 1)
        }

        guard isInside(placement.position, regionID: 1, labelMap: labelMap) else {
            throw VerificationError.labelOutsideRegion(regionID: 1, position: placement.position)
        }

        // Must not place inside the hole.
        let x = Int(placement.position.x)
        let y = Int(placement.position.y)
        guard !(x >= 2 && x <= 3 && y >= 2 && y <= 3) else {
            throw VerificationError.placedInsideHole(position: placement.position)
        }
    }

    // MARK: - Determinism / coverage / metadata

    private static func verifyPlacementDeterminism() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let input = NumberPlacementInput(
            labelMap: labelMap,
            regions: regions,
            regionCount: regions.count,
            palette: palette
        )
        let engine = NumberPlacementEngine()

        let first = try engine.process(input)
        let second = try engine.process(input)

        guard first.placements == second.placements,
              first.regionCount == second.regionCount
        else {
            throw VerificationError.nonDeterministicPlacement
        }
    }

    private static func verifyEveryLabelInsideRegion() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        for placement in result.placements {
            guard isInside(placement.position, regionID: placement.regionID, labelMap: labelMap) else {
                throw VerificationError.labelOutsideRegion(
                    regionID: placement.regionID,
                    position: placement.position
                )
            }
        }
    }

    private static func verifyEveryRegionReceivesPlacement() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        let placementIDs = result.placements.map(\.regionID)
        let regionIDs = regions.map(\.id).sorted()

        guard result.placements.count == regions.count,
              result.regionCount == regions.count,
              placementIDs == regionIDs
        else {
            throw VerificationError.incompleteCoverage(
                expected: regionIDs,
                actual: placementIDs
            )
        }
    }

    private static func verifyPlacementMetadataRecorded() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        for placement in result.placements {
            guard placement.qualityScore >= 0,
                  placement.qualityScore <= 1,
                  (placement.method == .primary || placement.method == .fallback),
                  regions.contains(where: {
                      $0.id == placement.regionID && $0.paletteIndex == placement.paletteIndex
                  })
            else {
                throw VerificationError.metadataIncomplete(regionID: placement.regionID)
            }
        }
    }

    private static func verifyFallbackForTinyRegions() throws {
        let labelMap = RegionLabelMap(
            labels: [
                1, 2,
                3, 4,
            ],
            width: 2,
            height: 2
        )
        let regions = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 1, boundingBox: CGRect(x: 0, y: 0, width: 1, height: 1), centroid: CGPoint(x: 0, y: 0)),
            makeRegion(id: 2, paletteIndex: 2, pixelCount: 1, boundingBox: CGRect(x: 1, y: 0, width: 1, height: 1), centroid: CGPoint(x: 1, y: 0)),
            makeRegion(id: 3, paletteIndex: 1, pixelCount: 1, boundingBox: CGRect(x: 0, y: 1, width: 1, height: 1), centroid: CGPoint(x: 0, y: 1)),
            makeRegion(id: 4, paletteIndex: 2, pixelCount: 1, boundingBox: CGRect(x: 1, y: 1, width: 1, height: 1), centroid: CGPoint(x: 1, y: 1)),
        ]

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: 4,
                palette: palette
            )
        )

        guard result.placements.allSatisfy({ $0.method == .fallback }) else {
            throw VerificationError.expectedFallback
        }
    }

    private static func verifyPrimaryForLargeInterior() throws {
        let labelMap = RegionLabelMap(
            labels: [UInt32](repeating: 1, count: 8 * 8),
            width: 8,
            height: 8
        )
        let region = makeRegion(
            id: 1,
            paletteIndex: 1,
            pixelCount: 64,
            boundingBox: CGRect(x: 0, y: 0, width: 8, height: 8),
            centroid: CGPoint(x: 3.5, y: 3.5)
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: [region],
                regionCount: 1,
                palette: palette
            )
        )

        guard let placement = result.placements.first, placement.method == .primary else {
            throw VerificationError.unexpectedMethod(
                regionID: 1,
                expected: .primary,
                actual: result.placements.first?.method ?? .fallback
            )
        }
    }

    private static func verifyDoesNotMutateSourceLabelMap() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let originalLabels = labelMap.labels
        let originalRegionIDs = regions.map(\.id)

        _ = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        guard labelMap.labels == originalLabels,
              regions.map(\.id) == originalRegionIDs
        else {
            throw VerificationError.sourceMutated
        }
    }

    private static func verifyInputFromOptimisationResult() throws {
        // Build a minimal ColouringOptimisationResult-shaped path via segmentation helpers.
        let labelMap = RegionLabelMap(
            labels: [
                1, 1, 2, 2,
                1, 1, 2, 2,
            ],
            width: 4,
            height: 2
        )
        let regions = [
            makeRegion(id: 1, paletteIndex: 1, pixelCount: 4, boundingBox: CGRect(x: 0, y: 0, width: 2, height: 2), centroid: CGPoint(x: 0.5, y: 0.5)),
            makeRegion(id: 2, paletteIndex: 2, pixelCount: 4, boundingBox: CGRect(x: 2, y: 0, width: 2, height: 2), centroid: CGPoint(x: 2.5, y: 0.5)),
        ]

        let optimisation = ColouringOptimisationResult(
            labelMap: labelMap,
            regions: regions,
            regionCount: 2,
            adjacencyGraph: RegionAdjacencyGraph(edges: [
                RegionAdjacencyEdge(regionA: 1, regionB: 2, sharedBoundaryLength: 2),
            ]),
            palette: palette,
            quantisedImage: try makeFixtureImage(width: 4, height: 2),
            statistics: SegmentationStatistics(
                totalRegions: 2,
                regionsPerPaletteIndex: [1: 1, 2: 1],
                smallestRegionPixels: 4,
                largestRegionPixels: 4
            ),
            optimisationReport: OptimisationReport(
                mergesApplied: [],
                passesCompleted: 0,
                regionsBefore: 2,
                regionsAfter: 2
            ),
            qualityReport: QualityReport(
                overallQualityScore: 0.5,
                paintabilityScore: 0.5,
                visualFidelityScore: 0.5,
                complexityScore: 0.5,
                regionCount: 2,
                tinyRegionCount: 0,
                averageRegionSize: 4,
                largestRegion: 4,
                smallestRegion: 4,
                numberOfMergesApplied: 0
            )
        )

        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(optimisationResult: optimisation)
        )

        guard result.placements.count == 2,
              result.labelMap.labels == labelMap.labels
        else {
            throw VerificationError.optimisationInputFailed
        }
    }

    // MARK: - Fixtures

    private static let palette: [PaletteColour] = [
        PaletteColour(index: 1, red: 200, green: 80, blue: 90),
        PaletteColour(index: 2, red: 40, green: 120, blue: 200),
    ]

    private static func makeMultiRegionFixture() throws -> (RegionLabelMap, [PaintableRegion]) {
        // Two side-by-side blocks.
        let labels: [UInt32] = [
            1, 1, 1, 2, 2, 2,
            1, 1, 1, 2, 2, 2,
            1, 1, 1, 2, 2, 2,
            1, 1, 1, 2, 2, 2,
        ]
        let labelMap = RegionLabelMap(labels: labels, width: 6, height: 4)
        let regions = [
            makeRegion(
                id: 1,
                paletteIndex: 1,
                pixelCount: 12,
                boundingBox: CGRect(x: 0, y: 0, width: 3, height: 4),
                centroid: arithmeticCentroid(labels: labels, width: 6, height: 4, regionID: 1)
            ),
            makeRegion(
                id: 2,
                paletteIndex: 2,
                pixelCount: 12,
                boundingBox: CGRect(x: 3, y: 0, width: 3, height: 4),
                centroid: arithmeticCentroid(labels: labels, width: 6, height: 4, regionID: 2)
            ),
        ]
        return (labelMap, regions)
    }

    private static func makeRegion(
        id: UInt32,
        paletteIndex: Int,
        pixelCount: Int,
        boundingBox: CGRect,
        centroid: CGPoint
    ) -> PaintableRegion {
        PaintableRegion(
            id: id,
            paletteIndex: paletteIndex,
            pixelCount: pixelCount,
            boundingBox: boundingBox,
            centroid: centroid,
            neighborRegionIDs: []
        )
    }

    private static func arithmeticCentroid(
        labels: [UInt32],
        width: Int,
        height: Int,
        regionID: UInt32
    ) -> CGPoint {
        var sumX = 0
        var sumY = 0
        var count = 0
        for y in 0..<height {
            for x in 0..<width {
                if labels[y * width + x] == regionID {
                    sumX += x
                    sumY += y
                    count += 1
                }
            }
        }
        guard count > 0 else { return .zero }
        return CGPoint(
            x: Double(sumX) / Double(count),
            y: Double(sumY) / Double(count)
        )
    }

    private static func isInside(
        _ position: CGPoint,
        regionID: UInt32,
        labelMap: RegionLabelMap
    ) -> Bool {
        let x = Int(position.x)
        let y = Int(position.y)
        guard x >= 0, y >= 0, x < labelMap.width, y < labelMap.height else {
            return false
        }
        return labelMap.label(atX: x, y: y) == regionID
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

    // MARK: - Phase 3.4

    private static func verifyPixelIndexMatchesFullScan() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let index = RegionPixelIndex.build(labelMap: labelMap)

        for region in regions {
            let indexed = index[region.id] ?? []
            let naive = RegionInteriorAnalyzer.candidates(
                labelMap: labelMap,
                regionID: region.id
            ).map { ($0.x, $0.y) }

            guard indexed.count == naive.count else {
                throw VerificationError.pixelIndexMismatch(regionID: region.id)
            }

            for (lhs, rhs) in zip(indexed, naive) {
                guard lhs.0 == rhs.0, lhs.1 == rhs.1 else {
                    throw VerificationError.pixelIndexMismatch(regionID: region.id)
                }
            }

            let fromIndex = RegionInteriorAnalyzer.candidates(
                labelMap: labelMap,
                regionID: region.id,
                pixels: indexed
            )
            let fromScan = RegionInteriorAnalyzer.candidates(
                labelMap: labelMap,
                regionID: region.id
            )
            guard fromIndex == fromScan else {
                throw VerificationError.pixelIndexMismatch(regionID: region.id)
            }
        }
    }

    private static func verifyParameterWeights() throws {
        let parameters = NumberPlacementParameters.default
        guard abs(parameters.weightSum - 1.0) < 0.0001,
              parameters.readabilityWeight > 0,
              parameters.minimumPrimaryClearance >= 1,
              parameters.enablePlateauPruning
        else {
            throw VerificationError.parameterWeightsInvalid(sum: parameters.weightSum)
        }
    }

    private static func verifyCandidatePruningIsDeterministic() throws {
        let labelMap = RegionLabelMap(
            labels: [UInt32](repeating: 1, count: 10 * 10),
            width: 10,
            height: 10
        )
        let candidates = RegionInteriorAnalyzer.candidates(labelMap: labelMap, regionID: 1)
        let maxClearance = candidates.reduce(0) { max($0, $1.clearance) }

        let first = LabelPositionScorer.prunedCandidates(
            candidates: candidates,
            maxClearance: maxClearance,
            useFallback: false,
            parameters: .default
        )
        let second = LabelPositionScorer.prunedCandidates(
            candidates: candidates,
            maxClearance: maxClearance,
            useFallback: false,
            parameters: .default
        )

        guard first.evaluated == second.evaluated,
              first.pruned == second.pruned,
              first.pruned > 0,
              first.evaluated.count < candidates.count
        else {
            throw VerificationError.pruningNonDeterministic
        }
    }

    private static func verifyPlacementReportAggregates() throws {
        let (labelMap, regions) = try makeMultiRegionFixture()
        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        let report = result.placementReport
        guard report.regionsPlaced == result.placements.count,
              report.primaryCount + report.fallbackCount == report.regionsPlaced,
              report.candidatesEvaluated > 0,
              report.averageQualityScore >= 0,
              report.averageQualityScore <= 1
        else {
            throw VerificationError.placementReportInvalid
        }
    }

    private static func verifySinglePassIndexImprovesScanCost() throws {
        // Structural guarantee: index build is one pass; engine uses indexed pixels.
        // Compare candidate counts only — timing is environment-dependent.
        let width = 64
        let height = 64
        var labels = [UInt32](repeating: 0, count: width * height)
        var regions: [PaintableRegion] = []

        // 16 non-overlapping 8×8 blocks.
        for regionIndex in 0..<16 {
            let regionID = UInt32(regionIndex + 1)
            let originX = (regionIndex % 4) * 16
            let originY = (regionIndex / 4) * 16
            for y in originY..<(originY + 8) {
                for x in originX..<(originX + 8) {
                    labels[y * width + x] = regionID
                }
            }
            regions.append(
                makeRegion(
                    id: regionID,
                    paletteIndex: 1,
                    pixelCount: 64,
                    boundingBox: CGRect(x: originX, y: originY, width: 8, height: 8),
                    centroid: CGPoint(x: Double(originX) + 3.5, y: Double(originY) + 3.5)
                )
            )
        }

        let labelMap = RegionLabelMap(labels: labels, width: width, height: height)
        let result = try NumberPlacementEngine().process(
            NumberPlacementInput(
                labelMap: labelMap,
                regions: regions,
                regionCount: regions.count,
                palette: palette
            )
        )

        guard result.placementReport.regionsPlaced == 16,
              result.placementReport.candidatesPruned > 0,
              result.placements.allSatisfy({ $0.method == .primary })
        else {
            throw VerificationError.performanceFixtureFailed
        }
    }

    // MARK: - Errors

    nonisolated enum VerificationError: Error, CustomStringConvertible {
        case missingPlacement(regionID: UInt32)
        case labelOutsideRegion(regionID: UInt32, position: CGPoint)
        case unexpectedPosition(regionID: UInt32, expected: CGPoint, actual: CGPoint)
        case unexpectedMethod(regionID: UInt32, expected: PlacementMethod, actual: PlacementMethod)
        case concaveUsedExteriorCentroid
        case smallRegionPlacementFailed
        case thinRegionPlacementFailed
        case placedInsideHole(position: CGPoint)
        case nonDeterministicPlacement
        case incompleteCoverage(expected: [UInt32], actual: [UInt32])
        case metadataIncomplete(regionID: UInt32)
        case expectedFallback
        case sourceMutated
        case optimisationInputFailed
        case fixtureImageCreation
        case pixelIndexMismatch(regionID: UInt32)
        case parameterWeightsInvalid(sum: Double)
        case pruningNonDeterministic
        case placementReportInvalid
        case performanceFixtureFailed

        var description: String {
            switch self {
            case .missingPlacement(let regionID):
                "No placement produced for region \(regionID)."
            case .labelOutsideRegion(let regionID, let position):
                "Label for region \(regionID) at \(position) is outside the region."
            case .unexpectedPosition(let regionID, let expected, let actual):
                "Region \(regionID) expected position \(expected), found \(actual)."
            case .unexpectedMethod(let regionID, let expected, let actual):
                "Region \(regionID) expected method \(expected), found \(actual)."
            case .concaveUsedExteriorCentroid:
                "Concave region placement used an exterior centroid."
            case .smallRegionPlacementFailed:
                "Very small region did not receive a valid fallback placement."
            case .thinRegionPlacementFailed:
                "Long thin region did not receive a valid fallback placement near its centre."
            case .placedInsideHole(let position):
                "Label was placed inside a hole at \(position)."
            case .nonDeterministicPlacement:
                "NumberPlacementEngine produced different results for identical input."
            case .incompleteCoverage(let expected, let actual):
                "Expected placements for \(expected), found \(actual)."
            case .metadataIncomplete(let regionID):
                "Placement metadata incomplete for region \(regionID)."
            case .expectedFallback:
                "Tiny single-pixel regions should use fallback placement."
            case .sourceMutated:
                "NumberPlacementEngine mutated the source label map or regions."
            case .optimisationInputFailed:
                "NumberPlacementInput(optimisationResult:) did not produce valid placements."
            case .fixtureImageCreation:
                "Stage 8 fixture image could not be created."
            case .pixelIndexMismatch(let regionID):
                "Region pixel index did not match full-scan candidates for region \(regionID)."
            case .parameterWeightsInvalid(let sum):
                "Number placement weights must include readability and sum to 1.0; found \(sum)."
            case .pruningNonDeterministic:
                "Candidate pruning was empty or non-deterministic."
            case .placementReportInvalid:
                "NumberPlacementReport aggregates did not match placements."
            case .performanceFixtureFailed:
                "Indexed placement fixture did not prune candidates or place primary labels."
            }
        }
    }
}

#endif
