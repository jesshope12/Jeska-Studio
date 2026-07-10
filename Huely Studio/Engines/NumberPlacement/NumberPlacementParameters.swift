//
//  NumberPlacementParameters.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Configuration for Engine 4: Number Placement.
///
/// Scoring weights are normalised to the range 0.0–1.0 and control how
/// candidate interior positions are ranked. The scorer module can be replaced
/// without changing the rest of the engine.
nonisolated struct NumberPlacementParameters: Sendable, Equatable {
    /// Weight for edge-clearance when scoring candidates.
    let clearanceWeight: Double
    /// Weight for proximity to the region visual centre when scoring candidates.
    let centreWeight: Double
    /// Regions at or below this pixel count always use fallback placement.
    let smallRegionPixelThreshold: Int

    static let `default` = NumberPlacementParameters(
        clearanceWeight: 0.65,
        centreWeight: 0.35,
        smallRegionPixelThreshold: 4
    )
}
