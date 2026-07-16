//
//  RegionImportance.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Modular weights for the Phase 3.6.1a visual-importance composite.
///
/// Each weight applies to a normalised `0...1` component. Presets sum to ≈ 1.0.
nonisolated struct VisualImportanceWeights: Sendable, Equatable {
    let edgeStrength: Double
    let colourContrast: Double
    let regionSize: Double
    let shapeStability: Double
    let neighbourConsistency: Double

    /// Default Phase 3.6.1a weighting — edge/contrast lead; size and structure follow.
    static let `default` = VisualImportanceWeights(
        edgeStrength: 0.22,
        colourContrast: 0.22,
        regionSize: 0.20,
        shapeStability: 0.18,
        neighbourConsistency: 0.18
    )

    var total: Double {
        edgeStrength + colourContrast + regionSize + shapeStability + neighbourConsistency
    }
}

/// Immutable analysis of one segmented region for simplification decisions.
///
/// All fields are measurements only — no mutable state, no merge instructions.
nonisolated struct RegionImportance: Sendable, Equatable, Identifiable {
    /// Matching `PaintableRegion.id`.
    let regionID: UInt32
    /// Composite visual importance in `0...1` (higher ⇒ keep / protect).
    let visualImportance: Double
    /// Boundary-weighted edge prominence (`0...1`).
    let edgeStrength: Double
    /// Peak palette contrast vs adjacent regions (`0...1`).
    let colourContrast: Double
    /// Smooth normalised size contribution (`0...1`).
    let regionSizeScore: Double
    /// Clean / stable geometry contribution (`0...1`).
    let shapeStability: Double
    /// Coherent-object / separator contribution (`0...1`).
    let neighbourConsistency: Double
    /// Shape compactness (`0...1`).
    let compactness: Double
    /// Bounding-box elongation (≥ 1).
    let elongation: Double
    /// Perimeter / area ratio.
    let perimeterAreaRatio: Double
    /// Isolation score (`0...1`, higher ⇒ more isolated).
    let isolationScore: Double
    /// Noise likelihood (`0...1`, higher ⇒ more noise-like). Analysis only.
    let noiseProbability: Double

    var id: UInt32 { regionID }
}
