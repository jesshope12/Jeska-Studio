//
//  GenerationEngine3AnnotationAndLabelPlanningStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Strategy outcome.
//
//  Records whether admitted Quality Validation and completed-generation authorities
//  were transformed into Annotation & Label Planning Strategy Decisions. Does not
//  carry primary/secondary planning, Assembly, placement, or publication behaviour.
//

import Foundation

/// Outcome of attempting Annotation & Label Planning Strategy for admitted upstream authorities.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningStrategyResult: Sendable, Hashable {
    /// Annotation & Label Planning Strategy Decisions recorded into the Decision Collection.
    case strategised(GenerationEngine3AnnotationAndLabelPlanningStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
