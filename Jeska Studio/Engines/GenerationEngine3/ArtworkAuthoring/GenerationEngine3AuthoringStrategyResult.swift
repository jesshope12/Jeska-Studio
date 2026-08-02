//
//  GenerationEngine3AuthoringStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Authoring Strategy outcome.
//
//  Records whether an Artwork Plan was transformed into Authoring Strategy
//  Decisions. Does not carry Structural Authoring, Detail Authoring, region
//  geometry, or generation behaviour.
//

import Foundation

/// Outcome of attempting Authoring Strategy for an Artwork Plan.
nonisolated enum GenerationEngine3AuthoringStrategyResult: Sendable, Hashable {
    /// Authoring Strategy Decisions recorded into the Authoring Decision Collection.
    case strategised(GenerationEngine3AuthoringStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3AuthoringStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
