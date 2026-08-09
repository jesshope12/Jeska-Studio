//
//  GenerationEngine3PaintabilityEvaluationStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Strategy outcome.
//
//  Records whether Refined Geometry was transformed into Paintability Evaluation
//  Strategy Decisions. Does not carry primary/secondary evaluation,
//  Paintability Evaluation Assembly, quality validation, or generation behaviour.
//

import Foundation

/// Outcome of attempting Paintability Evaluation Strategy for Refined Geometry.
nonisolated enum GenerationEngine3PaintabilityEvaluationStrategyResult: Sendable, Hashable {
    /// Paintability Evaluation Strategy Decisions recorded into the Paintability Evaluation Decision Collection.
    case strategised(GenerationEngine3PaintabilityEvaluationStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3PaintabilityEvaluationStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
