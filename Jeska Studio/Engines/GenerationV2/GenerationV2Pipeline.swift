//
//  GenerationV2Pipeline.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Top-level contract for Generation Engine v2 (paintability-first).
///
/// ```
/// Import Image
///   → Engine 1 Colour Quantisation          (shared with Generation v1)
///   → Engine 2 Visual Analysis              (v2)
///   → Engine 3 Paintability Decision        (v2)
///   → Engine 4 Region Builder               (v2)
///   → Engine 5 Region Refinement            (v2; placeholder pass-through)
///   → Number Placement                      (shared via GenerationV2TailAdapter)
///   → Palette Assignment / Export           (shared)
/// ```
///
/// `DifficultyProfile` is resolved once into `GenerationContext` and forwarded
/// through every stage. Stages must read intent from the profile — never branch
/// on `Difficulty` directly.
///
/// Generation v1 remains available for benchmarking via `GenerationEngineSelection`.
nonisolated protocol GenerationV2Pipeline: Sendable {
    func process(_ input: GenerationV2Input) throws -> GenerationV2Result
}

/// Composes Generation v2 engines end-to-end through Region Refinement.
///
/// Invoked by `GeneratorViewModel` when `GenerationEngineSelection.activeVersion == .v2`.
/// Region Builder receives only `GenerationContext` + `PaintabilityPlan` (never analysis maps).
///
/// Sprint G4.3a: wraps each major stage in `PipelineProfiler.measure` for
/// diagnostics only — algorithms and outputs are unchanged.
nonisolated struct PlaceholderGenerationV2Pipeline: GenerationV2Pipeline {
    private let visualAnalysisEngine: PlaceholderVisualAnalysisEngine
    private let paintabilityDecisionEngine: DeterministicPaintabilityDecisionEngine
    private let regionBuilderEngine: RegionBuilder
    private let regionRefinementEngine: PlaceholderRegionRefinementEngine

    init(
        visualAnalysisEngine: PlaceholderVisualAnalysisEngine = PlaceholderVisualAnalysisEngine(),
        paintabilityDecisionEngine: DeterministicPaintabilityDecisionEngine = DeterministicPaintabilityDecisionEngine(),
        regionBuilderEngine: RegionBuilder = RegionBuilder(),
        regionRefinementEngine: PlaceholderRegionRefinementEngine = PlaceholderRegionRefinementEngine()
    ) {
        self.visualAnalysisEngine = visualAnalysisEngine
        self.paintabilityDecisionEngine = paintabilityDecisionEngine
        self.regionBuilderEngine = regionBuilderEngine
        self.regionRefinementEngine = regionRefinementEngine
    }

    func process(_ input: GenerationV2Input) throws -> GenerationV2Result {
        print("[GenerationV2] Starting")

        let analysisMeasured = try PipelineProfiler.measure {
            try visualAnalysisEngine.process(
                VisualAnalysisInput(context: input.context)
            )
        }
        let analysisResult = analysisMeasured.value
        print("[GenerationV2] Visual Analysis complete")

        let decisionMeasured = try PipelineProfiler.measure {
            try paintabilityDecisionEngine.process(
                PaintabilityDecisionInput(visualAnalysisResult: analysisResult)
            )
        }
        let decisionResult = decisionMeasured.value
        print("[GenerationV2] Paintability Decision complete")

        print("[GenerationV2] Region Builder starting")
        let builderMeasured = try PipelineProfiler.measure {
            try regionBuilderEngine.process(
                RegionBuilderInput(decisionResult: decisionResult)
            )
        }
        let builderResult = builderMeasured.value
        print(
            "[GenerationV2] Region Builder complete | regions=\(builderResult.regionCount) "
                + "coverageComplete=\(builderResult.coverageComplete)"
        )

        let refinementMeasured = try PipelineProfiler.measure {
            try regionRefinementEngine.process(
                RegionRefinementInput(builderResult: builderResult)
            )
        }
        let refinementResult = refinementMeasured.value
        print("[GenerationV2] Region Refinement complete")

        let image = input.quantisation.quantisedImage
        let budget = refinementResult.plan.regionBudget
        let middleStageTimings = GenerationV2MiddleStageTimings(
            visualAnalysisMilliseconds: analysisMeasured.seconds.milliseconds,
            paintabilityDecisionMilliseconds: decisionMeasured.seconds.milliseconds,
            regionBuilder: builderResult.stageTimings,
            regionRefinementMilliseconds: refinementMeasured.seconds.milliseconds,
            imageWidth: image.width,
            imageHeight: image.height,
            seedCount: builderResult.seeds.count,
            regionCount: refinementResult.regionCount,
            regionBudgetTarget: budget.targetRegionCount,
            regionBudgetMinimum: budget.minimumRegionCount,
            regionBudgetMaximum: budget.maximumRegionCount,
            coverageComplete: builderResult.coverageComplete,
            coverageDiagnostics: builderResult.coverageDiagnostics
        )

        return GenerationV2Result(
            context: refinementResult.context,
            analysis: analysisResult.analysis,
            plan: refinementResult.plan,
            regionCount: refinementResult.regionCount,
            refinement: refinementResult,
            middleStageTimings: middleStageTimings
        )
    }
}
