//
//  GenerationEngine3SecondaryRegionConstructionResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Region Construction outcome.
//
//  Records whether Primary Region Construction was transformed into Secondary
//  Region Construction Decisions. Does not carry Region Model Assembly,
//  geometry, or generation behaviour.
//

import Foundation

/// Outcome of attempting Secondary Region Construction from Primary Region Construction.
nonisolated enum GenerationEngine3SecondaryRegionConstructionResult: Sendable, Hashable {
    /// Secondary Region Construction Decisions recorded into the Region Construction Decision Collection.
    case constructed(GenerationEngine3SecondaryRegionConstruction)

    /// Explicit rejection; fail-closed — no secondary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isConstructed: Bool {
        if case .constructed = self { return true }
        return false
    }

    var construction: GenerationEngine3SecondaryRegionConstruction? {
        if case let .constructed(construction) = self { return construction }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
