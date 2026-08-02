//
//  GenerationEngine3DetailPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Planning outcome.
//
//  Records whether Artistic Intent was transformed into Detail Planning
//  Decisions under Preservation and Simplification Planning constraints.
//  Does not carry region-density decisions, Artwork Authoring, or geometry.
//

import Foundation

/// Outcome of attempting Detail Planning for Artistic Intent.
nonisolated enum GenerationEngine3DetailPlanningResult: Sendable, Hashable {
    /// Detail Planning Decisions recorded into the Planning Decision Collection.
    case planned(GenerationEngine3DetailPlanning)

    /// Explicit rejection; fail-closed — no detail decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isPlanned: Bool {
        if case .planned = self { return true }
        return false
    }

    var planning: GenerationEngine3DetailPlanning? {
        if case let .planned(planning) = self { return planning }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
