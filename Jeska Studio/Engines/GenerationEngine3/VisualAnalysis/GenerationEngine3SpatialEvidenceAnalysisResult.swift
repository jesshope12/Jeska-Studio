//
//  GenerationEngine3SpatialEvidenceAnalysisResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Evidence Analysis outcome.
//
//  Records whether spatial observations were transformed into Spatial Visual
//  Evidence. Does not carry Artistic Findings, Artwork Plans, or region
//  geometry.
//

import Foundation

/// Outcome of attempting Spatial Evidence Analysis for spatial observations.
nonisolated enum GenerationEngine3SpatialEvidenceAnalysisResult: Sendable, Hashable {
    /// Spatial Visual Evidence recorded into the Visual Evidence Collection.
    case analysed(GenerationEngine3SpatialEvidenceAnalysis)

    /// Explicit rejection; fail-closed — no spatial evidence recorded.
    case rejected(GenerationEngine3ContractError)

    var isAnalysed: Bool {
        if case .analysed = self { return true }
        return false
    }

    var analysis: GenerationEngine3SpatialEvidenceAnalysis? {
        if case let .analysed(analysis) = self { return analysis }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
