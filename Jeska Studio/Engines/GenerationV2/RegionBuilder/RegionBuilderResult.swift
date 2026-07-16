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
/// Sprint G4.0: empty region collection and incomplete coverage until generation
/// sprints land. Does not carry Visual Analysis maps.
nonisolated struct RegionBuilderResult: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan
    /// Initial regions. Empty in the architectural scaffold.
    let regions: [BuiltRegion]
    /// Number of regions produced (`regions.count`).
    var regionCount: Int { regions.count }
    /// `true` when every pixel is assigned to a region. `false` in the scaffold.
    let coverageComplete: Bool

    /// Scaffold result with no regions and incomplete coverage.
    static func empty(quantisation: ColourQuantisationResult, plan: PaintabilityPlan) -> RegionBuilderResult {
        RegionBuilderResult(
            quantisation: quantisation,
            plan: plan,
            regions: [],
            coverageComplete: false
        )
    }
}
