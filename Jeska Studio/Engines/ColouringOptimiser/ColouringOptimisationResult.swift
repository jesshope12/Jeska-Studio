//
//  ColouringOptimisationResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Output from Engine 3: Colouring Optimiser.
nonisolated struct ColouringOptimisationResult: Sendable {
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let regionCount: Int
    let adjacencyGraph: RegionAdjacencyGraph
    let palette: [PaletteColour]
    let quantisedImage: CGImage
    let statistics: SegmentationStatistics
    let optimisationReport: OptimisationReport
    let qualityReport: QualityReport
}
