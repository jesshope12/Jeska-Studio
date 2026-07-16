//
//  RegionRefinementResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 5: Region Refinement.
///
/// Final v2 region set before Number Placement / Export. Intentionally free of
/// Generation v1 optimiser types and Visual Analysis maps so the handoff
/// adapter can be designed later.
nonisolated struct RegionRefinementResult: Sendable {
    let quantisation: ColourQuantisationResult
    let plan: PaintabilityPlan
    let regions: [BuiltRegion]
    /// Number of regions after refinement.
    var regionCount: Int { regions.count }
}
