//
//  SmartSegmentationResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Output from Engine 2: Smart Segmentation.
nonisolated struct SmartSegmentationResult: Sendable {
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let regionCount: Int
    let adjacencyGraph: RegionAdjacencyGraph
    let palette: [PaletteColour]
    let quantisedImage: CGImage
    let statistics: SegmentationStatistics
    /// Phase 5.0 paintability-aware segmentation pipeline diagnostics.
    let paintabilitySegmentationPipeline: PaintabilitySegmentationPipelineReport

    init(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        regionCount: Int,
        adjacencyGraph: RegionAdjacencyGraph,
        palette: [PaletteColour],
        quantisedImage: CGImage,
        statistics: SegmentationStatistics,
        paintabilitySegmentationPipeline: PaintabilitySegmentationPipelineReport = .empty
    ) {
        self.labelMap = labelMap
        self.regions = regions
        self.regionCount = regionCount
        self.adjacencyGraph = adjacencyGraph
        self.palette = palette
        self.quantisedImage = quantisedImage
        self.statistics = statistics
        self.paintabilitySegmentationPipeline = paintabilitySegmentationPipeline
    }
}
