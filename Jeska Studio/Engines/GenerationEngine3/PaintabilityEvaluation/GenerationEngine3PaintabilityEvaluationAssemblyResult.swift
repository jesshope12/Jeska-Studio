//
//  GenerationEngine3PaintabilityEvaluationAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Assembly outcome.
//
//  Records whether Strategy, Primary, and Secondary Paintability Evaluation
//  evidence were organised into one coherent Paintability Evaluation ready for
//  Quality Validation. Does not carry quality, annotation, or publication outcomes.
//

import Foundation

/// Outcome of attempting Paintability Evaluation Assembly.
nonisolated enum GenerationEngine3PaintabilityEvaluationAssemblyResult: Sendable, Hashable {
    /// Strategy, Primary, and Secondary evidence organised into one coherent Paintability Evaluation.
    case assembled(GenerationEngine3PaintabilityEvaluationAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3PaintabilityEvaluationAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
