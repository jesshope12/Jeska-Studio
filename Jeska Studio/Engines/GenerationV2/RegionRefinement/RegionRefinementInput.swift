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
nonisolated struct RegionRefinementInput: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan
    let regions: [BuiltRegion]

    init(builderResult: RegionBuilderResult) {
        self.quantisation = builderResult.quantisation
        self.plan = builderResult.plan
        self.regions = builderResult.regions
    }

    var regionCount: Int { regions.count }
}
