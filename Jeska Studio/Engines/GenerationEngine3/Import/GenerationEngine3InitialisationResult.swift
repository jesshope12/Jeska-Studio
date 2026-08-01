//
//  GenerationEngine3InitialisationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model initialisation outcome.
//
//  Records whether Import completed the admitted starting state after Source
//  Validation. Does not carry observation, plan, region, or quality content.
//

import Foundation

/// Durable record of successful Canonical Artwork Model initialisation.
nonisolated struct GenerationEngine3CanonicalArtworkInitialisationRecord: Sendable, Hashable, Codable {
    /// Source Identity preserved from admission / validation.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Lifecycle stage after Import initialisation (`admitted`).
    let lifecycleStage: GenerationEngine3LifecycleStage

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this initialisation.
    let runIdentity: GenerationEngine3RunIdentity

    /// Whether the model is ready for Scene Understanding to begin.
    ///
    /// Readiness means Import starting state is complete — not that observation
    /// facets have been populated.
    let readyForSceneUnderstanding: Bool

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        lifecycleStage: GenerationEngine3LifecycleStage,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        readyForSceneUnderstanding: Bool
    ) {
        self.sourceIdentity = sourceIdentity
        self.lifecycleStage = lifecycleStage
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.readyForSceneUnderstanding = readyForSceneUnderstanding
    }
}

/// Outcome of Canonical Artwork Model initialisation.
nonisolated enum GenerationEngine3InitialisationResult: Sendable, Hashable {
    /// Import-owned starting state confirmed; model ready for Scene Understanding.
    case initialised(GenerationEngine3CanonicalArtworkInitialisationRecord)

    /// Explicit rejection; fail-closed — no false readiness published.
    case rejected(GenerationEngine3ContractError)

    var isInitialised: Bool {
        if case .initialised = self { return true }
        return false
    }

    var record: GenerationEngine3CanonicalArtworkInitialisationRecord? {
        if case let .initialised(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
