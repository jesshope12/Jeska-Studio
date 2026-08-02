//
//  GenerationEngine3ArtworkPlanAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Artwork Plan Assembly policy.
//
//  Declares how Planning Decision Collection records are organised into one
//  coherent Artwork Plan. Does not create Planning Decisions, write
//  non-owned facets, build regions, or advance lifecycle.
//

import Foundation

/// Deterministic Artwork Plan Assembly posture for Artwork Planning.
///
/// Same Planning Decision Collection, run binding, configuration, and policy
/// produce the same organised Artwork Plan. Reads Artwork Plan Framework
/// records only.
nonisolated struct GenerationEngine3ArtworkPlanAssemblyPolicy: Sendable, Hashable, Codable {
    /// Plan-group kinds organised into groups, in deterministic assembly order.
    let includedGroups: [GenerationEngine3ArtworkPlanGroupKind]

    /// Plan-group kinds that must contribute at least one decision.
    let requiredGroups: [GenerationEngine3ArtworkPlanGroupKind]

    /// When true, the Planning Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy organising Preservation, Simplification, Detail, and Region Density.
    static let `default` = GenerationEngine3ArtworkPlanAssemblyPolicy(
        includedGroups: GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups,
        requiredGroups: GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedGroups: [GenerationEngine3ArtworkPlanGroupKind],
        requiredGroups: [GenerationEngine3ArtworkPlanGroupKind] = [],
        requiresNonEmptyCollection: Bool = true,
        requiresAdmittedLifecycle: Bool = true,
        requiresMatchingSourceIdentity: Bool = true
    ) {
        self.includedGroups = includedGroups
        self.requiredGroups = requiredGroups
        self.requiresNonEmptyCollection = requiresNonEmptyCollection
        self.requiresAdmittedLifecycle = requiresAdmittedLifecycle
        self.requiresMatchingSourceIdentity = requiresMatchingSourceIdentity
    }

    /// Evaluates whether artwork-plan assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3PlanningDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedGroups.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork plan assembly policy declares no groups to organise."
            )
        }

        let uniqueIncluded = Set(includedGroups)
        if uniqueIncluded.count != includedGroups.count {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork plan assembly policy declares duplicate included groups."
            )
        }

        for required in requiredGroups {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Artwork plan assembly required group \(required.rawValue) is not included for organisation."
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
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Artwork plan assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Artwork plan assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Artwork plan assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .ownershipViolation,
                detail: "Artwork plan assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .missingRequiredFacet,
                    detail: "Artwork plan assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .ownershipViolation,
                    detail: "Artwork plan assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork plan assembly requires a non-empty Planning Decision Collection."
            )
        }

        for decision in collection.ordered {
            guard GenerationEngine3ArtworkPlanGroupKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Artwork plan assembly could not classify Planning Decision category \(decision.category.rawValue) into a plan group."
                )
            }
        }

        for required in requiredGroups {
            let members = collection.ordered.filter {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .artworkPlanning,
                    kind: .contractUnmet,
                    detail: "Artwork plan assembly requires Planning Decisions in group \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic plan groups and an Artwork Plan.
    ///
    /// Uses Artwork Plan Framework records only. Does not create Planning Decisions.
    /// Empty included groups are omitted.
    func organise(
        collection: GenerationEngine3PlanningDecisionCollection
    ) throws -> GenerationEngine3ArtworkPlan {
        let groups = try GenerationEngine3ArtworkPlan.organise(
            decisions: collection.ordered,
            includedGroups: includedGroups
        )

        let confidence = try Self.planningConfidence(
            from: groups.flatMap(\.decisions)
        )

        return try GenerationEngine3ArtworkPlan(
            context: collection.context,
            groups: groups,
            planningConfidence: confidence
        )
    }

    // MARK: - Confidence

    /// Derives aggregate Planning Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty.
    static func planningConfidence(
        from decisions: [GenerationEngine3PlanningDecision]
    ) throws -> GenerationEngine3PlanningConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork plan assembly cannot derive Planning Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Deterministic weakness order for Planning Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3PlanningConfidence,
        _ rhs: GenerationEngine3PlanningConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3PlanningConfidence
    ) -> Int {
        switch confidence {
        case .strong: return 0
        case .moderate: return 1
        case .weak: return 2
        case .ambiguous: return 3
        case .conflicting: return 4
        }
    }
}
