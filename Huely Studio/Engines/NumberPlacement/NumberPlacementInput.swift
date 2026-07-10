//
//  NumberPlacementInput.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Input for Engine 4: Number Placement.
///
/// Consumes the optimised region graph from Engine 3 without mutating it.
nonisolated struct NumberPlacementInput: Sendable {
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let regionCount: Int
    let palette: [PaletteColour]
    let parameters: NumberPlacementParameters

    init(
        optimisationResult: ColouringOptimisationResult,
        parameters: NumberPlacementParameters = .default
    ) {
        self.labelMap = optimisationResult.labelMap
        self.regions = optimisationResult.regions
        self.regionCount = optimisationResult.regionCount
        self.palette = optimisationResult.palette
        self.parameters = parameters
    }

    init(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        regionCount: Int,
        palette: [PaletteColour],
        parameters: NumberPlacementParameters = .default
    ) {
        self.labelMap = labelMap
        self.regions = regions
        self.regionCount = regionCount
        self.palette = palette
        self.parameters = parameters
    }
}
