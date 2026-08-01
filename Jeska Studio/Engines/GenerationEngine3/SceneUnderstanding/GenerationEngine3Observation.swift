//
//  GenerationEngine3Observation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework observation record.
//
//  Immutable representation of one deterministic observation.
//  Does not inspect pixels, create Visual Evidence, or author artwork.
//

import Foundation

/// One immutable Scene Understanding observation.
///
/// Represents how an observation is recorded: identity, category, confidence,
/// lineage context, deterministic ordinal, and an opaque descriptor token.
///
/// This type does not perform observation, Visual Analysis, or Artistic
/// Interpretation. Descriptor text is identity material for the observation
/// record — not Visual Evidence content and not an authorship decision.
nonisolated struct GenerationEngine3Observation: Sendable, Hashable, Codable, Comparable {
    /// Domain that owns observational recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Stable identity of this observation within its pass.
    let identifier: GenerationEngine3ObservationIdentifier

    /// Visual Evidence–aligned observational category.
    let category: GenerationEngine3ObservationCategory

    /// Explicit observational certainty for this record.
    let confidence: GenerationEngine3ObservationConfidence

    /// Lineage context shared with the owning observation pass.
    let context: GenerationEngine3ObservationContext

    /// Monotonic ordinal within the observation pass for deterministic ordering.
    let ordinal: UInt64

    /// Opaque descriptive token for this observation record.
    ///
    /// Stable caller-supplied material only. Not pixel data, not Visual Evidence
    /// structure, and not an artistic conclusion.
    let descriptor: String

    /// Creates an immutable observation record.
    init(
        identifier: GenerationEngine3ObservationIdentifier,
        category: GenerationEngine3ObservationCategory,
        confidence: GenerationEngine3ObservationConfidence,
        context: GenerationEngine3ObservationContext,
        ordinal: UInt64,
        descriptor: String
    ) {
        self.identifier = identifier
        self.category = category
        self.confidence = confidence
        self.context = context
        self.ordinal = ordinal
        self.descriptor = descriptor
    }

    /// Deterministic total order: ordinal ascending, then identifier ascending.
    static func < (
        lhs: GenerationEngine3Observation,
        rhs: GenerationEngine3Observation
    ) -> Bool {
        if lhs.ordinal != rhs.ordinal {
            return lhs.ordinal < rhs.ordinal
        }
        return lhs.identifier < rhs.identifier
    }
}
