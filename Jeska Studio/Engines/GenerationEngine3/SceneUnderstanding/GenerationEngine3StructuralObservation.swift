//
//  GenerationEngine3StructuralObservation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Observation record.
//
//  Descriptive structural facts only. Does not classify subjects, evaluate
//  artistic importance, create Visual Evidence, or author regions.
//

import Foundation

/// Structural observation kinds recorded by Scene Understanding.
///
/// Kind identity for structural facts only. All kinds are stored under the
/// Observation Framework category `.structural`. They are not Boundary Evidence,
/// Colour Observation, Spatial Observation, or authored geometry.
nonisolated enum GenerationEngine3StructuralObservationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed boundary structure (descriptive; not authored Boundary nodes).
    case boundary

    /// Observed contour structure.
    case contour

    /// Observed connected structure / mass continuity at a structural level.
    case connectedStructure

    /// Observed shape continuity cues.
    case shapeContinuity

    /// Observed structural discontinuity / separation cues.
    case structuralDiscontinuity

    /// Observed topological relationship cues among structural parts.
    case topologicalRelationship
}

/// One immutable structural observation.
///
/// Wraps an Observation Framework record that must be category `.structural`.
/// Answers only what structural facts were recorded — not importance, regions,
/// simplification, or artistic meaning.
nonisolated struct GenerationEngine3StructuralObservation: Sendable, Hashable, Codable {
    /// Domain that owns structural observation recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Structural kind represented by this observation.
    let kind: GenerationEngine3StructuralObservationKind

    /// Underlying Observation Framework record (category `.structural`).
    let observation: GenerationEngine3Observation

    /// Creates a structural observation over a framework observation.
    ///
    /// Fail-closed when the framework observation is not category `.structural`.
    init(
        kind: GenerationEngine3StructuralObservationKind,
        observation: GenerationEngine3Observation
    ) throws {
        guard observation.category == .structural else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation requires Observation Framework category structural; found \(observation.category.rawValue)."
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
