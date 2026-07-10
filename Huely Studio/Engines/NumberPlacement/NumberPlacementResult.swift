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
}
