//
//  GenerationEngine3ArtisticIntentAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Intent Assembly outcome.
//
//  Records whether Artistic Findings were organised into one coherent
//  Artistic Intent ready for Artwork Planning. Does not carry Artwork Plans
//  or region geometry.
//

import Foundation

/// Outcome of attempting Artistic Intent Assembly for an Artistic Finding Collection.
nonisolated enum GenerationEngine3ArtisticIntentAssemblyResult: Sendable, Hashable {
    /// Artistic Findings organised into one coherent Artistic Intent.
    case assembled(GenerationEngine3ArtisticIntentAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3ArtisticIntentAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
