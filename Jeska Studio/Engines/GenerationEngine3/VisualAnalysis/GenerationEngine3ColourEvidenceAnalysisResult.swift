//
//  GenerationEngine3ColourEvidenceAnalysisResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Evidence Analysis outcome.
//
//  Records whether colour observations were transformed into Colour Visual
//  Evidence. Does not carry palettes, Artistic Findings, Artwork Plans, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Colour Evidence Analysis for colour observations.
nonisolated enum GenerationEngine3ColourEvidenceAnalysisResult: Sendable, Hashable {
    /// Colour Visual Evidence recorded into the Visual Evidence Collection.
    case analysed(GenerationEngine3ColourEvidenceAnalysis)

    /// Explicit rejection; fail-closed — no colour evidence recorded.
    case rejected(GenerationEngine3ContractError)

    var isAnalysed: Bool {
        if case .analysed = self { return true }
        return false
    }

    var analysis: GenerationEngine3ColourEvidenceAnalysis? {
        if case let .analysed(analysis) = self { return analysis }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
