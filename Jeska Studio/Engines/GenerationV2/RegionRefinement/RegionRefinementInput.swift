//
//  RegionRefinementInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 5: Region Refinement.
///
/// Consumes Region Builder output without mutating it. Does not carry Visual
/// Analysis maps — those remain Decision Engine inputs only.
/// Carries `DifficultyProfile` for future difficulty-aware refinement; unread in G4.1.
nonisolated struct RegionRefinementInput: Sendable {
    let context: GenerationContext
    let plan: PaintabilityPlan
    let regions: [BuiltRegion]

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(builderResult: RegionBuilderResult) {
        self.context = builderResult.context
        self.plan = builderResult.plan
        self.regions = builderResult.regions
    }

    var regionCount: Int { regions.count }
}
