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
/// GenerationContext + PaintabilityPlan → Region Builder → RegionBuilderResult
/// ```
///
/// Sprint G4.4: carries deterministic `seeds`, complete `regions` (one owner per
/// pixel), budget diagnostics, and coverage diagnostics. Does not carry Visual
/// Analysis maps. Forwards `GenerationContext` (including `DifficultyProfile`).
///
/// Sprint G4.3a: carries substage wall-clock timings for diagnostics only.
nonisolated struct RegionBuilderResult: Sendable {
    let context: GenerationContext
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
    /// Substage timings (diagnostics only; does not affect geometry).
    let stageTimings: RegionBuilderStageTimings

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(
        context: GenerationContext,
        plan: PaintabilityPlan,
        seeds: [RegionSeed],
        regions: [BuiltRegion],
        coverageComplete: Bool,
        budgetDiagnostics: RegionBudgetDiagnostics,
        coverageDiagnostics: CoverageDiagnostics,
        stageTimings: RegionBuilderStageTimings = .zero
    ) {
        self.context = context
        self.plan = plan
        self.seeds = seeds
        self.regions = regions
        self.coverageComplete = coverageComplete
        self.budgetDiagnostics = budgetDiagnostics
        self.coverageDiagnostics = coverageDiagnostics
        self.stageTimings = stageTimings
    }

    /// Scaffold result with no seeds or regions.
    static func empty(context: GenerationContext, plan: PaintabilityPlan) -> RegionBuilderResult {
        RegionBuilderResult(
            context: context,
            plan: plan,
            seeds: [],
            regions: [],
            coverageComplete: false,
            budgetDiagnostics: RegionBudgetDiagnostics.make(
                regions: [],
                budget: plan.regionBudget,
                absorbedCount: 0
            ),
            coverageDiagnostics: .empty,
            stageTimings: .zero
        )
    }
}
