//
//  GenerationEngine3QualityValidationStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Strategy outcome.
//
//  Records whether admitted completed-generation authorities were transformed into
//  Quality Validation Strategy Decisions. Does not carry primary/secondary
//  validation, Quality Validation Assembly, annotation, or publication behaviour.
//

import Foundation

/// Outcome of attempting Quality Validation Strategy for admitted upstream authorities.
nonisolated enum GenerationEngine3QualityValidationStrategyResult: Sendable, Hashable {
    /// Quality Validation Strategy Decisions recorded into the Quality Validation Decision Collection.
    case strategised(GenerationEngine3QualityValidationStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3QualityValidationStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
