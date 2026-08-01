//
//  GenerationEngine3StructuralEvidenceAnalysisResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Evidence Analysis outcome.
//
//  Records whether structural observations were transformed into Structural
//  Visual Evidence. Does not carry Artistic Findings, Artwork Plans, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Structural Evidence Analysis for structural observations.
nonisolated enum GenerationEngine3StructuralEvidenceAnalysisResult: Sendable, Hashable {
    /// Structural Visual Evidence recorded into the Visual Evidence Collection.
    case analysed(GenerationEngine3StructuralEvidenceAnalysis)

    /// Explicit rejection; fail-closed — no structural evidence recorded.
    case rejected(GenerationEngine3ContractError)

    var isAnalysed: Bool {
        if case .analysed = self { return true }
        return false
    }

    var analysis: GenerationEngine3StructuralEvidenceAnalysis? {
        if case let .analysed(analysis) = self { return analysis }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
