//
//  GenerationEngine3MultiScaleObservationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Multi-scale Observation outcome.
//
//  Records whether deterministic multi-scale observations were recorded for an
//  admitted source. Does not carry Visual Evidence, artistic findings, or
//  region geometry.
//

import Foundation

/// Durable record of successful Multi-scale Observation for one observation pass.
nonisolated struct GenerationEngine3MultiScaleObservationRecord: Sendable, Hashable, Codable {
    /// Observed Source Identity (unchanged from admission).
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass that owns the recorded multi-scale observations.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this multi-scale observation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Multi-scale observations recorded in deterministic order.
    let multiScaleObservations: [GenerationEngine3MultiScaleObservation]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        multiScaleObservations: [GenerationEngine3MultiScaleObservation]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.multiScaleObservations = multiScaleObservations
    }

    /// Underlying Observation Framework records in deterministic order.
    var observations: [GenerationEngine3Observation] {
        multiScaleObservations.map(\.observation)
    }
}

/// Outcome of attempting Multi-scale Observation for an admitted source.
nonisolated enum GenerationEngine3MultiScaleObservationResult: Sendable, Hashable {
    /// Multi-scale observations recorded into the Observation Collection.
    case observed(GenerationEngine3MultiScaleObservationRecord)

    /// Explicit rejection; fail-closed — no multi-scale observations recorded.
    case rejected(GenerationEngine3ContractError)

    var isObserved: Bool {
        if case .observed = self { return true }
        return false
    }

    var record: GenerationEngine3MultiScaleObservationRecord? {
        if case let .observed(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
