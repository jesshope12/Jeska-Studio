//
//  RegionGraphBuilder.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Rebuilds a complete `SmartSegmentationResult` from an updated label map.
///
/// Used after merge execution. Does not re-segment, score, or merge.
/// Palette assignments for surviving region IDs are taken from the source result.
///
/// When a deferred `RegionLabelRemap` is supplied, absorb chains are resolved
/// during the existing pixel scan (no extra full-image pass). The returned
/// label map contains final survivor IDs only.
nonisolated enum RegionGraphBuilder {
    /// Rebuilds regions, adjacency, and statistics from `labelMap`.
    ///
    /// - Parameters:
    ///   - labelMap: Pixel → region mapping. When `labelRemap` is non-empty this
    ///     may still contain absorbed IDs; they are resolved during the scan.
    ///   - sourceResult: Original segmentation providing palette indices and
    ///     pass-through palette / quantised image. Never mutated.
    ///   - labelRemap: Deferred absorb map from `RegionMergeEngine`. Empty keeps
    ///     prior behaviour (labels used as-is).
    static func rebuild(
        from labelMap: RegionLabelMap,
        sourceResult: SmartSegmentationResult,
        labelRemap: RegionLabelRemap = RegionLabelRemap()
    ) throws -> SmartSegmentationResult {
        #if DEBUG
        HangTrace.noteRegionGraphRebuild(caller: "RegionGraphBuilder.rebuild")
        HangTrace.enter(
            "RegionGraphBuilder.rebuild",
            detail: "\(labelMap.width)×\(labelMap.height) sourceRegions=\(sourceResult.regionCount) "
                + "remaps=\(labelRemap.parent.count)"
        )
        #endif
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        let paletteByRegionID = Dictionary(
            uniqueKeysWithValues: sourceResult.regions.map { ($0.id, $0.paletteIndex) }
        )

        let (effectiveLabelMap, accumulators) = accumulateRegions(
            labelMap: labelMap,
            labelRemap: labelRemap
        )

        let rebuiltRegions: [PaintableRegion] = accumulators.keys.sorted().compactMap { regionID in
            guard let accumulator = accumulators[regionID],
                  let paletteIndex = paletteByRegionID[regionID],
                  accumulator.pixelCount > 0
            else {
                return nil
            }

            return PaintableRegion(
                id: regionID,
                paletteIndex: paletteIndex,
                pixelCount: accumulator.pixelCount,
                boundingBox: CGRect(
                    x: accumulator.minX,
                    y: accumulator.minY,
                    width: (accumulator.maxX - accumulator.minX) + 1,
                    height: (accumulator.maxY - accumulator.minY) + 1
                ),
                centroid: CGPoint(
                    x: accumulator.sumX / Double(accumulator.pixelCount),
                    y: accumulator.sumY / Double(accumulator.pixelCount)
                ),
                neighborRegionIDs: []
            )
        }

        let (adjacencyGraph, regionsWithNeighbours) = RegionAdjacencyGraphBuilder.build(
            labelMap: effectiveLabelMap,
            regions: rebuiltRegions
        )

        let statistics = makeStatistics(from: regionsWithNeighbours)

        let result = SmartSegmentationResult(
            labelMap: effectiveLabelMap,
            regions: regionsWithNeighbours,
            regionCount: regionsWithNeighbours.count,
            adjacencyGraph: adjacencyGraph,
            palette: sourceResult.palette,
            quantisedImage: sourceResult.quantisedImage,
            statistics: statistics
        )

        try validateConsistency(result)
        #if DEBUG
        HangTrace.leave(
            "RegionGraphBuilder.rebuild",
            detail: "regions=\(result.regionCount)"
        )
        #endif
        return result
    }

    // MARK: - Pixel scan

    /// Single image scan: accumulate region geometry and optionally materialise
    /// deferred absorb remaps into the returned label map.
    private static func accumulateRegions(
        labelMap: RegionLabelMap,
        labelRemap: RegionLabelRemap
    ) -> (RegionLabelMap, [UInt32: RegionRebuildAccumulator]) {
        var accumulators: [UInt32: RegionRebuildAccumulator] = [:]
        var workingRemap = labelRemap

        if workingRemap.isEmpty {
            for y in 0..<labelMap.height {
                for x in 0..<labelMap.width {
                    let label = labelMap.label(atX: x, y: y)
                    guard label > 0 else { continue }
                    var accumulator = accumulators[label] ?? RegionRebuildAccumulator()
                    accumulator.addPixel(x: x, y: y)
                    accumulators[label] = accumulator
                }
                #if DEBUG
                HangTrace.loopTick(
                    "RegionGraphBuilder.scanRows",
                    index: y + 1,
                    total: labelMap.height,
                    interval: max(labelMap.height / 4, 1)
                )
                #endif
            }
            return (labelMap, accumulators)
        }

        // Copy once; resolve absorbs while accumulating — still one O(P) pass.
        var resolvedLabels = labelMap.labels
        for y in 0..<labelMap.height {
            for x in 0..<labelMap.width {
                let index = (y * labelMap.width) + x
                let rawLabel = resolvedLabels[index]
                guard rawLabel > 0 else { continue }

                let label = workingRemap.resolve(rawLabel)
                if label != rawLabel {
                    resolvedLabels[index] = label
                }

                var accumulator = accumulators[label] ?? RegionRebuildAccumulator()
                accumulator.addPixel(x: x, y: y)
                accumulators[label] = accumulator
            }
            #if DEBUG
            HangTrace.loopTick(
                "RegionGraphBuilder.scanRows",
                index: y + 1,
                total: labelMap.height,
                interval: max(labelMap.height / 4, 1)
            )
            #endif
        }

        let resolvedMap = RegionLabelMap(
            labels: resolvedLabels,
            width: labelMap.width,
            height: labelMap.height
        )
        return (resolvedMap, accumulators)
    }

    // MARK: - Statistics

    private static func makeStatistics(from regions: [PaintableRegion]) -> SegmentationStatistics {
        guard !regions.isEmpty else {
            return SegmentationStatistics(
                totalRegions: 0,
                regionsPerPaletteIndex: [:],
                smallestRegionPixels: 0,
                largestRegionPixels: 0
            )
        }

        var regionsPerPaletteIndex: [Int: Int] = [:]
        var smallest = Int.max
        var largest = 0

        for region in regions {
            regionsPerPaletteIndex[region.paletteIndex, default: 0] += 1
            smallest = min(smallest, region.pixelCount)
            largest = max(largest, region.pixelCount)
        }

        return SegmentationStatistics(
            totalRegions: regions.count,
            regionsPerPaletteIndex: regionsPerPaletteIndex,
            smallestRegionPixels: smallest,
            largestRegionPixels: largest
        )
    }

    // MARK: - Consistency

    /// Ensures rebuilt metadata matches the label map footprint.
    private static func validateConsistency(_ result: SmartSegmentationResult) throws {
        guard result.regionCount == result.regions.count else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        guard result.statistics.totalRegions == result.regions.count else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        var pixelCounts: [UInt32: Int] = [:]
        for label in result.labelMap.labels where label > 0 {
            pixelCounts[label, default: 0] += 1
        }

        let regionIDs = Set(result.regions.map(\.id))
        guard Set(pixelCounts.keys) == regionIDs else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        for region in result.regions {
            guard pixelCounts[region.id] == region.pixelCount else {
                throw ColouringOptimisationError.dimensionMismatch
            }
        }
    }
}

private nonisolated struct RegionRebuildAccumulator {
    var pixelCount = 0
    var sumX = 0.0
    var sumY = 0.0
    var minX = Int.max
    var minY = Int.max
    var maxX = Int.min
    var maxY = Int.min

    mutating func addPixel(x: Int, y: Int) {
        pixelCount += 1
        sumX += Double(x)
        sumY += Double(y)
        minX = min(minX, x)
        minY = min(minY, y)
        maxX = max(maxX, x)
        maxY = max(maxY, y)
    }
}
