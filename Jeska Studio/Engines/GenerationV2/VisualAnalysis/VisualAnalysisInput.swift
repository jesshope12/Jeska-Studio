//
//  VisualAnalysisInput.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Input for Generation v2 Engine 2: Visual Analysis.
///
/// Consumes Engine 1 (Colour Quantisation) output without mutating it.
nonisolated struct VisualAnalysisInput: Sendable {
    let quantisation: ColourQuantisationResult

    init(quantisationResult: ColourQuantisationResult) {
        self.quantisation = quantisationResult
    }
}
