//
//  GenerationEngine3SecondaryPublicationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Publication outcome.
//
//  Records whether Primary Publication was extended with complementary
//  Secondary decisions. Does not carry Assembly, Export, rendering, or
//  publicationReady behaviour.
//

import Foundation

/// Outcome of attempting Secondary Publication from Primary + Strategy + admitted authorities.
nonisolated enum GenerationEngine3SecondaryPublicationResult: Sendable, Hashable {
    /// Secondary Publication Decisions recorded into the Publication Decision Collection.
    case evaluated(GenerationEngine3SecondaryPublication)

    /// Explicit rejection; fail-closed — no secondary decisions recorded; Primary remains unchanged.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3SecondaryPublication? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
