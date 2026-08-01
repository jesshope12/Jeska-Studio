//
//  GenerationEngine3CrossDomainEvidenceAnalysisResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Cross-domain Evidence Analysis outcome.
//
//  Records whether existing Visual Evidence was correlated into Cross-domain
//  Visual Evidence. Does not carry Artistic Findings, Artwork Plans, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Cross-domain Evidence Analysis for a Visual Evidence Collection.
nonisolated enum GenerationEngine3CrossDomainEvidenceAnalysisResult: Sendable, Hashable {
    /// Cross-domain Visual Evidence recorded into the Visual Evidence Collection.
    case analysed(GenerationEngine3CrossDomainEvidenceAnalysis)

    /// Explicit rejection; fail-closed — no cross-domain evidence recorded.
    case rejected(GenerationEngine3ContractError)

    var isAnalysed: Bool {
        if case .analysed = self { return true }
        return false
    }

    var analysis: GenerationEngine3CrossDomainEvidenceAnalysis? {
        if case let .analysed(analysis) = self { return analysis }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
