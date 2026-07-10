//
//  PaletteAssignmentResult.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Output from Engine 5: Palette Assignment.
///
/// Upstream Engine 2–4 data is passed through unchanged. Paint assignments and
/// the ordered final palette are additive and never mutate source structures.
nonisolated struct PaletteAssignmentResult: Sendable {
    /// One assignment per region, sorted by ascending `regionID`.
    let assignments: [RegionPaintAssignment]
    /// Ordered final palette with consecutive paint numbers and no duplicate RGB.
    let finalPalette: [FinalPaletteColour]
    let colourCount: Int
    let report: PaletteAssignmentReport

    // Pass-through upstream data
    let placements: [RegionLabelPlacement]
    let labelMap: RegionLabelMap
    let regions: [PaintableRegion]
    let palette: [PaletteColour]
}
