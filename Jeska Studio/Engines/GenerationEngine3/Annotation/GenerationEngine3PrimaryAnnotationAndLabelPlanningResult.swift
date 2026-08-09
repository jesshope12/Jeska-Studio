//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Annotation & Label Planning outcome.
//
//  Records whether Annotation & Label Planning Strategy and admitted authorities
//  were transformed into Primary planning Decisions. Does not carry Secondary,
//  Assembly, Publication, rendering, or generation behaviour.
//

import Foundation

/// Outcome of attempting Primary Annotation & Label Planning from Strategy + admitted authorities.
nonisolated enum GenerationEngine3PrimaryAnnotationAndLabelPlanningResult: Sendable, Hashable {
    /// Primary planning Decisions recorded into the Annotation & Label Planning Decision Collection.
    case evaluated(GenerationEngine3PrimaryAnnotationAndLabelPlanning)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3PrimaryAnnotationAndLabelPlanning? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
