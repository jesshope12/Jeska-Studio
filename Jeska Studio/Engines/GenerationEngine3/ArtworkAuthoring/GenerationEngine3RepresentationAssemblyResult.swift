//
//  GenerationEngine3RepresentationAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Representation Assembly outcome.
//
//  Records whether Authoring Decisions were organised into one coherent
//  Artwork Representation ready for Region Construction. Does not carry
//  region geometry or generation outcomes.
//

import Foundation

/// Outcome of attempting Representation Assembly for an Authoring Decision Collection.
nonisolated enum GenerationEngine3RepresentationAssemblyResult: Sendable, Hashable {
    /// Authoring Decisions organised into one coherent Artwork Representation.
    case assembled(GenerationEngine3RepresentationAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3RepresentationAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
