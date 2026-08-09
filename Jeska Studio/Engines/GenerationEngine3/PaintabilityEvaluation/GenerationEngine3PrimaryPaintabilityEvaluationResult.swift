//
//  GenerationEngine3PrimaryPaintabilityEvaluationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Paintability Evaluation outcome.
//
//  Records whether Paintability Evaluation Strategy and Refined Geometry were
//  transformed into Primary Paintability Evaluation Decisions. Does not carry
//  Secondary Paintability Evaluation, Paintability Evaluation Assembly, quality
//  validation, or generation behaviour.
//

import Foundation

/// Outcome of attempting Primary Paintability Evaluation from Strategy + Refined Geometry.
nonisolated enum GenerationEngine3PrimaryPaintabilityEvaluationResult: Sendable, Hashable {
    /// Primary Paintability Evaluation Decisions recorded into the Paintability Evaluation Decision Collection.
    case evaluated(GenerationEngine3PrimaryPaintabilityEvaluation)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isEvaluated: Bool {
        if case .evaluated = self { return true }
        return false
    }

    var evaluation: GenerationEngine3PrimaryPaintabilityEvaluation? {
        if case let .evaluated(evaluation) = self { return evaluation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
