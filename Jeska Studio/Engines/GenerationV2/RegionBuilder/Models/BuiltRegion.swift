//
//  BuiltRegion.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// A paintable region produced by Region Builder growth (Engine 4).
///
/// Owns a disjoint set of pixels. Distinct from Generation v1 `PaintableRegion`
/// so v2 can evolve independently. Used by Budget, Coverage, Refinement, and
/// eventually Export.
nonisolated struct BuiltRegion: Sendable, Equatable, Identifiable {
    /// Stable region identifier (matches originating seed id).
    let id: UInt32
    /// Seed that originated this region.
    let seed: RegionSeed
    /// Row-major pixel indices owned by this region (sorted ascending).
    let pixelIndices: [Int]
    /// Quantised colour key (`0xRRGGBB`) taken from the seed pixel.
    let quantisedColourKey: UInt32
    /// Inclusive bounding box in image coordinates.
    let minX: Int
    let maxX: Int
    let minY: Int
    let maxY: Int
    /// Mean preferred-growth strength across owned pixels (`0...1`).
    let meanPreferredGrowth: Float
    /// Mean protected-boundary strength across owned pixels (`0...1`).
    let meanBoundaryStrength: Float

    /// Number of owned pixels.
    var pixelCount: Int { pixelIndices.count }

    /// Empty scaffold region (no pixels).
    static func placeholder(id: UInt32, seed: RegionSeed) -> BuiltRegion {
        BuiltRegion(
            id: id,
            seed: seed,
            pixelIndices: [],
            quantisedColourKey: seed.quantisedColourKey,
            minX: seed.x,
            maxX: seed.x,
            minY: seed.y,
            maxY: seed.y,
            meanPreferredGrowth: 0,
            meanBoundaryStrength: 0
        )
    }
}
