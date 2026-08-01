//
//  GenerationEngine3ColourObservation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Colour Observation record.
//
//  Descriptive colour facts only. Does not merge colours, reduce colours,
//  generate palettes, create Visual Evidence, or author paint numbers.
//

import Foundation

/// Colour observation kinds recorded by Scene Understanding.
///
/// Kind identity for colour facts only. All kinds are stored under the
/// Observation Framework category `.colour`. They are not Palette Design,
/// Structural Observation, Spatial Observation, or artistic conclusions.
nonisolated enum GenerationEngine3ColourObservationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed colour distribution organisation.
    case distribution

    /// Observed colour continuity cues.
    case continuity

    /// Observed colour transition character.
    case transition

    /// Observed colour neighbourhood relationships.
    case neighbourhood

    /// Observed colour relationships among masses.
    case relationship

    /// Observed colour consistency cues.
    case consistency

    /// Observed colour variation cues.
    case variation
}

/// One immutable colour observation.
///
/// Wraps an Observation Framework record that must be category `.colour`.
/// Answers only what colour facts were recorded — not palette commitment,
/// merge decisions, paint numbers, or artistic meaning.
nonisolated struct GenerationEngine3ColourObservation: Sendable, Hashable, Codable {
    /// Domain that owns colour observation recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Colour kind represented by this observation.
    let kind: GenerationEngine3ColourObservationKind

    /// Underlying Observation Framework record (category `.colour`).
    let observation: GenerationEngine3Observation

    /// Creates a colour observation over a framework observation.
    ///
    /// Fail-closed when the framework observation is not category `.colour`.
    init(
        kind: GenerationEngine3ColourObservationKind,
        observation: GenerationEngine3Observation
    ) throws {
        guard observation.category == .colour else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Colour observation requires Observation Framework category colour; found \(observation.category.rawValue)."
            )
        }

        self.kind = kind
        self.observation = observation
    }

    var identifier: GenerationEngine3ObservationIdentifier { observation.identifier }
    var confidence: GenerationEngine3ObservationConfidence { observation.confidence }
    var context: GenerationEngine3ObservationContext { observation.context }
    var ordinal: UInt64 { observation.ordinal }
    var descriptor: String { observation.descriptor }
}
