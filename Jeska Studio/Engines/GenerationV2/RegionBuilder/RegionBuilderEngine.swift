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
/// Growth              ← real (G4.2)
///         ↓
/// Budget              ← real (G4.3)
///         ↓
/// Coverage            ← real (G4.4)
///         ↓
/// RegionBuilderResult (seeds + complete built regions + diagnostics)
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
/// Runs real Seed Selection, Growth, Budget, and Coverage. After Coverage,
/// every paintable pixel belongs to exactly one `BuiltRegion` when regions exist.
nonisolated struct RegionBuilder: RegionBuilderEngine {
    private let seedSelection: any SeedSelectionEngine
    private let growth: any RegionGrowthEngine
    private let budget: any RegionBudgetControlling
    private let coverage: any CoverageEngine

    init(
        seedSelection: any SeedSelectionEngine = DeterministicSeedSelectionEngine(),
        growth: any RegionGrowthEngine = DeterministicRegionGrowthEngine(),
        budget: any RegionBudgetControlling = DeterministicRegionBudgetController(),
        coverage: any CoverageEngine = DeterministicCoverageEngine()
    ) {
        self.seedSelection = seedSelection
        self.growth = growth
        self.budget = budget
        self.coverage = coverage
    }

    func process(_ input: RegionBuilderInput) throws -> RegionBuilderResult {
        let context = RegionBuilderContext(input: input)
        #if DEBUG
        HangTrace.begin(
            .regionBuilder,
            detail: "\(context.width)×\(context.height)"
        )
        print("[GenerationV2] Region Builder BEGIN")
        #endif

        let seeds = try seedSelection.selectSeeds(context: context)
        #if DEBUG
        HangTrace.progress("Region Builder after Seed Selection | seeds=\(seeds.count)")
        #endif

        let grown = try growth.growRegions(context: context, seeds: seeds)
        #if DEBUG
        HangTrace.progress("Region Builder after Growth | regions=\(grown.count)")
        #endif

        let budgeted = try budget.enforceBudget(context: context, regions: grown)
        #if DEBUG
        HangTrace.progress(
            "Region Builder after Budget | regions=\(budgeted.regions.count) "
                + "absorbed=\(budgeted.diagnostics.absorbedCount)"
        )
        #endif

        let covered = try coverage.ensureCoverage(context: context, regions: budgeted.regions)
        #if DEBUG
        HangTrace.progress(
            "Region Builder after Coverage | regions=\(covered.regions.count) "
                + "complete=\(covered.isComplete) "
                + "filled=\(covered.diagnostics.pixelsAssignedDuringCoverage)"
        )
        HangTrace.end(
            .regionBuilder,
            detail: "regions=\(covered.regions.count) coverageComplete=\(covered.isComplete)"
        )
        print("[GenerationV2] Region Builder END")
        #endif

        return RegionBuilderResult(
            quantisation: context.quantisation,
            plan: context.plan,
            seeds: seeds,
            regions: covered.regions,
            coverageComplete: covered.isComplete,
            budgetDiagnostics: budgeted.diagnostics,
            coverageDiagnostics: covered.diagnostics
        )
    }
}

/// Compatibility name used by `PlaceholderGenerationV2Pipeline`.
typealias PlaceholderRegionBuilderEngine = RegionBuilder
