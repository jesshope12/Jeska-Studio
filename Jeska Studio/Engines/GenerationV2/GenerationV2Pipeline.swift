//
//  GenerationV2Pipeline.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Top-level contract for Generation Engine v2 (paintability-first).
///
/// Intended flow (architecture scaffold — not wired into the app UI):
///
/// ```
/// Import Image
///   → Engine 1 Colour Quantisation          (shared with Generation v1)
///   → Engine 2 Visual Analysis              (v2)
///   → Engine 3 Paintability Planner         (v2)
///   → Engine 4 Region Builder               (v2)
///   → Engine 5 Region Refinement            (v2)
///   → Engine 6 Number Placement             (shared; handoff TBD)
///   → Export                                (shared; handoff TBD)
/// ```
///
/// Generation v1 (Connected Components → Merge / Colouring Optimiser) remains the
/// active production path. This protocol lets v2 evolve without coupling to v1
/// orchestration in `GeneratorViewModel`.
nonisolated protocol GenerationV2Pipeline: Sendable {
    func process(_ input: GenerationV2Input) throws -> GenerationV2Result
}

/// Composes the Generation v2 placeholder engines end-to-end.
///
/// Compiles and runs as a pass-through scaffold. Not invoked by the Studio UI,
/// so Generation v1 output is unchanged.
nonisolated struct PlaceholderGenerationV2Pipeline: GenerationV2Pipeline {
    private let visualAnalysisEngine: PlaceholderVisualAnalysisEngine
    private let paintabilityPlannerEngine: PlaceholderPaintabilityPlannerEngine
    private let regionBuilderEngine: PlaceholderRegionBuilderEngine
    private let regionRefinementEngine: PlaceholderRegionRefinementEngine

    init(
        visualAnalysisEngine: PlaceholderVisualAnalysisEngine = PlaceholderVisualAnalysisEngine(),
        paintabilityPlannerEngine: PlaceholderPaintabilityPlannerEngine = PlaceholderPaintabilityPlannerEngine(),
        regionBuilderEngine: PlaceholderRegionBuilderEngine = PlaceholderRegionBuilderEngine(),
        regionRefinementEngine: PlaceholderRegionRefinementEngine = PlaceholderRegionRefinementEngine()
    ) {
        self.visualAnalysisEngine = visualAnalysisEngine
        self.paintabilityPlannerEngine = paintabilityPlannerEngine
        self.regionBuilderEngine = regionBuilderEngine
        self.regionRefinementEngine = regionRefinementEngine
    }

    func process(_ input: GenerationV2Input) throws -> GenerationV2Result {
        let analysisResult = try visualAnalysisEngine.process(
            VisualAnalysisInput(quantisationResult: input.quantisation)
        )
        let plannerResult = try paintabilityPlannerEngine.process(
            PaintabilityPlannerInput(visualAnalysisResult: analysisResult)
        )
        let builderResult = try regionBuilderEngine.process(
            RegionBuilderInput(plannerResult: plannerResult)
        )
        let refinementResult = try regionRefinementEngine.process(
            RegionRefinementInput(builderResult: builderResult)
        )

        return GenerationV2Result(
            quantisation: refinementResult.quantisation,
            analysis: refinementResult.analysis,
            plan: refinementResult.plan,
            regionCount: refinementResult.regionCount,
            refinement: refinementResult
        )
    }
}
