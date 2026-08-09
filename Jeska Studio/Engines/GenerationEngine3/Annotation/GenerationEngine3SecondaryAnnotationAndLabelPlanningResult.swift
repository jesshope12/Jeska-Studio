//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Annotation & Label Planning outcome.
//
//  Records whether Primary Annotation & Label Planning was extended with
//  complementary Secondary decisions. Does not carry Assembly, Publication,
//  rendering, or generation behaviour.
//

import Foundation

/// Outcome of attempting Secondary Annotation & Label Planning from Primary + Strategy + admitted authorities.
nonisolated enum GenerationEngine3SecondaryAnnotationAndLabelPlanningResult: Sendable, Hashable {
    /// Secondary planning Decisions recorded into the Annotation & Label Planning Decision Collection.
    case evaluated(GenerationEngine3SecondaryAnnotationAndLabelPlanning)

    /// Explicit rejection; fail-closed — no secondary decisions recorded; Primary remains unchanged.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3SecondaryAnnotationAndLabelPlanning? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
