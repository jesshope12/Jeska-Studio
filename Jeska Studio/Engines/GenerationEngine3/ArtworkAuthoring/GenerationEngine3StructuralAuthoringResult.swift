//
//  GenerationEngine3StructuralAuthoringResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Authoring outcome.
//
//  Records whether Authoring Strategy was transformed into Structural Authoring
//  Decisions. Does not carry Detail Authoring, Representation Assembly, region
//  geometry, or generation behaviour.
//

import Foundation

/// Outcome of attempting Structural Authoring from Authoring Strategy.
nonisolated enum GenerationEngine3StructuralAuthoringResult: Sendable, Hashable {
    /// Structural Authoring Decisions recorded into the Authoring Decision Collection.
    case authored(GenerationEngine3StructuralAuthoring)

    /// Explicit rejection; fail-closed — no structural decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isAuthored: Bool {
        if case .authored = self { return true }
        return false
    }

    var authoring: GenerationEngine3StructuralAuthoring? {
        if case let .authored(authoring) = self { return authoring }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
