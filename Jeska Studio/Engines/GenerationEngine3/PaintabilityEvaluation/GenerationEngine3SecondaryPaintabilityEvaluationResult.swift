//
//  GenerationEngine3SecondaryPaintabilityEvaluationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Paintability Evaluation outcome.
//
//  Records whether Primary Paintability Evaluation was extended with complementary
//  Secondary decisions. Does not carry Assembly, Quality Validation, or generation.
//

import Foundation

/// Outcome of attempting Secondary Paintability Evaluation from Primary + Strategy + Refined Geometry.
nonisolated enum GenerationEngine3SecondaryPaintabilityEvaluationResult: Sendable, Hashable {
    /// Secondary Paintability Evaluation Decisions recorded into the Paintability Evaluation Decision Collection.
    case evaluated(GenerationEngine3SecondaryPaintabilityEvaluation)

    /// Explicit rejection; fail-closed — no secondary decisions recorded; Primary remains unchanged.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3SecondaryPaintabilityEvaluation? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
