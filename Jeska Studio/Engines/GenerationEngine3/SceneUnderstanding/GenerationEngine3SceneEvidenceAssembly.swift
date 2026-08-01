//
//  GenerationEngine3SceneEvidenceAssembly.swift
//  Jeska Studio
//
//  Generation Engine 3 — Scene Evidence Assembly record.
//
//  Organised observation groups ready for Visual Analysis. Does not interpret
//  observations, assign artistic meaning, create Visual Evidence, or author
//  regions.
//

import Foundation

/// One deterministic group of related observations within Scene Evidence.
///
/// Groups share a single Observation Framework category. Contents remain
/// descriptive Observation Framework records — not Visual Evidence.
nonisolated struct GenerationEngine3SceneEvidenceGroup: Sendable, Hashable, Codable {
    /// Observation Framework category shared by every member.
    let category: GenerationEngine3ObservationCategory

    /// Group members in deterministic collection order.
    let observations: [GenerationEngine3Observation]

    /// Creates a scene-evidence group.
    ///
    /// Fail-closed when any observation does not match `category`.
    init(
        category: GenerationEngine3ObservationCategory,
        observations: [GenerationEngine3Observation]
    ) throws {
        for observation in observations {
            guard observation.category == category else {
                throw GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Scene evidence group category \(category.rawValue) does not match observation category \(observation.category.rawValue)."
                )
            }
        }

        self.category = category
        self.observations = observations
    }

    /// Number of observations in this group.
    var count: Int { observations.count }

    /// Whether this group contains no observations.
    var isEmpty: Bool { observations.isEmpty }
}

/// Organised Scene Evidence assembled from an Observation Collection.
///
/// Answers only how observations are organised for later Visual Analysis.
/// Does not interpret meaning, assign importance, create Visual Evidence, or
/// advance lifecycle.
nonisolated struct GenerationEngine3SceneEvidenceAssembly: Sendable, Hashable, Codable {
    /// Domain that owns scene-evidence organisation.
    static let owningDomain: GenerationEngine3Domain = .sceneUnderstanding

    /// Admitted Source Identity described by the assembled observations.
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Observation pass that owns the source Observation Collection.
    let observationPassIdentity: GenerationEngine3ObservationPassIdentity

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this assembly pass.
    let runIdentity: GenerationEngine3RunIdentity

    /// Shared lineage context preserved from the Observation Collection.
    let context: GenerationEngine3ObservationContext

    /// Category groups in deterministic policy order.
    let groups: [GenerationEngine3SceneEvidenceGroup]

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        context: GenerationEngine3ObservationContext,
        groups: [GenerationEngine3SceneEvidenceGroup]
    ) {
        self.sourceIdentity = sourceIdentity
        self.observationPassIdentity = observationPassIdentity
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
        self.context = context
        self.groups = groups
    }

    /// Categories present in the assembly, in group order.
    var categories: [GenerationEngine3ObservationCategory] {
        groups.map(\.category)
    }

    /// All assembled observations flattened in group order, preserving
    /// within-group deterministic ordering.
    var orderedObservations: [GenerationEngine3Observation] {
        groups.flatMap(\.observations)
    }

    /// Total number of assembled observations.
    var observationCount: Int {
        orderedObservations.count
    }

    /// Number of non-empty category groups.
    var groupCount: Int {
        groups.count
    }
}
