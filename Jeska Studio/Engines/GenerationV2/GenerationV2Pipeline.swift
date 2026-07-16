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
///   → Engine 3 Paintability Decision        (v2)
///   → Engine 4 Region Builder               (v2)  ← quantised image + plan only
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

/// Composes the Generation v2 scaffold engines end-to-end.
///
/// Compiles and runs as a pass-through scaffold. Not invoked by the Studio UI,
/// so Generation v1 output is unchanged.
///
/// Region Builder receives only quantisation + `PaintabilityPlan` (never analysis maps).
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
        let analysisResult = try visualAnalysisEngine.process(
            VisualAnalysisInput(quantisationResult: input.quantisation)
        )
        let decisionResult = try paintabilityDecisionEngine.process(
            PaintabilityDecisionInput(visualAnalysisResult: analysisResult)
        )
        let builderResult = try regionBuilderEngine.process(
            RegionBuilderInput(decisionResult: decisionResult)
        )
        let refinementResult = try regionRefinementEngine.process(
            RegionRefinementInput(builderResult: builderResult)
        )

        return GenerationV2Result(
            quantisation: refinementResult.quantisation,
            analysis: analysisResult.analysis,
            plan: refinementResult.plan,
            regionCount: refinementResult.regionCount,
            refinement: refinementResult
        )
    }
}
