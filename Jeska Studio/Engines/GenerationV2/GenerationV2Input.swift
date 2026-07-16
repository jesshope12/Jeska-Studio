//
//  GenerationV2Input.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import Foundation

/// Entry input for the Generation Engine v2 paintability-first pipeline.
///
/// Starts after shared Engine 1 (Colour Quantisation). Import and quantisation
/// remain outside this type so Generation v1 and v2 can share them.
nonisolated struct GenerationV2Input: Sendable {
    let quantisation: ColourQuantisationResult

    init(quantisationResult: ColourQuantisationResult) {
        self.quantisation = quantisationResult
    }
}
