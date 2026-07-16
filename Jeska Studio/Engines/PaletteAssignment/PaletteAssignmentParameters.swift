//
//  PaletteAssignmentParameters.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Configuration for Engine 5: Palette Assignment.
nonisolated struct PaletteAssignmentParameters: Sendable, Equatable {
    /// Maximum number of unique colours allowed in the final palette.
    let maximumPaintColours: Int
    /// When true, quantisation indices that share identical RGB collapse to one paint number.
    let deduplicateByRGB: Bool

    static let `default` = PaletteAssignmentParameters(
        maximumPaintColours: ColourQuantisationInput.maximumColourCount,
        deduplicateByRGB: true
    )
}
