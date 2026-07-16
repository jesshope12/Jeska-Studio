//
//  PaintabilityPlannerEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Generation v2 Engine 3 — decides how the image should be turned into paintable regions.
///
/// Responsibility: interpret `VisualAnalysis` into a `PaintabilityPlan` (region budget,
/// protected structure, merge/split intent, difficulty-aware targets). Does not build
/// pixel regions; that is Region Builder’s job.
///
/// Independent from Generation v1 merge / colouring-optimiser decision logic.
nonisolated protocol PaintabilityPlannerEngine: GeneratorEngine
where Input == PaintabilityPlannerInput, Output == PaintabilityPlannerResult {}

/// Architectural scaffold for Paintability Planning.
///
/// Passes analysis through unchanged and emits an empty `PaintabilityPlan`.
nonisolated struct PlaceholderPaintabilityPlannerEngine: PaintabilityPlannerEngine {
    func process(_ input: PaintabilityPlannerInput) throws -> PaintabilityPlannerResult {
        PaintabilityPlannerResult(
            quantisation: input.quantisation,
            analysis: input.analysis,
            plan: .empty
        )
    }
}
