//
//  GenerationEngine3PrimaryRegionConstructionResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Region Construction outcome.
//
//  Records whether Construction Strategy was transformed into Primary Region
//  Construction Decisions. Does not carry Secondary Region Construction,
//  Region Model Assembly, geometry, or generation behaviour.
//

import Foundation

/// Outcome of attempting Primary Region Construction from Construction Strategy.
nonisolated enum GenerationEngine3PrimaryRegionConstructionResult: Sendable, Hashable {
    /// Primary Region Construction Decisions recorded into the Region Construction Decision Collection.
    case constructed(GenerationEngine3PrimaryRegionConstruction)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isConstructed: Bool {
        if case .constructed = self { return true }
        return false
    }

    var construction: GenerationEngine3PrimaryRegionConstruction? {
        if case let .constructed(construction) = self { return construction }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
