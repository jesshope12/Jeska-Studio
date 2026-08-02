//
//  GenerationEngine3SimplificationPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Simplification Planning outcome.
//
//  Records whether Artistic Intent was transformed into Simplification Planning
//  Decisions under Preservation Planning constraints. Does not carry detail
//  decisions, Artwork Authoring, or region geometry.
//

import Foundation

/// Outcome of attempting Simplification Planning for Artistic Intent.
nonisolated enum GenerationEngine3SimplificationPlanningResult: Sendable, Hashable {
    /// Simplification Planning Decisions recorded into the Planning Decision Collection.
    case planned(GenerationEngine3SimplificationPlanning)

    /// Explicit rejection; fail-closed — no simplification decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isPlanned: Bool {
        if case .planned = self { return true }
        return false
    }

    var planning: GenerationEngine3SimplificationPlanning? {
        if case let .planned(planning) = self { return planning }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
