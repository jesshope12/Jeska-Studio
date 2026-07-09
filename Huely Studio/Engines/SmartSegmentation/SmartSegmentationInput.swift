//
//  SmartSegmentationInput.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Input for Engine 2: Smart Segmentation.
nonisolated struct SmartSegmentationInput: Sendable {
    let quantisedImage: CGImage
    let palette: [PaletteColour]
    let colourCount: Int
    let parameters: SmartSegmentationParameters

    init(
        quantisationResult: ColourQuantisationResult,
        parameters: SmartSegmentationParameters = SmartSegmentationParameters()
    ) {
        self.quantisedImage = quantisationResult.quantisedImage
        self.palette = quantisationResult.palette
        self.colourCount = quantisationResult.colourCount
        self.parameters = parameters
    }
}
