//
//  GenerationEngine3ConstructionStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Construction Strategy outcome.
//
//  Records whether an Artwork Representation was transformed into Construction
//  Strategy Decisions. Does not carry primary/secondary region construction,
//  Region Model Assembly, geometry, or generation behaviour.
//

import Foundation

/// Outcome of attempting Construction Strategy for an Artwork Representation.
nonisolated enum GenerationEngine3ConstructionStrategyResult: Sendable, Hashable {
    /// Construction Strategy Decisions recorded into the Region Construction Decision Collection.
    case strategised(GenerationEngine3ConstructionStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3ConstructionStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
