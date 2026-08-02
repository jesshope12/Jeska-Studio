//
//  GenerationEngine3SpatialInterpretationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Interpretation outcome.
//
//  Records whether Spatial Visual Evidence was transformed into Spatial
//  Artistic Findings. Does not carry Artistic Intent, Artwork Plans, or
//  region geometry.
//

import Foundation

/// Outcome of attempting Spatial Interpretation for spatial Visual Evidence.
nonisolated enum GenerationEngine3SpatialInterpretationResult: Sendable, Hashable {
    /// Spatial Artistic Findings recorded into the Artistic Finding Collection.
    case interpreted(GenerationEngine3SpatialInterpretation)

    /// Explicit rejection; fail-closed — no spatial findings recorded.
    case rejected(GenerationEngine3ContractError)

    var isInterpreted: Bool {
        if case .interpreted = self { return true }
        return false
    }

    var interpretation: GenerationEngine3SpatialInterpretation? {
        if case let .interpreted(interpretation) = self { return interpretation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
