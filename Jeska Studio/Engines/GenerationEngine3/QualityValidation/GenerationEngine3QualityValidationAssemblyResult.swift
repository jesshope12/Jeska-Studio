//
//  GenerationEngine3QualityValidationAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Assembly outcome.
//
//  Records whether Strategy, Primary, and Secondary Quality Validation
//  evidence were organised into one coherent Quality Validation ready for
//  Annotation & Label Planning. Does not carry annotation or publication outcomes.
//

import Foundation

/// Outcome of attempting Quality Validation Assembly.
nonisolated enum GenerationEngine3QualityValidationAssemblyResult: Sendable, Hashable {
    /// Strategy, Primary, and Secondary evidence organised into one coherent Quality Validation.
    case assembled(GenerationEngine3QualityValidationAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3QualityValidationAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
