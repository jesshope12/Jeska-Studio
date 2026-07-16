//
//  RegionBuilderEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Generation v2 Engine 4 — constructs initial paintable regions from the plan.
///
/// Responsibility: turn the quantised image, visual analysis, and paintability plan
/// into an initial region set (labels, bounds, palette membership). Does not refine
/// regions for colouring quality; that is Region Refinement’s job.
///
/// Independent from Generation v1 Connected-Component Smart Segmentation.
nonisolated protocol RegionBuilderEngine: GeneratorEngine
where Input == RegionBuilderInput, Output == RegionBuilderResult {}

/// Architectural scaffold for Region Building.
///
/// Passes planner context through and reports zero regions until construction lands.
nonisolated struct PlaceholderRegionBuilderEngine: RegionBuilderEngine {
    func process(_ input: RegionBuilderInput) throws -> RegionBuilderResult {
        RegionBuilderResult(
            quantisation: input.quantisation,
            analysis: input.analysis,
            plan: input.plan,
            regionCount: 0
        )
    }
}
