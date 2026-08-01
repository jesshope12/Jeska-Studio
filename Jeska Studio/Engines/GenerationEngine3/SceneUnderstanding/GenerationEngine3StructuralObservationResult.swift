//
//  GenerationEngine3StructuralObservationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Observation outcome.
//
//  Records whether deterministic structural observations were recorded for an
//  admitted source. Does not carry Visual Evidence, artistic findings, or
//  region geometry.
//

import Foundation

/// Durable record of successful Structural Observation for one observation pass.
nonisolated struct GenerationEngine3StructuralObservationRecord: Sendable, Hashable, Codable {
    /// Observed Source Identity (unchanged from admission).
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass that owns the recorded structural observations.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this structural observation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Structural observations recorded in deterministic order.
    let structuralObservations: [GenerationEngine3StructuralObservation]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        structuralObservations: [GenerationEngine3StructuralObservation]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.structuralObservations = structuralObservations
    }

    /// Underlying Observation Framework records in deterministic order.
    var observations: [GenerationEngine3Observation] {
        structuralObservations.map(\.observation)
    }
}

/// Outcome of attempting Structural Observation for an admitted source.
nonisolated enum GenerationEngine3StructuralObservationResult: Sendable, Hashable {
    /// Structural observations recorded into the Observation Collection.
    case observed(GenerationEngine3StructuralObservationRecord)

    /// Explicit rejection; fail-closed — no structural observations recorded.
    case rejected(GenerationEngine3ContractError)

    var isObserved: Bool {
        if case .observed = self { return true }
        return false
    }

    var record: GenerationEngine3StructuralObservationRecord? {
        if case let .observed(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
