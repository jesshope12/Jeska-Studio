//
//  GenerationEngine3SpatialObservationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Observation outcome.
//
//  Records whether deterministic spatial observations were recorded for an
//  admitted source. Does not carry Visual Evidence, artistic findings, or
//  region geometry.
//

import Foundation

/// Durable record of successful Spatial Observation for one observation pass.
nonisolated struct GenerationEngine3SpatialObservationRecord: Sendable, Hashable, Codable {
    /// Observed Source Identity (unchanged from admission).
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass that owns the recorded spatial observations.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this spatial observation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Spatial observations recorded in deterministic order.
    let spatialObservations: [GenerationEngine3SpatialObservation]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        spatialObservations: [GenerationEngine3SpatialObservation]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.spatialObservations = spatialObservations
    }

    /// Underlying Observation Framework records in deterministic order.
    var observations: [GenerationEngine3Observation] {
        spatialObservations.map(\.observation)
    }
}

/// Outcome of attempting Spatial Observation for an admitted source.
nonisolated enum GenerationEngine3SpatialObservationResult: Sendable, Hashable {
    /// Spatial observations recorded into the Observation Collection.
    case observed(GenerationEngine3SpatialObservationRecord)

    /// Explicit rejection; fail-closed — no spatial observations recorded.
    case rejected(GenerationEngine3ContractError)

    var isObserved: Bool {
        if case .observed = self { return true }
        return false
    }

    var record: GenerationEngine3SpatialObservationRecord? {
        if case let .observed(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
