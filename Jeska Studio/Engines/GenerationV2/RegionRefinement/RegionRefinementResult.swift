//
//  RegionRefinementResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 5: Region Refinement.
///
/// Final v2 region set before Number Placement / Export. Free of Generation v1
/// optimiser types and Visual Analysis maps. Shared-tail handoff is performed by
/// `GenerationV2TailAdapter`. Forwards `GenerationContext` (including
/// `DifficultyProfile`).
nonisolated struct RegionRefinementResult: Sendable {
    let context: GenerationContext
    let plan: PaintabilityPlan
    let regions: [BuiltRegion]
    /// Number of regions after refinement.
    var regionCount: Int { regions.count }

    var quantisation: ColourQuantisationResult { context.quantisation }
    var difficultyProfile: DifficultyProfile { context.difficultyProfile }

    init(context: GenerationContext, plan: PaintabilityPlan, regions: [BuiltRegion]) {
        self.context = context
        self.plan = plan
        self.regions = regions
    }
}
