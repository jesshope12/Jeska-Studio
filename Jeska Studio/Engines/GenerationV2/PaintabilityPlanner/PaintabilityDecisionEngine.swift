//
//  PaintabilityDecisionEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Generation v2 Engine 3 — Paintability Decision Engine.
///
/// Responsibility: interpret `VisualAnalysis` into a `PaintabilityPlan` that
/// captures protected boundaries, protected gradients, simplification zones,
/// region budget, preferred region growth, and protected structures.
///
/// Decision-only: must not create, merge, split, or label regions. Region
/// geometry is Engine 4 (Region Builder).
///
/// Independent from Generation v1 merge / colouring-optimiser decision logic.
///
/// Sprint G3.0: protocol + placeholder only. Not wired into
/// `GenerationV2Pipeline` or the Studio UI yet — see
/// `PaintabilityDecisionSpecification` for the rules this engine will apply.
nonisolated protocol PaintabilityDecisionEngine: GeneratorEngine
where Input == PaintabilityDecisionInput, Output == PaintabilityDecisionResult {}

/// Architectural placeholder for Engine 3 decisions.
///
/// Passes quantisation and analysis through unchanged and emits a sized
/// placeholder `PaintabilityPlan`. No decision rules are evaluated yet.
nonisolated struct PlaceholderPaintabilityDecisionEngine: PaintabilityDecisionEngine {
    func process(_ input: PaintabilityDecisionInput) throws -> PaintabilityDecisionResult {
        let analysis = input.analysis
        return PaintabilityDecisionResult(
            quantisation: input.quantisation,
            analysis: analysis,
            plan: .placeholder(width: analysis.width, height: analysis.height)
        )
    }
}
