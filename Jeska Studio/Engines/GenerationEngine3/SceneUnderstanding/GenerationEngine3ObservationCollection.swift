//
//  GenerationEngine3ObservationCollection.swift
//  Jeska Studio
//
//  Generation Engine 3 — Observation Framework collection.
//
//  Append-only, deterministically ordered observations for one observation pass.
//  Does not perform analysis, create Visual Evidence, or mutate the Artwork Plan.
//

import Foundation

/// Append-only collection of observations for one observation pass.
///
/// Owned by Scene Understanding. Preserves deterministic ordering and rejects
/// cross-pass / duplicate-identity contamination. Does not inspect imagery or
/// populate Canonical Artwork Model facet content.
nonisolated struct GenerationEngine3ObservationCollection: Sendable, Hashable, Codable {
    /// Domain that owns observational recording.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Shared lineage context for every observation in this collection.
    let context: GenerationEngine3ObservationContext

    /// Observations in deterministic order (ordinal, then identifier).
    private(set) var observations: [GenerationEngine3Observation]

    /// Next ordinal to assign when recording through this collection.
    private var nextOrdinal: UInt64

    /// Creates an empty collection for the given observation-pass context.
    init(context: GenerationEngine3ObservationContext) {
        self.context = context
        self.observations = []
        self.nextOrdinal = 0
    }

    /// Creates a collection from existing observations sharing one context.
    ///
    /// Validates context ownership and identifier uniqueness. Stores observations
    /// in deterministic order.
    init(
        context: GenerationEngine3ObservationContext,
        observations: [GenerationEngine3Observation]
    ) throws {
        self.context = context
        self.observations = []
        self.nextOrdinal = 0

        for observation in observations {
            try append(observation)
        }
    }

    /// Number of recorded observations.
    var count: Int { observations.count }

    /// Whether the collection contains no observations.
    var isEmpty: Bool { observations.isEmpty }

    /// Observations in deterministic order.
    ///
    /// Alias of stored order — storage is kept sorted after every mutation.
    var ordered: [GenerationEngine3Observation] { observations }

    /// Returns the observation with the given identifier, if present.
    func observation(
        for identifier: GenerationEngine3ObservationIdentifier
    ) -> GenerationEngine3Observation? {
        observations.first { $0.identifier == identifier }
    }

    /// Whether an observation with the given identifier is present.
    func contains(identifier: GenerationEngine3ObservationIdentifier) -> Bool {
        observation(for: identifier) != nil
    }

    /// Observations filtered to a single category, in deterministic order.
    func observations(
        in category: GenerationEngine3ObservationCategory
    ) -> [GenerationEngine3Observation] {
        observations.filter { $0.category == category }
    }

    /// Appends an existing observation under collection ownership rules.
    ///
    /// Rejects mismatched context and duplicate identifiers. Re-sorts to
    /// preserve deterministic ordering. Does not invent observational content.
    mutating func append(_ observation: GenerationEngine3Observation) throws {
        guard observation.context == context else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Observation context does not match observation collection context."
            )
        }

        guard !contains(identifier: observation.identifier) else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Observation identifier already exists in the observation collection."
            )
        }

        observations.append(observation)
        observations.sort()

        if observation.ordinal >= nextOrdinal {
            nextOrdinal = observation.ordinal + 1
        }
    }

    /// Records a new observation with the next deterministic ordinal.
    ///
    /// Creates an immutable observation bound to this collection’s context.
    @discardableResult
    mutating func record(
        identifier: GenerationEngine3ObservationIdentifier,
        category: GenerationEngine3ObservationCategory,
        confidence: GenerationEngine3ObservationConfidence,
        descriptor: String
    ) throws -> GenerationEngine3Observation {
        let observation = GenerationEngine3Observation(
            identifier: identifier,
            category: category,
            confidence: confidence,
            context: context,
            ordinal: nextOrdinal,
            descriptor: descriptor
        )
        try append(observation)
        return observation
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case context
        case observations
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let context = try container.decode(GenerationEngine3ObservationContext.self, forKey: .context)
        let observations = try container.decode(
            [GenerationEngine3Observation].self,
            forKey: .observations
        )
        try self.init(context: context, observations: observations)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(context, forKey: .context)
        try container.encode(observations, forKey: .observations)
    }
}
