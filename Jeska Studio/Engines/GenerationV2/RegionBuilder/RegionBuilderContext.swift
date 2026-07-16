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
/// Contains **only** the Engine 1 quantised image and the Engine 3
/// `PaintabilityPlan`. Visual Analysis maps (`EdgeMap`, `GradientMap`,
/// `TextureMap`, `NoiseMap`, `ColourContinuityMap`, `SaliencyMap`) must never
/// appear here — those belong exclusively to the Paintability Decision Engine.
nonisolated struct RegionBuilderContext: Sendable {
    /// Engine 1 colour-quantisation output (image + palette).
    let quantisation: ColourQuantisationResult
    /// Engine 3 decisions that constrain seeding, growth, and budget.
    let plan: PaintabilityPlan

    /// Planned image width in pixels.
    var width: Int { plan.width }
    /// Planned image height in pixels.
    var height: Int { plan.height }

    init(quantisation: ColourQuantisationResult, plan: PaintabilityPlan) {
        self.quantisation = quantisation
        self.plan = plan
    }

    init(input: RegionBuilderInput) {
        self.quantisation = input.quantisation
        self.plan = input.plan
    }
}
