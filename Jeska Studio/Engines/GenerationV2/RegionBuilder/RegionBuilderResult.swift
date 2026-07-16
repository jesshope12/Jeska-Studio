//
//  RegionBuilderResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 4: Region Builder.
///
/// Region geometry will be added here in a later phase. The scaffold carries only
/// upstream context and a placeholder region count so v2 can evolve without
/// depending on Generation v1 `RegionLabelMap` / `PaintableRegion` types.
nonisolated struct RegionBuilderResult: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
    let plan: PaintabilityPlan
    /// Number of regions produced. Zero in the architectural scaffold.
    let regionCount: Int
}
