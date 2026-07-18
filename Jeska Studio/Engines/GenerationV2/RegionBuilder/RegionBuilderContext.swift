//
//  RegionBuilderContext.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Shared working context for Region Builder sub-engines.
///
/// # Architectural rule
///
/// Contains the run `GenerationContext` (quantisation + `DifficultyProfile`) and
/// the Engine 3 `PaintabilityPlan`. Visual Analysis maps (`EdgeMap`, `GradientMap`,
/// `TextureMap`, `NoiseMap`, `ColourContinuityMap`, `SaliencyMap`) must never
/// appear here — those belong exclusively to the Paintability Decision Engine.
///
/// Sprint G4.1: sub-engines receive `difficultyProfile` but must not read intent
/// values yet — Seed Selection, Growth, Budget, and Coverage stay unchanged.
nonisolated struct RegionBuilderContext: Sendable {
    /// Run-scoped quantisation + difficulty profile.
    let context: GenerationContext
    /// Engine 3 decisions that constrain seeding, growth, and budget.
    let plan: PaintabilityPlan

    /// Engine 1 colour-quantisation output (image + palette).
    var quantisation: ColourQuantisationResult { context.quantisation }
    /// Resolved difficulty behaviour for this run.
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    /// Planned image width in pixels.
    var width: Int { plan.width }
    /// Planned image height in pixels.
    var height: Int { plan.height }

    init(context: GenerationContext, plan: PaintabilityPlan) {
        self.context = context
        self.plan = plan
    }

    init(input: RegionBuilderInput) {
        self.context = input.context
        self.plan = input.plan
    }
}
