//
//  SmartSegmentationParameters.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// How neighbouring pixels are considered connected during labelling.
nonisolated enum PixelConnectivity: Sendable {
    /// Edge-adjacent pixels only (up, down, left, right).
    case four
    /// Edge- and corner-adjacent pixels (includes diagonals).
    case eight
}

/// Configuration for Engine 2 structural segmentation.
///
/// Engine 2 does not make artistic or colouring decisions. Parameters here
/// affect only how connectivity is evaluated, not which regions are kept or merged.
nonisolated struct SmartSegmentationParameters: Sendable {
    let connectivity: PixelConnectivity

    init(connectivity: PixelConnectivity = .four) {
        self.connectivity = connectivity
    }
}
