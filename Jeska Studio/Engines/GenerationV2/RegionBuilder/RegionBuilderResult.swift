//
//  RegionBuilderResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 4: Region Builder.
///
/// ```
/// Quantised Image + PaintabilityPlan → Region Builder → RegionBuilderResult
/// ```
///
/// Sprint G4.2: carries deterministic `seeds` and grown `regions`. Coverage may
/// still be incomplete (unassigned pixels are allowed). Does not carry Visual
/// Analysis maps.
nonisolated struct RegionBuilderResult: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan
    /// Deterministic growth origins from Seed Selection.
    let seeds: [RegionSeed]
    /// Initial regions from Growth (disjoint pixel ownership).
    let regions: [BuiltRegion]
    /// Number of regions produced (`regions.count`).
    var regionCount: Int { regions.count }
    /// `true` when every pixel is assigned to a region. `false` until Coverage lands.
    let coverageComplete: Bool

    /// Scaffold result with no seeds or regions.
    static func empty(quantisation: ColourQuantisationResult, plan: PaintabilityPlan) -> RegionBuilderResult {
        RegionBuilderResult(
            quantisation: quantisation,
            plan: plan,
            seeds: [],
            regions: [],
            coverageComplete: false
        )
    }
}
