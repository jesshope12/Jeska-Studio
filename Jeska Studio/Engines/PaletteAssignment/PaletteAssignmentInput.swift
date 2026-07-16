//
//  PaletteAssignmentInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Input for Engine 5: Palette Assignment.
///
/// Consumes Engine 4 number-placement output without mutating it.
nonisolated struct PaletteAssignmentInput: Sendable {
    let placements: [RegionLabelPlacement]
    let regions: [PaintableRegion]
    let regionCount: Int
    let labelMap: RegionLabelMap
    let palette: [PaletteColour]
    let parameters: PaletteAssignmentParameters

    init(
        numberPlacementResult: NumberPlacementResult,
        parameters: PaletteAssignmentParameters = .default
    ) {
        self.placements = numberPlacementResult.placements
        self.regions = numberPlacementResult.regions
        self.regionCount = numberPlacementResult.regionCount
        self.labelMap = numberPlacementResult.labelMap
        self.palette = numberPlacementResult.palette
        self.parameters = parameters
    }

    init(
        placements: [RegionLabelPlacement],
        regions: [PaintableRegion],
        regionCount: Int,
        labelMap: RegionLabelMap,
        palette: [PaletteColour],
        parameters: PaletteAssignmentParameters = .default
    ) {
        self.placements = placements
        self.regions = regions
        self.regionCount = regionCount
        self.labelMap = labelMap
        self.palette = palette
        self.parameters = parameters
    }
}
