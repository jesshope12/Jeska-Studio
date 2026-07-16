//
//  RegionBuilderEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Generation v2 Engine 4 — builds initial paintable regions from a plan.
///
/// # Pipeline
///
/// ```
/// Quantised Image + PaintabilityPlan
///         ↓
/// Seed Selection      ← real (G4.1)
///         ↓
/// Growth              ← placeholder
///         ↓
/// Budget              ← placeholder
///         ↓
/// Coverage            ← placeholder
///         ↓
/// RegionBuilderResult (seeds populated; regions empty)
/// ```
///
/// # Architectural rule
///
/// Must **not** consume Visual Analysis maps. Only the quantised image and
/// `PaintabilityPlan` are allowed.
///
/// Independent from Generation v1 Connected-Component Smart Segmentation.
nonisolated protocol RegionBuilderEngine: GeneratorEngine
where Input == RegionBuilderInput, Output == RegionBuilderResult {}

/// Region Builder orchestrator.
///
/// Runs Seed Selection for real, then placeholder Growth / Budget / Coverage.
/// Does not create paint regions in this sprint.
nonisolated struct RegionBuilder: RegionBuilderEngine {
    private let seedSelection: any SeedSelectionEngine
    private let growth: any RegionGrowthEngine
    private let budget: any RegionBudgetControlling
    private let coverage: any CoverageEngine

    init(
        seedSelection: any SeedSelectionEngine = DeterministicSeedSelectionEngine(),
        growth: any RegionGrowthEngine = PlaceholderRegionGrowthEngine(),
        budget: any RegionBudgetControlling = PlaceholderRegionBudgetController(),
        coverage: any CoverageEngine = PlaceholderCoverageEngine()
    ) {
        self.seedSelection = seedSelection
        self.growth = growth
        self.budget = budget
        self.coverage = coverage
    }

    func process(_ input: RegionBuilderInput) throws -> RegionBuilderResult {
        let context = RegionBuilderContext(input: input)

        let seeds = try seedSelection.selectSeeds(context: context)
        let grown = try growth.growRegions(context: context, seeds: seeds)
        let budgeted = try budget.enforceBudget(context: context, regions: grown)
        let covered = try coverage.ensureCoverage(context: context, regions: budgeted)

        return RegionBuilderResult(
            quantisation: context.quantisation,
            plan: context.plan,
            seeds: seeds,
            regions: covered.regions,
            coverageComplete: covered.isComplete
        )
    }
}

/// Compatibility name used by `PlaceholderGenerationV2Pipeline`.
typealias PlaceholderRegionBuilderEngine = RegionBuilder
