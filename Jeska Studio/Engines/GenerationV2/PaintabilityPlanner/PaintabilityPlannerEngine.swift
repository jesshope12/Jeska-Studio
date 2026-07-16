//
//  PaintabilityPlannerEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Legacy scaffold name for Engine 3 used by `PlaceholderGenerationV2Pipeline`.
///
/// The formal Engine 3 contract is `PaintabilityDecisionEngine`
/// (`PlaceholderPaintabilityDecisionEngine`), which is **not** wired into the
/// pipeline in Sprint G3.0. This planner type remains a pass-through so existing
/// scaffold composition keeps compiling without adopting Decision Engine yet.
nonisolated protocol PaintabilityPlannerEngine: GeneratorEngine
where Input == PaintabilityPlannerInput, Output == PaintabilityPlannerResult {}

/// Pipeline scaffold for Engine 3 — emits a sized placeholder plan only.
///
/// Does not evaluate `PaintabilityDecisionSpecification` rules and does not
/// create regions.
nonisolated struct PlaceholderPaintabilityPlannerEngine: PaintabilityPlannerEngine {
    func process(_ input: PaintabilityPlannerInput) throws -> PaintabilityPlannerResult {
        PaintabilityPlannerResult(
            quantisation: input.quantisation,
            analysis: input.analysis,
            plan: .placeholder(
                width: input.analysis.width,
                height: input.analysis.height
            )
        )
    }
}
