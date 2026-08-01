//
//  GenerationEngine3ColourInterpretationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Interpretation outcome.
//
//  Records whether Colour Visual Evidence was transformed into Colour
//  Artistic Findings. Does not carry Artistic Intent, Artwork Plans,
//  palettes, or region geometry.
//

import Foundation

/// Outcome of attempting Colour Interpretation for colour Visual Evidence.
nonisolated enum GenerationEngine3ColourInterpretationResult: Sendable, Hashable {
    /// Colour Artistic Findings recorded into the Artistic Finding Collection.
    case interpreted(GenerationEngine3ColourInterpretation)

    /// Explicit rejection; fail-closed — no colour findings recorded.
    case rejected(GenerationEngine3ContractError)

    var isInterpreted: Bool {
        if case .interpreted = self { return true }
        return false
    }

    var interpretation: GenerationEngine3ColourInterpretation? {
        if case let .interpreted(interpretation) = self { return interpretation }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
