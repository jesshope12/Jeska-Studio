//
//  GenerationEngine3SecondaryQualityValidationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Quality Validation outcome.
//
//  Records whether Primary Quality Validation was extended with complementary
//  Secondary decisions. Does not carry Assembly, Annotation, or Publication.
//

import Foundation

/// Outcome of attempting Secondary Quality Validation from Primary + Strategy + admitted authorities.
nonisolated enum GenerationEngine3SecondaryQualityValidationResult: Sendable, Hashable {
    /// Secondary Quality Validation Decisions recorded into the Quality Validation Decision Collection.
    case evaluated(GenerationEngine3SecondaryQualityValidation)

    /// Explicit rejection; fail-closed — no secondary decisions recorded; Primary remains unchanged.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3SecondaryQualityValidation? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
