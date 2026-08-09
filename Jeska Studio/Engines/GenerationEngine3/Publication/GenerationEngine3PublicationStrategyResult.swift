//
//  GenerationEngine3PublicationStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Strategy outcome.
//
//  Records whether admitted Annotation & Label Planning and completed-generation
//  authorities were transformed into Publication Strategy Decisions. Does not
//  carry primary/secondary publication, Assembly, Export, or rendering behaviour.
//

import Foundation

/// Outcome of attempting Publication Strategy for admitted upstream authorities.
nonisolated enum GenerationEngine3PublicationStrategyResult: Sendable, Hashable {
    /// Publication Strategy Decisions recorded into the Decision Collection.
    case strategised(GenerationEngine3PublicationStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3PublicationStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
