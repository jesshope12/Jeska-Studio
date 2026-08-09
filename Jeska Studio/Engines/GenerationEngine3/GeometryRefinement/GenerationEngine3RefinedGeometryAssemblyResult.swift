//
//  GenerationEngine3RefinedGeometryAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Refined Geometry Assembly outcome.
//
//  Records whether Geometry Refinement Decisions were organised into one
//  coherent Refined Geometry ready for Paintability Evaluation. Does not
//  carry paintability, quality, or generation outcomes.
//

import Foundation

/// Outcome of attempting Refined Geometry Assembly for a Geometry Refinement Decision Collection.
nonisolated enum GenerationEngine3RefinedGeometryAssemblyResult: Sendable, Hashable {
    /// Geometry Refinement Decisions organised into one coherent Refined Geometry.
    case assembled(GenerationEngine3RefinedGeometryAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3RefinedGeometryAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
