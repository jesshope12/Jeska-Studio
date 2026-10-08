//
//  GenerationEngine3PaletteStrategyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Palette Strategy outcome.
//
//  Records whether Artistic Intent was recorded as Palette Strategy.
//  Does not carry a physical palette, region realisation, or geometry.
//

import Foundation

/// Outcome of attempting Palette Strategy for Artistic Intent.
nonisolated enum GenerationEngine3PaletteStrategyResult: Sendable, Hashable {
    /// Palette Strategy decisions recorded into the Planning Decision Collection
    /// and the Palette Design strategy stage.
    case planned(GenerationEngine3PaletteStrategy)

    /// Explicit rejection; fail-closed — no palette strategy decisions recorded.
    case rejected(GenerationEngine3ContractError)

    var isPlanned: Bool {
        if case .planned = self { return true }
        return false
    }

    var strategy: GenerationEngine3PaletteStrategy? {
        if case let .planned(strategy) = self { return strategy }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
