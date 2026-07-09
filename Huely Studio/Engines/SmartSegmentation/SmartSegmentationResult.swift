//
//  SmartSegmentationResult.swift
//  Huely Studio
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
}
