//
//  GenerationEngine3PrimaryGeometryRefinementResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Geometry Refinement outcome.
//
//  Records whether Geometry Refinement Strategy was transformed into Primary
//  Geometry Refinement Decisions. Does not carry Secondary Geometry Refinement,
//  Refined Geometry Assembly, paintability, or generation behaviour.
//

import Foundation

/// Outcome of attempting Primary Geometry Refinement from Geometry Refinement Strategy.
nonisolated enum GenerationEngine3PrimaryGeometryRefinementResult: Sendable, Hashable {
    /// Primary Geometry Refinement Decisions recorded into the Geometry Refinement Decision Collection.
    case refined(GenerationEngine3PrimaryGeometryRefinement)

    /// Explicit rejection; fail-closed — no primary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isRefined: Bool {
        if case .refined = self { return true }
        return false
    }

    var refinement: GenerationEngine3PrimaryGeometryRefinement? {
        if case let .refined(refinement) = self { return refinement }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
