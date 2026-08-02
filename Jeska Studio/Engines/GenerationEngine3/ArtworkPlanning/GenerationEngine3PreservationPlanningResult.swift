//
//  GenerationEngine3PreservationPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Preservation Planning outcome.
//
//  Records whether Artistic Intent was transformed into Preservation Planning
//  Decisions. Does not carry simplification decisions, Artwork Authoring, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Preservation Planning for Artistic Intent.
nonisolated enum GenerationEngine3PreservationPlanningResult: Sendable, Hashable {
    /// Preservation Planning Decisions recorded into the Planning Decision Collection.
    case planned(GenerationEngine3PreservationPlanning)

    /// Explicit rejection; fail-closed — no preservation decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isPlanned: Bool {
        if case .planned = self { return true }
        return false
    }

    var planning: GenerationEngine3PreservationPlanning? {
        if case let .planned(planning) = self { return planning }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
