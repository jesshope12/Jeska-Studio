//
//  NumberPlacementResult.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Output from Engine 4: Number Placement.
///
/// Upstream Engine 2/3 data is passed through unchanged. Placement metadata is
/// additive and never mutates the source label map or region list.
nonisolated struct NumberPlacementResult: Sendable {
    /// One placement per region, sorted by ascending `regionID`.
    let placements: [RegionLabelPlacement]
    let regionCount: Int
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let palette: [PaletteColour]
    /// Aggregate placement-quality diagnostics for this run.
    let placementReport: NumberPlacementReport

    init(
        placements: [RegionLabelPlacement],
        regionCount: Int,
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour],
        placementReport: NumberPlacementReport? = nil
    ) {
        self.placements = placements
        self.regionCount = regionCount
        self.labelMap = labelMap
        self.regions = regions
        self.palette = palette
        self.placementReport = placementReport ?? NumberPlacementReport.make(from: placements)
    }
}
