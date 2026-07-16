//
//  RegionRefinementInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 5: Region Refinement.
///
/// Consumes Region Builder output without mutating it.
nonisolated struct RegionRefinementInput: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan
    let regionCount: Int

    init(builderResult: RegionBuilderResult) {
        self.quantisation = builderResult.quantisation
        self.analysis = builderResult.analysis
        self.plan = builderResult.plan
        self.regionCount = builderResult.regionCount
    }
}
