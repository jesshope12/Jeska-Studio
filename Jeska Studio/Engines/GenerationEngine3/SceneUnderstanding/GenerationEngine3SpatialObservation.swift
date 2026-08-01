//
//  GenerationEngine3SpatialObservation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Spatial Observation record.
//
//  Descriptive spatial facts only. Does not infer importance, detect focal
//  points, classify subjects, create Visual Evidence, or author regions.
//

import Foundation

/// Spatial observation kinds recorded by Scene Understanding.
///
/// Kind identity for spatial facts only. All kinds are stored under the
/// Observation Framework category `.spatial`. They are not saliency judgements,
/// subject classification, Structural Observation, or authored geometry.
nonisolated enum GenerationEngine3SpatialObservationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed relative position among parts.
    case relativePosition

    /// Observed distance relationships among parts.
    case distance

    /// Observed orientation cues.
    case orientation

    /// Observed alignment cues.
    case alignment

    /// Observed spatial distribution organisation.
    case distribution

    /// Observed spatial density cues.
    case density

    /// Observed spatial neighbourhood relationships.
    case neighbourhood

    /// Observed spatial continuity cues.
    case continuity

    /// Observed spatial separation cues.
    case separation
}

/// One immutable spatial observation.
///
/// Wraps an Observation Framework record that must be category `.spatial`.
/// Answers only where things are and how they are arranged — not importance,
/// subject identity, detail budgets, or artistic meaning.
nonisolated struct GenerationEngine3SpatialObservation: Sendable, Hashable, Codable {
    /// Domain that owns spatial observation recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Spatial kind represented by this observation.
    let kind: GenerationEngine3SpatialObservationKind

    /// Underlying Observation Framework record (category `.spatial`).
    let observation: GenerationEngine3Observation

    /// Creates a spatial observation over a framework observation.
    ///
    /// Fail-closed when the framework observation is not category `.spatial`.
    init(
        kind: GenerationEngine3SpatialObservationKind,
        observation: GenerationEngine3Observation
    ) throws {
        guard observation.category == .spatial else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Spatial observation requires Observation Framework category spatial; found \(observation.category.rawValue)."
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
