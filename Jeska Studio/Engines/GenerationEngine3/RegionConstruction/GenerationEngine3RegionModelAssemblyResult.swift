//
//  GenerationEngine3RegionModelAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Assembly outcome.
//
//  Records whether Region Construction Decisions were organised into one
//  coherent Region Model ready for Geometry Refinement. Does not carry
//  geometry or generation outcomes.
//

import Foundation

/// Outcome of attempting Region Model Assembly for a Region Construction Decision Collection.
nonisolated enum GenerationEngine3RegionModelAssemblyResult: Sendable, Hashable {
    /// Region Construction Decisions organised into one coherent Region Model.
    case assembled(GenerationEngine3RegionModelAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3RegionModelAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
