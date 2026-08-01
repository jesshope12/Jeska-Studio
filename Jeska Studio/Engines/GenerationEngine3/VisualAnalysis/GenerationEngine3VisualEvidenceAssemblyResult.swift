//
//  GenerationEngine3VisualEvidenceAssemblyResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Assembly outcome.
//
//  Records whether Visual Evidence was organised into one coherent package
//  ready for Artistic Interpretation. Does not carry Artistic Findings,
//  Artwork Plans, or region geometry.
//

import Foundation

/// Outcome of attempting Visual Evidence Assembly for a Visual Evidence Collection.
nonisolated enum GenerationEngine3VisualEvidenceAssemblyResult: Sendable, Hashable {
    /// Visual Evidence organised into category groups.
    case assembled(GenerationEngine3VisualEvidenceAssembly)

    /// Explicit rejection; fail-closed — no assembly produced.
    case rejected(GenerationEngine3ContractError)

    var isAssembled: Bool {
        if case .assembled = self { return true }
        return false
    }

    var assembly: GenerationEngine3VisualEvidenceAssembly? {
        if case let .assembled(assembly) = self { return assembly }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
