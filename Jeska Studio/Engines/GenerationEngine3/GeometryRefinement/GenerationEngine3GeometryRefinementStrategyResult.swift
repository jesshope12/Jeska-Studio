//
//  GenerationEngine3GeometryRefinementStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Strategy outcome.
//
//  Records whether a Region Model was transformed into Geometry Refinement
//  Strategy Decisions. Does not carry primary/secondary refinement,
//  Refined Geometry Assembly, paintability, or generation behaviour.
//

import Foundation

/// Outcome of attempting Geometry Refinement Strategy for a Region Model.
nonisolated enum GenerationEngine3GeometryRefinementStrategyResult: Sendable, Hashable {
    /// Geometry Refinement Strategy Decisions recorded into the Geometry Refinement Decision Collection.
    case strategised(GenerationEngine3GeometryRefinementStrategy)

    /// Explicit rejection; fail-closed — no strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isStrategised: Bool {
        if case .strategised = self { return true }
        return false
    }

    var strategy: GenerationEngine3GeometryRefinementStrategy? {
        if case let .strategised(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
