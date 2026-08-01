//
//  GenerationEngine3MultiScaleObservation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Multi-scale Observation record.
//
//  Descriptive multi-scale facts only. Does not infer artistic importance,
//  identify subjects, decide simplification, create Visual Evidence, or
//  author regions.
//

import Foundation

/// Multi-scale observation kinds recorded by Scene Understanding.
///
/// Kind identity for multi-scale facts only. All kinds are stored under the
/// Observation Framework category `.scale`. They are not importance judgements,
/// subject classification, simplification decisions, or authored geometry.
nonisolated enum GenerationEngine3MultiScaleObservationKind: String, Sendable, Hashable, Codable, CaseIterable {
    /// Observed local versus global structure relationships.
    case localVersusGlobalStructure

    /// Observed fine versus coarse detail relationships.
    case fineVersusCoarseDetail

    /// Observed continuity cues across scales.
    case crossScaleContinuity

    /// Observed discontinuity cues across scales.
    case crossScaleDiscontinuity

    /// Observed pattern repetition across scales.
    case patternRepetition

    /// Observed large-form relationships.
    case largeFormRelationship

    /// Observed small-feature relationships.
    case smallFeatureRelationship

    /// Observed scale-dependent organisation.
    case scaleDependentOrganisation
}

/// One immutable multi-scale observation.
///
/// Wraps an Observation Framework record that must be category `.scale`.
/// Answers only what structural and visual relationships exist across
/// different scales — not importance, subjects, simplification, or artistic
/// meaning.
nonisolated struct GenerationEngine3MultiScaleObservation: Sendable, Hashable, Codable {
    /// Domain that owns multi-scale observation recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Multi-scale kind represented by this observation.
    let kind: GenerationEngine3MultiScaleObservationKind

    /// Underlying Observation Framework record (category `.scale`).
    let observation: GenerationEngine3Observation

    /// Creates a multi-scale observation over a framework observation.
    ///
    /// Fail-closed when the framework observation is not category `.scale`.
    init(
        kind: GenerationEngine3MultiScaleObservationKind,
        observation: GenerationEngine3Observation
    ) throws {
        guard observation.category == .scale else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Multi-scale observation requires Observation Framework category scale; found \(observation.category.rawValue)."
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
