//
//  GenerationEngine3PrimaryQualityValidationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Quality Validation outcome.
//
//  Records whether Quality Validation Strategy and admitted completed-generation
//  authorities were transformed into Primary Quality Validation Decisions. Does
//  not carry Secondary Quality Validation, Quality Validation Assembly, Annotation,
//  Publication, or generation behaviour.
//

import Foundation

/// Outcome of attempting Primary Quality Validation from Strategy + admitted authorities.
nonisolated enum GenerationEngine3PrimaryQualityValidationResult: Sendable, Hashable {
    /// Primary Quality Validation Decisions recorded into the Quality Validation Decision Collection.
    case evaluated(GenerationEngine3PrimaryQualityValidation)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3PrimaryQualityValidation? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
