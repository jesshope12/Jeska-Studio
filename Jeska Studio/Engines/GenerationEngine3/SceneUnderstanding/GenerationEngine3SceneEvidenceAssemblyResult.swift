//
//  GenerationEngine3SceneEvidenceAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Scene Evidence Assembly outcome.
//
//  Records whether observations were organised into Scene Evidence ready for
//  Visual Analysis. Does not carry Visual Evidence, artistic findings, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Scene Evidence Assembly for an Observation Collection.
nonisolated enum GenerationEngine3SceneEvidenceAssemblyResult: Sendable, Hashable {
    /// Observations organised into Scene Evidence groups.
    case assembled(GenerationEngine3SceneEvidenceAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3SceneEvidenceAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
