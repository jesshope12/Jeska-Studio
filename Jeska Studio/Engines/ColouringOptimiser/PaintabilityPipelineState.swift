//
//  PaintabilityPipelineState.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Working state threaded through paintability pipeline passes.
///
/// Passes may update geometry and the optimisation report. Engine 2 input is
/// never referenced here — this state is always a derived working copy.
nonisolated struct PaintabilityPipelineState: Sendable {
    var labelMap: RegionLabelMap
    var regions: [PaintableRegion]
    var regionCount: Int
    var adjacencyGraph: RegionAdjacencyGraph
    var palette: [PaletteColour]
    var quantisedImage: CGImage
    var statistics: SegmentationStatistics
    var report: OptimisationReport
    let parameters: ColouringOptimisationParameters
    let importanceCache: ImportanceCache?

    init(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        regionCount: Int,
        adjacencyGraph: RegionAdjacencyGraph,
        palette: [PaletteColour],
        quantisedImage: CGImage,
        statistics: SegmentationStatistics,
        report: OptimisationReport,
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) {
        self.labelMap = labelMap
        self.regions = regions
        self.regionCount = regionCount
        self.adjacencyGraph = adjacencyGraph
        self.palette = palette
        self.quantisedImage = quantisedImage
        self.statistics = statistics
        self.report = report
        self.parameters = parameters
        self.importanceCache = importanceCache
    }

    /// Builds pipeline state from Engine 3 merge output.
    init(
        segmentation: SmartSegmentationResult,
        report: OptimisationReport,
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) {
        self.labelMap = segmentation.labelMap
        self.regions = segmentation.regions
        self.regionCount = segmentation.regionCount
        self.adjacencyGraph = segmentation.adjacencyGraph
        self.palette = segmentation.palette
        self.quantisedImage = segmentation.quantisedImage
        self.statistics = segmentation.statistics
        self.report = report
        self.parameters = parameters
        self.importanceCache = importanceCache
    }

    /// Applies a rebuilt segmentation to this working state.
    mutating func apply(segmentation: SmartSegmentationResult) {
        labelMap = segmentation.labelMap
        regions = segmentation.regions
        regionCount = segmentation.regionCount
        adjacencyGraph = segmentation.adjacencyGraph
        palette = segmentation.palette
        quantisedImage = segmentation.quantisedImage
        statistics = segmentation.statistics
    }
}
