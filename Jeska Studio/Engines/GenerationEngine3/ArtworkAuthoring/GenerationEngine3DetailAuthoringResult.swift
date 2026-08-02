//
//  GenerationEngine3DetailAuthoringResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Authoring outcome.
//
//  Records whether Structural Authoring was transformed into Detail Authoring
//  Decisions. Does not carry Representation Assembly, region geometry, or
//  generation behaviour.
//

import Foundation

/// Outcome of attempting Detail Authoring from Structural Authoring.
nonisolated enum GenerationEngine3DetailAuthoringResult: Sendable, Hashable {
    /// Detail Authoring Decisions recorded into the Authoring Decision Collection.
    case authored(GenerationEngine3DetailAuthoring)

    /// Explicit rejection; fail-closed — no detail decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isAuthored: Bool {
        if case .authored = self { return true }
        return false
    }

    var authoring: GenerationEngine3DetailAuthoring? {
        if case let .authored(authoring) = self { return authoring }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
