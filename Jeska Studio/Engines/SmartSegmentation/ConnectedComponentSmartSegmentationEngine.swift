//
//  ConnectedComponentSmartSegmentationEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Engine 2 implementation — palette-aligned connected component labelling.
///
/// Flow: Connected Components → PaintabilitySegmentationPipeline → Region Graph.
/// Phase 5.0 keeps the paintability segmentation passes as identity transforms.
nonisolated struct ConnectedComponentSmartSegmentationEngine: SmartSegmentationEngine {
    func process(_ input: SmartSegmentationInput) throws -> SmartSegmentationResult {
        let (paletteIndexMap, width, height) = try PixelClassifier.classify(
            quantisedImage: input.quantisedImage,
            palette: input.palette
        )

        #if DEBUG
        HangTrace.begin(
            .connectedComponents,
            detail: "\(width)×\(height) palette=\(input.palette.count)"
        )
        #endif
        let labelling = try ConnectedComponentLabeller.label(
            paletteIndexMap: paletteIndexMap,
            width: width,
            height: height,
            connectivity: input.parameters.connectivity
        )
        #if DEBUG
        HangTrace.end(
            .connectedComponents,
            detail: "regions=\(labelling.regionCount)"
        )
        print(
            "[RegressionFunnel] Connected Components: "
                + "enter=0 leave=\(labelling.regionCount) "
                + "(creates all regions) · candidates=n/a attempted=n/a accepted=n/a"
        )
        #endif

        let pipelineState = try PaintabilitySegmentationPipeline.run(
            state: PaintabilitySegmentationState(
                labelling: labelling,
                palette: input.palette,
                quantisedImage: input.quantisedImage,
                parameters: input.parameters
            )
        )

        #if DEBUG
        HangTrace.begin(
            .regionGraphGeneration,
            detail: "regions=\(pipelineState.regionCount) "
                + "\(pipelineState.labelMap.width)×\(pipelineState.labelMap.height)"
        )
        #endif
        let regionGraphEnter = pipelineState.regionCount
        let (adjacencyGraph, regions) = RegionAdjacencyGraphBuilder.build(
            labelMap: pipelineState.labelMap,
            regions: pipelineState.regions
        )
        #if DEBUG
        HangTrace.end(
            .regionGraphGeneration,
            detail: "regions=\(regions.count) edges=\(adjacencyGraph.edges.count)"
        )
        let graphDelta = regions.count - regionGraphEnter
        print(
            "[RegressionFunnel] Region Graph Build: "
                + "\(regionGraphEnter) → \(regions.count) "
                + "(Δ\(graphDelta >= 0 ? "+" : "")\(graphDelta)) · "
                + "edges=\(adjacencyGraph.edges.count) · "
                + "candidates=0 attempted=0 accepted=0"
        )
        #endif

        let statistics = makeStatistics(from: regions)

        return SmartSegmentationResult(
            labelMap: pipelineState.labelMap,
            regions: regions,
            regionCount: pipelineState.regionCount,
            adjacencyGraph: adjacencyGraph,
            palette: input.palette,
            quantisedImage: input.quantisedImage,
            statistics: statistics,
            paintabilitySegmentationPipeline: pipelineState.report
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
