//
//  RegionSeed.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// A candidate starting point for region growth.
///
/// Selected by `SeedSelectionEngine` from the quantised image and
/// `PaintabilityPlan` (protected structures, simplification zones, budget).
/// Sprint G4.0: type definition only — no seeds are emitted yet.
nonisolated struct RegionSeed: Sendable, Equatable, Identifiable {
    /// Stable seed identifier.
    let id: UInt32
    /// Pixel x-coordinate in the quantised image.
    let x: Int
    /// Pixel y-coordinate in the quantised image.
    let y: Int
    /// Relative priority for growth order (`0...1`, higher first). Reserved.
    let priority: Float
}
