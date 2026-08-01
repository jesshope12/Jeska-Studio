//
//  GenerationEngine3StructuralInterpretationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Interpretation outcome.
//
//  Records whether Structural Visual Evidence was transformed into Structural
//  Artistic Findings. Does not carry Artistic Intent, Artwork Plans, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Structural Interpretation for structural Visual Evidence.
nonisolated enum GenerationEngine3StructuralInterpretationResult: Sendable, Hashable {
    /// Structural Artistic Findings recorded into the Artistic Finding Collection.
    case interpreted(GenerationEngine3StructuralInterpretation)

    /// Explicit rejection; fail-closed — no structural findings recorded.
    case rejected(GenerationEngine3ContractError)

    var isInterpreted: Bool {
        if case .interpreted = self { return true }
        return false
    }

    var interpretation: GenerationEngine3StructuralInterpretation? {
        if case let .interpreted(interpretation) = self { return interpretation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
