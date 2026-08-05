//
//  GenerationEngine3RegionModelAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Region Model Assembly policy.
//
//  Declares how Region Construction Decision Collection records are organised
//  into one coherent Region Model. Does not create Region Construction
//  Decisions, write non-owned facets, refine geometry, or advance lifecycle.
//

import Foundation

/// Deterministic Region Model Assembly posture for Region Construction.
///
/// Same Region Construction Decision Collection, run binding, configuration,
/// and policy produce the same organised Region Model. Reads Region Model
/// Framework records only.
nonisolated struct GenerationEngine3RegionModelAssemblyPolicy: Sendable, Hashable, Codable {
    /// Region Model group kinds organised into groups, in deterministic assembly order.
    let includedGroups: [GenerationEngine3RegionModelGroupKind]

    /// Region Model group kinds that must contribute at least one decision.
    let requiredGroups: [GenerationEngine3RegionModelGroupKind]

    /// When true, the Region Construction Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy organising Construction Strategy, Primary, and Secondary Region Construction.
    static let `default` = GenerationEngine3RegionModelAssemblyPolicy(
        includedGroups: GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups,
        requiredGroups: GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedGroups: [GenerationEngine3RegionModelGroupKind],
        requiredGroups: [GenerationEngine3RegionModelGroupKind] = [],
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

    /// Evaluates whether Region Model assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3RegionConstructionDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedGroups.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Model assembly policy declares no groups to organise."
            )
        }

        let uniqueIncluded = Set(includedGroups)
        if uniqueIncluded.count != includedGroups.count {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Model assembly policy declares duplicate included groups."
            )
        }

        for required in requiredGroups {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Region Model assembly required group \(required.rawValue) is not included for organisation."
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
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Region Model assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Model assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Model assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Model assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .missingRequiredFacet,
                    detail: "Region Model assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .ownershipViolation,
                    detail: "Region Model assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Model assembly requires a non-empty Region Construction Decision Collection."
            )
        }

        for decision in collection.ordered {
            guard GenerationEngine3RegionModelGroupKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Region Model assembly could not classify Region Construction Decision descriptor lineage into a Region Model group."
                )
            }
        }

        for required in requiredGroups {
            let members = collection.ordered.filter {
                GenerationEngine3RegionModelGroupKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .regionConstruction,
                    kind: .contractUnmet,
                    detail: "Region Model assembly requires Region Construction Decisions in group \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic Region Model groups and a Region Model.
    ///
    /// Uses Region Model Framework records only. Does not create Region Construction Decisions.
    /// Empty included groups are omitted.
    func organise(
        collection: GenerationEngine3RegionConstructionDecisionCollection
    ) throws -> GenerationEngine3RegionModel {
        let groups = try GenerationEngine3RegionModel.organise(
            decisions: collection.ordered,
            includedGroups: includedGroups
        )

        let confidence = try Self.constructionConfidence(
            from: groups.flatMap(\.decisions)
        )
        let state = Self.constructionState(from: confidence)

        return try GenerationEngine3RegionModel(
            context: collection.context,
            groups: groups,
            constructionConfidence: confidence,
            constructionState: state
        )
    }

    // MARK: - Confidence / State

    /// Derives aggregate Region Construction Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty.
    static func constructionConfidence(
        from decisions: [GenerationEngine3RegionConstructionDecision]
    ) throws -> GenerationEngine3RegionConstructionConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Model assembly cannot derive Region Construction Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Derives Region Construction State from aggregate Region Construction Confidence.
    static func constructionState(
        from confidence: GenerationEngine3RegionConstructionConfidence
    ) -> GenerationEngine3RegionConstructionState {
        switch confidence {
        case .strong, .moderate:
            return .refinementReady
        case .weak:
            return .coherent
        case .ambiguous, .conflicting:
            return .incomplete
        }
    }

    /// Deterministic weakness order for Region Construction Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3RegionConstructionConfidence,
        _ rhs: GenerationEngine3RegionConstructionConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3RegionConstructionConfidence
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
