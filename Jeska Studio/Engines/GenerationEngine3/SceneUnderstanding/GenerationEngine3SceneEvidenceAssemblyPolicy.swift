//
//  GenerationEngine3SceneEvidenceAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Scene Evidence Assembly policy.
//
//  Declares how Observation Framework records are organised into Scene Evidence
//  groups. Does not interpret observations, create Visual Evidence, or perform
//  Visual Analysis.
//

import Foundation

/// Deterministic Scene Evidence Assembly posture for Scene Understanding.
///
/// Same Observation Collection, run binding, configuration, and policy produce
/// the same organised groups. Reads Observation Framework records only.
nonisolated struct GenerationEngine3SceneEvidenceAssemblyPolicy: Sendable, Hashable, Codable {
    /// Categories organised into groups, in deterministic assembly order.
    let includedCategories: [GenerationEngine3ObservationCategory]

    /// Categories that must contribute at least one observation.
    let requiredCategories: [GenerationEngine3ObservationCategory]

    /// When true, the Observation Collection must contain observations.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Categories produced by the four implemented observation domains.
    static let observationDomainCategories: [GenerationEngine3ObservationCategory] = [
        .structural,
        .colour,
        .spatial,
        .scale,
    ]

    /// Default policy organising the four observation-domain categories.
    static let `default` = GenerationEngine3SceneEvidenceAssemblyPolicy(
        includedCategories: observationDomainCategories,
        requiredCategories: observationDomainCategories,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedCategories: [GenerationEngine3ObservationCategory],
        requiredCategories: [GenerationEngine3ObservationCategory] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.includedCategories = includedCategories
        self.requiredCategories = requiredCategories
        self.requiresNonEmptyCollection = requiresNonEmptyCollection
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether scene-evidence assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3ObservationCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedCategories.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene evidence assembly policy declares no categories to organise."
            )
        }

        let uniqueIncluded = Set(includedCategories)
        if uniqueIncluded.count != includedCategories.count {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene evidence assembly policy declares duplicate included categories."
            )
        }

        for required in requiredCategories {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Scene evidence assembly required category \(required.rawValue) is not included for organisation."
                )
            }
        }

        if requiresAdmittedLifecycle {
            let stage = run.lifecycleStage
            let ordered = GenerationEngine3LifecycleTransitionPolicy.orderedStages
            guard
                let admittedIndex = ordered.firstIndex(of: .admitted),
                let stageIndex = ordered.firstIndex(of: stage),
                stageIndex >= admittedIndex
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .missingRequiredFacet,
                    detail: "Scene evidence assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Scene evidence assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Scene evidence assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Scene evidence assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .missingRequiredFacet,
                    detail: "Scene evidence assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .ownershipViolation,
                    detail: "Scene evidence assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene evidence assembly requires a non-empty Observation Collection."
            )
        }

        for required in requiredCategories {
            if collection.observations(in: required).isEmpty {
                return GenerationEngine3ContractError(
                    domain: .sceneUnderstanding,
                    kind: .contractUnmet,
                    detail: "Scene evidence assembly requires observations in category \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic category groups.
    ///
    /// Uses Observation Framework records only. Does not interpret observations
    /// or create Visual Evidence. Empty included categories are omitted.
    func organise(
        collection: GenerationEngine3ObservationCollection
    ) throws -> [GenerationEngine3SceneEvidenceGroup] {
        var groups: [GenerationEngine3SceneEvidenceGroup] = []

        for category in includedCategories {
            let members = collection.observations(in: category)
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3SceneEvidenceGroup(
                category: category,
                observations: members
            )
            groups.append(group)
        }

        return groups
    }
}
