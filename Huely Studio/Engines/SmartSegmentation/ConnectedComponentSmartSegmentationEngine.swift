//
//  ConnectedComponentSmartSegmentationEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Engine 2 implementation — palette-aligned connected component labelling.
nonisolated struct ConnectedComponentSmartSegmentationEngine: SmartSegmentationEngine {
    func process(_ input: SmartSegmentationInput) throws -> SmartSegmentationResult {
        let (paletteIndexMap, width, height) = try PixelClassifier.classify(
            quantisedImage: input.quantisedImage,
            palette: input.palette
        )

        let labelling = try ConnectedComponentLabeller.label(
            paletteIndexMap: paletteIndexMap,
            width: width,
            height: height,
            connectivity: input.parameters.connectivity
        )

        let (adjacencyGraph, regions) = RegionAdjacencyGraphBuilder.build(
            labelMap: labelling.labelMap,
            regions: labelling.regions
        )

        let statistics = makeStatistics(from: regions)

        return SmartSegmentationResult(
            labelMap: labelling.labelMap,
            regions: regions,
            regionCount: labelling.regionCount,
            adjacencyGraph: adjacencyGraph,
            palette: input.palette,
            quantisedImage: input.quantisedImage,
            statistics: statistics
        )
    }

    private func makeStatistics(from regions: [PaintableRegion]) -> SegmentationStatistics {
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
}
