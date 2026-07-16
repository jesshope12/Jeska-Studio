//
//  RegionSeed.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// A suitable starting point for a future paint region.
///
/// Seeds are **not** regions: they do not own pixels and do not grow.
/// They only mark where `RegionGrowthEngine` should begin.
///
/// Produced by `DeterministicSeedSelectionEngine` from the quantised image and
/// `PaintabilityPlan` only — never from Visual Analysis maps.
nonisolated struct RegionSeed: Sendable, Equatable, Identifiable {
    /// Stable 1-based seed identifier (deterministic order).
    let id: UInt32
    /// Pixel x-coordinate in the quantised image.
    let x: Int
    /// Pixel y-coordinate in the quantised image.
    let y: Int
    /// Overall suitability as a growth origin (`0...1`).
    let confidence: Float
    /// Protected-structure strength at this location (`0...1`).
    let localImportance: Float
    /// Preferred region-growth strength at this location (`0...1`).
    let preferredGrowthStrength: Float
    /// Protected-gradient strength — soft-ramp coherence cue (`0...1`).
    let gradientProtection: Float
    /// Packed 8-bit RGB of the quantised pixel (`0xRRGGBB`) for colour-stable growth.
    let quantisedColourKey: UInt32

    /// Growth ordering priority (higher first). Matches `confidence`.
    var priority: Float { confidence }
}
