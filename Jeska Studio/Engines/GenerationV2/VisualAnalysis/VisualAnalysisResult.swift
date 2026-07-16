//
//  VisualAnalysisResult.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Output from Generation v2 Engine 2: Visual Analysis.
///
/// Carries the upstream quantisation result forward with a `VisualAnalysis` payload
/// for the Paintability Planner. Generation v1 types are intentionally not used.
nonisolated struct VisualAnalysisResult: Sendable {
    let quantisation: ColourQuantisationResult
    let analysis: VisualAnalysis
}
