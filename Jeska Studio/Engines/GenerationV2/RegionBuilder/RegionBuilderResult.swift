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
/// Sprint G4.4: carries deterministic `seeds`, complete `regions` (one owner per
/// pixel), budget diagnostics, and coverage diagnostics. Does not carry Visual
/// Analysis maps.
nonisolated struct RegionBuilderResult: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan
    /// Deterministic growth origins from Seed Selection.
    let seeds: [RegionSeed]
    /// Regions after Growth, Budget, and Coverage (disjoint complete ownership).
    let regions: [BuiltRegion]
    /// Number of regions produced (`regions.count`).
    var regionCount: Int { regions.count }
    /// `true` when every image pixel belongs to exactly one region.
    let coverageComplete: Bool
    /// Budget enforcement tallies (counts vs target, merge classifications).
    let budgetDiagnostics: RegionBudgetDiagnostics
    /// Coverage completion tallies (assigned / unassigned / fill-in count).
    let coverageDiagnostics: CoverageDiagnostics

    /// Scaffold result with no seeds or regions.
    static func empty(quantisation: ColourQuantisationResult, plan: PaintabilityPlan) -> RegionBuilderResult {
        RegionBuilderResult(
            quantisation: quantisation,
            plan: plan,
            seeds: [],
            regions: [],
            coverageComplete: false,
            budgetDiagnostics: RegionBudgetDiagnostics.make(
                regions: [],
                budget: plan.regionBudget,
                absorbedCount: 0
            ),
            coverageDiagnostics: .empty
        )
    }
}
