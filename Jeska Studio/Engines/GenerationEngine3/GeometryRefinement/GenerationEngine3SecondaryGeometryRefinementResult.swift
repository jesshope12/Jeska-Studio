//
//  GenerationEngine3SecondaryGeometryRefinementResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Geometry Refinement outcome.
//
//  Records whether Primary Geometry Refinement was transformed into Secondary
//  Geometry Refinement Decisions. Does not carry Refined Geometry Assembly,
//  paintability, or generation behaviour.
//

import Foundation

/// Outcome of attempting Secondary Geometry Refinement from Primary Geometry Refinement.
nonisolated enum GenerationEngine3SecondaryGeometryRefinementResult: Sendable, Hashable {
    /// Secondary Geometry Refinement Decisions recorded into the Geometry Refinement Decision Collection.
    case refined(GenerationEngine3SecondaryGeometryRefinement)

    /// Explicit rejection; fail-closed — no secondary decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isRefined: Bool {
        if case .refined = self { return true }
        return false
    }

    var refinement: GenerationEngine3SecondaryGeometryRefinement? {
        if case let .refined(refinement) = self { return refinement }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
