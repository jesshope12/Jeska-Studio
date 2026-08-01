//
//  GenerationEngine3ColourObservationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Observation outcome.
//
//  Records whether deterministic colour observations were recorded for an
//  admitted source. Does not carry Visual Evidence, palettes, or paint numbers.
//

import Foundation

/// Durable record of successful Colour Observation for one observation pass.
nonisolated struct GenerationEngine3ColourObservationRecord: Sendable, Hashable, Codable {
    /// Observed Source Identity (unchanged from admission).
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass that owns the recorded colour observations.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this colour observation pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Colour observations recorded in deterministic order.
    let colourObservations: [GenerationEngine3ColourObservation]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        colourObservations: [GenerationEngine3ColourObservation]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.colourObservations = colourObservations
    }

    /// Underlying Observation Framework records in deterministic order.
    var observations: [GenerationEngine3Observation] {
        colourObservations.map(\.observation)
    }
}

/// Outcome of attempting Colour Observation for an admitted source.
nonisolated enum GenerationEngine3ColourObservationResult: Sendable, Hashable {
    /// Colour observations recorded into the Observation Collection.
    case observed(GenerationEngine3ColourObservationRecord)

    /// Explicit rejection; fail-closed — no colour observations recorded.
    case rejected(GenerationEngine3ContractError)

    var isObserved: Bool {
        if case .observed = self { return true }
        return false
    }

    var record: GenerationEngine3ColourObservationRecord? {
        if case let .observed(record) = self { return record }
        return nil
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(error) = self { return error }
        return nil
    }
}
