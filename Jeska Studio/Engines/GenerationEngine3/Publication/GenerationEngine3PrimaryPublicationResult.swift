//
//  GenerationEngine3PrimaryPublicationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Publication outcome.
//
//  Records whether Publication Strategy and admitted authorities were
//  transformed into Primary Publication Decisions. Does not carry Secondary,
//  Assembly, Export, rendering, or publicationReady behaviour.
//

import Foundation

/// Outcome of attempting Primary Publication from Strategy + admitted authorities.
nonisolated enum GenerationEngine3PrimaryPublicationResult: Sendable, Hashable {
    /// Primary Publication Decisions recorded into the Publication Decision Collection.
    case evaluated(GenerationEngine3PrimaryPublication)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3PrimaryPublication? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
