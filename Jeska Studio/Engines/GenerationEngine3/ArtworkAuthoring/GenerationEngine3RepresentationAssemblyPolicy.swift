//
//  GenerationEngine3RepresentationAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Representation Assembly policy.
//
//  Declares how Authoring Decision Collection records are organised into one
//  coherent Artwork Representation. Does not create Authoring Decisions, write
//  non-owned facets, build regions, or advance lifecycle.
//

import Foundation

/// Deterministic Representation Assembly posture for Artwork Authoring.
///
/// Same Authoring Decision Collection, run binding, configuration, and policy
/// produce the same organised Artwork Representation. Reads Artwork
/// Representation Framework records only.
nonisolated struct GenerationEngine3RepresentationAssemblyPolicy: Sendable, Hashable, Codable {
    /// Representation-group kinds organised into groups, in deterministic assembly order.
    let includedGroups: [GenerationEngine3ArtworkRepresentationGroupKind]

    /// Representation-group kinds that must contribute at least one decision.
    let requiredGroups: [GenerationEngine3ArtworkRepresentationGroupKind]

    /// When true, the Authoring Decision Collection must contain decisions.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Default policy organising Authoring Strategy, Structural Authoring, and Detail Authoring.
    static let `default` = GenerationEngine3RepresentationAssemblyPolicy(
        includedGroups: GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups,
        requiredGroups: GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedGroups: [GenerationEngine3ArtworkRepresentationGroupKind],
        requiredGroups: [GenerationEngine3ArtworkRepresentationGroupKind] = [],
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

    /// Evaluates whether representation assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3AuthoringDecisionCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedGroups.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Representation assembly policy declares no groups to organise."
            )
        }

        let uniqueIncluded = Set(includedGroups)
        if uniqueIncluded.count != includedGroups.count {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Representation assembly policy declares duplicate included groups."
            )
        }

        for required in requiredGroups {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Representation assembly required group \(required.rawValue) is not included for organisation."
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
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Representation assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Representation assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Representation assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Representation assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .missingRequiredFacet,
                    detail: "Representation assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .ownershipViolation,
                    detail: "Representation assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Representation assembly requires a non-empty Authoring Decision Collection."
            )
        }

        for decision in collection.ordered {
            guard GenerationEngine3ArtworkRepresentationGroupKind.classifying(decision) != nil else {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Representation assembly could not classify Authoring Decision descriptor lineage into a representation group."
                )
            }
        }

        for required in requiredGroups {
            let members = collection.ordered.filter {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .artworkAuthoring,
                    kind: .contractUnmet,
                    detail: "Representation assembly requires Authoring Decisions in group \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic representation groups and an Artwork Representation.
    ///
    /// Uses Artwork Representation Framework records only. Does not create Authoring Decisions.
    /// Empty included groups are omitted.
    func organise(
        collection: GenerationEngine3AuthoringDecisionCollection
    ) throws -> GenerationEngine3ArtworkRepresentation {
        let groups = try GenerationEngine3ArtworkRepresentation.organise(
            decisions: collection.ordered,
            includedGroups: includedGroups
        )

        let confidence = try Self.authoringConfidence(
            from: groups.flatMap(\.decisions)
        )
        let state = Self.authoringState(from: confidence)

        return try GenerationEngine3ArtworkRepresentation(
            context: collection.context,
            groups: groups,
            authoringConfidence: confidence,
            authoringState: state
        )
    }

    // MARK: - Confidence / State

    /// Derives aggregate Authoring Confidence as the weakest decision confidence.
    ///
    /// Fail-closed when decisions are empty.
    static func authoringConfidence(
        from decisions: [GenerationEngine3AuthoringDecision]
    ) throws -> GenerationEngine3AuthoringConfidence {
        guard !decisions.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Representation assembly cannot derive Authoring Confidence from an empty decision set."
            )
        }

        return decisions.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Derives Authoring State from aggregate Authoring Confidence.
    static func authoringState(
        from confidence: GenerationEngine3AuthoringConfidence
    ) -> GenerationEngine3AuthoringState {
        switch confidence {
        case .strong, .moderate:
            return .constructionReady
        case .weak:
            return .coherent
        case .ambiguous, .conflicting:
            return .incomplete
        }
    }

    /// Deterministic weakness order for Authoring Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3AuthoringConfidence,
        _ rhs: GenerationEngine3AuthoringConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3AuthoringConfidence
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
