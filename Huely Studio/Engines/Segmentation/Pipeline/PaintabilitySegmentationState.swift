//
//  PaintabilitySegmentationState.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Working state threaded through paintability-aware segmentation passes.
///
/// Holds post–connected-component labelling before region-graph generation.
/// Phase 5.0 identity passes leave this state unchanged.
nonisolated struct PaintabilitySegmentationState: Sendable {
    var labelMap: RegionLabelMap
    var regions: [PaintableRegion]
    var regionCount: Int
    var palette: [PaletteColour]
    var quantisedImage: CGImage
    let parameters: SmartSegmentationParameters
    var report: PaintabilitySegmentationPipelineReport

    init(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        regionCount: Int,
        palette: [PaletteColour],
        quantisedImage: CGImage,
        parameters: SmartSegmentationParameters,
        report: PaintabilitySegmentationPipelineReport = .empty
    ) {
        self.labelMap = labelMap
        self.regions = regions
        self.regionCount = regionCount
        self.palette = palette
        self.quantisedImage = quantisedImage
        self.parameters = parameters
        self.report = report
    }

    /// Builds pipeline state from connected-component labelling output.
    init(
        labelling: ConnectedComponentLabeller.LabellingResult,
        palette: [PaletteColour],
        quantisedImage: CGImage,
        parameters: SmartSegmentationParameters
    ) {
        self.labelMap = labelling.labelMap
        self.regions = labelling.regions
        self.regionCount = labelling.regionCount
        self.palette = palette
        self.quantisedImage = quantisedImage
        self.parameters = parameters
        self.report = .empty
    }
}
