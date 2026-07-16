//
//  ColourQuantisationInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// Input for Engine 1: Colour Quantisation.
nonisolated struct ColourQuantisationInput: Sendable {
    let image: CGImage
    let colourCount: Int

    init(image: CGImage, colourCount: Int) {
        self.image = image
        self.colourCount = min(max(colourCount, Self.minimumColourCount), Self.maximumColourCount)
    }

    static let minimumColourCount = 8
    static let maximumColourCount = 36
}
