//
//  ColouringOptimisationInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Input for Engine 3: Colouring Optimiser.
nonisolated struct ColouringOptimisationInput: Sendable {
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let regionCount: Int
    let adjacencyGraph: RegionAdjacencyGraph
    let palette: [PaletteColour]
    let quantisedImage: CGImage
    let parameters: ColouringOptimisationParameters
    /// Optional Phase 3.6 analysis. When nil, merge scoring skips importance.
    let importanceCache: ImportanceCache?

    init(
        segmentationResult: SmartSegmentationResult,
        parameters: ColouringOptimisationParameters = .preset(for: .classic),
        importanceCache: ImportanceCache? = nil
    ) {
        self.labelMap = segmentationResult.labelMap
        self.regions = segmentationResult.regions
        self.regionCount = segmentationResult.regionCount
        self.adjacencyGraph = segmentationResult.adjacencyGraph
        self.palette = segmentationResult.palette
        self.quantisedImage = segmentationResult.quantisedImage
        self.parameters = parameters
        self.importanceCache = importanceCache
    }
}
