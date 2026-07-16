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
/// Region Builder
///         ↓
/// RegionBuilderResult
/// ```
///
/// # Future responsibility
///
/// - Select initial region seeds (`SeedSelectionEngine`)
/// - Grow regions (`RegionGrowthEngine`)
/// - Respect protected boundaries and protected gradients
/// - Follow preferred region growth
/// - Honour `RegionBudget` (`RegionBudgetControlling`)
/// - Produce complete image coverage (`CoverageEngine`)
///
/// Does not refine regions for colouring quality — that is Engine 5.
///
/// # Architectural rule
///
/// Must **not** consume Visual Analysis maps. Only the quantised image and
/// `PaintabilityPlan` are allowed. Analysis maps remain exclusive to the
/// Paintability Decision Engine.
///
/// Independent from Generation v1 Connected-Component Smart Segmentation.
///
/// Sprint G4.0: architecture only — no flood fill, growth, or region creation.
nonisolated protocol RegionBuilderEngine: GeneratorEngine
where Input == RegionBuilderInput, Output == RegionBuilderResult {}

/// Region Builder orchestrator (architecture scaffold).
///
/// Runs the documented sub-pipeline with placeholder engines that return empty
/// seeds / regions and incomplete coverage. Deterministic and side-effect free.
nonisolated struct RegionBuilder: RegionBuilderEngine {
    private let seedSelection: any SeedSelectionEngine
    private let growth: any RegionGrowthEngine
    private let budget: any RegionBudgetControlling
    private let coverage: any CoverageEngine

    init(
        seedSelection: any SeedSelectionEngine = PlaceholderSeedSelectionEngine(),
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
            regions: covered.regions,
            coverageComplete: covered.isComplete
        )
    }
}

/// Compatibility name used by `PlaceholderGenerationV2Pipeline`.
typealias PlaceholderRegionBuilderEngine = RegionBuilder
