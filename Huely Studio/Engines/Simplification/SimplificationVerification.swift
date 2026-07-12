//
//  SimplificationVerification.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// DEBUG verification for the Phase 3.6 Simplification Engine (analysis only).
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
            }
        }
    }

    static func run() throws {
        try verifyCompleteCoverageAndCache()
        try verifyDeterminism()
        try verifyNoLabelMutation()
        try verifyMetricRanges()
        try verifyNoDuplicateIdentifiers()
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
