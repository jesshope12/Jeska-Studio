//
//  RegionGrowthEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Grows regions from seeds across the quantised image.
///
/// # Future responsibility
///
/// - Expand from each `RegionSeed` into a `BuiltRegion`.
/// - Respect `protectedBoundaries` (hard cuts).
/// - Respect `protectedGradients` (keep soft ramps coherent).
/// - Follow `preferredRegionGrowth` when choosing expansion direction.
/// - Stay within palette / colour constraints of the quantised image.
///
/// # Architectural rule
///
/// Receives only `RegionBuilderContext` plus seeds. Must not read Visual
/// Analysis maps — plan fields already encode those decisions.
///
/// Sprint G4.0: architecture scaffold — returns no regions.
nonisolated protocol RegionGrowthEngine: Sendable {
    func growRegions(
        context: RegionBuilderContext,
        seeds: [RegionSeed]
    ) throws -> [BuiltRegion]
}

/// Placeholder growth — emits an empty region list (no flood fill / growing).
nonisolated struct PlaceholderRegionGrowthEngine: RegionGrowthEngine {
    func growRegions(
        context: RegionBuilderContext,
        seeds: [RegionSeed]
    ) throws -> [BuiltRegion] {
        _ = context
        _ = seeds
        return []
    }
}
