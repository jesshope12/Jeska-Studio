//
//  GenerationEngine3ArtworkPlanAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artwork Plan Assembly outcome.
//
//  Records whether Planning Decisions were organised into one coherent
//  Artwork Plan ready for Artwork Authoring. Does not carry region geometry
//  or authoring outcomes.
//

import Foundation

/// Outcome of attempting Artwork Plan Assembly for a Planning Decision Collection.
nonisolated enum GenerationEngine3ArtworkPlanAssemblyResult: Sendable, Hashable {
    /// Planning Decisions organised into one coherent Artwork Plan.
    case assembled(GenerationEngine3ArtworkPlanAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3ArtworkPlanAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
