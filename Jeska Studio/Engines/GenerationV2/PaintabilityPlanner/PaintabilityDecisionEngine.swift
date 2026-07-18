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
/// Rules R1–R8 are documented on `PaintabilityDecisionSpecification` and
/// implemented by `PaintabilityDecisionEvaluator`.
nonisolated protocol PaintabilityDecisionEngine: GeneratorEngine
where Input == PaintabilityDecisionInput, Output == PaintabilityDecisionResult {}

/// Deterministic Paintability Decision Engine (Sprint G3.1 / G4.3).
///
/// Evaluates Visual Analysis maps into a meaningful `PaintabilityPlan`,
/// interpreting evidence with `DifficultyProfile` intent knobs.
/// Does not generate regions or alter Generation v1.
nonisolated struct DeterministicPaintabilityDecisionEngine: PaintabilityDecisionEngine {
    func process(_ input: PaintabilityDecisionInput) throws -> PaintabilityDecisionResult {
        let plan = try PaintabilityDecisionEvaluator.evaluate(
            input.analysis,
            profile: input.difficultyProfile
        )
        return PaintabilityDecisionResult(
            context: input.context,
            analysis: input.analysis,
            plan: plan
        )
    }
}

/// Compatibility alias that forwards to `DeterministicPaintabilityDecisionEngine`.
///
/// Kept so existing call sites compile; behaviour is the real decision engine.
nonisolated struct PlaceholderPaintabilityDecisionEngine: PaintabilityDecisionEngine {
    private let engine = DeterministicPaintabilityDecisionEngine()

    func process(_ input: PaintabilityDecisionInput) throws -> PaintabilityDecisionResult {
        try engine.process(input)
    }
}
