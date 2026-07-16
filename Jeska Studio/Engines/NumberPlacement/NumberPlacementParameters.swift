//
//  NumberPlacementParameters.swift
//  Jeska Studio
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
    /// Weight for local readability (clearance relative to region size).
    let readabilityWeight: Double
    /// Regions at or below this pixel count always use fallback placement.
    let smallRegionPixelThreshold: Int
    /// When max clearance is at least this value, prune candidates below it.
    let minimumPrimaryClearance: Int
    /// When true, evaluate only local clearance plateaus after clearance pruning.
    let enablePlateauPruning: Bool

    /// Sum of scoring weights (expected ≈ 1.0 for defaults).
    var weightSum: Double {
        clearanceWeight + centreWeight + readabilityWeight
    }

    /// Classic / default placement behaviour (sourced from `DifficultyEngine`).
    static var `default`: NumberPlacementParameters {
        preset(for: .classic)
    }

    /// Engine 4 parameters for `difficulty`, resolved via `DifficultyEngine`.
    static func preset(for difficulty: Difficulty) -> NumberPlacementParameters {
        DifficultyEngine.profile(for: difficulty).placementParameters
    }
}
