//
//  RegionImportance.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Immutable analysis of one segmented region for future simplification decisions.
///
/// All fields are measurements only — no mutable state, no merge instructions.
nonisolated struct RegionImportance: Sendable, Equatable, Identifiable {
    /// Matching `PaintableRegion.id`.
    let regionID: UInt32
    /// Composite visual importance in `0...1` (higher ⇒ keep / protect).
    let visualImportance: Double
    /// Boundary shared with neighbours relative to perimeter (`0...1`).
    let edgeStrength: Double
    /// Strongest palette contrast vs adjacent regions (`0...1`).
    let colourContrast: Double
    /// Shape compactness (`0...1`).
    let compactness: Double
    /// Bounding-box elongation (≥ 1).
    let elongation: Double
    /// Perimeter / area ratio.
    let perimeterAreaRatio: Double
    /// Isolation score (`0...1`, higher ⇒ more isolated).
    let isolationScore: Double
    /// Noise likelihood (`0...1`, higher ⇒ more noise-like).
    let noiseProbability: Double

    var id: UInt32 { regionID }
}
