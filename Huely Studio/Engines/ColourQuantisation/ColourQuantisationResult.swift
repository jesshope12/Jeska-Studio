//
//  ColourQuantisationResult.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Output from Engine 1: Colour Quantisation.
nonisolated struct ColourQuantisationResult: Sendable {
    let quantisedImage: CGImage
    let palette: [PaletteColour]
    let colourCount: Int
}
