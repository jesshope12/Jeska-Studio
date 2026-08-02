//
//  GenerationEngine3RegionDensityPlanningResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Density Planning outcome.
//
//  Records whether Artistic Intent was transformed into Region Density
//  Planning Decisions under Preservation, Simplification, and Detail
//  Planning constraints. Does not carry region construction, Artwork
//  Authoring, or geometry.
//

import Foundation

/// Outcome of attempting Region Density Planning for Artistic Intent.
nonisolated enum GenerationEngine3RegionDensityPlanningResult: Sendable, Hashable {
    /// Region Density Planning Decisions recorded into the Planning Decision Collection.
    case planned(GenerationEngine3RegionDensityPlanning)

    /// Explicit rejection; fail-closed — no density decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isPlanned: Bool {
        if case .planned = self { return true }
        return false
    }

    var planning: GenerationEngine3RegionDensityPlanning? {
        if case let .planned(planning) = self { return planning }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
