//
//  GenerationEngine3ArtisticIntentAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Artistic Intent Assembly policy.
//
//  Declares how Artistic Findings Framework records are organised into one
//  coherent Artistic Intent. Does not create findings, write Artwork Plans,
//  build regions, or advance lifecycle.
//

import Foundation

/// Deterministic Artistic Intent Assembly posture for Artistic Interpretation.
///
/// Same Artistic Finding Collection, run binding, configuration, and policy
/// produce the same organised intent. Reads Artistic Findings Framework
/// records only.
nonisolated struct GenerationEngine3ArtisticIntentAssemblyPolicy: Sendable, Hashable, Codable {
    /// Intent-group kinds organised into groups, in deterministic assembly order.
    let includedGroups: [GenerationEngine3ArtisticIntentGroupKind]

    /// Intent-group kinds that must contribute at least one finding.
    let requiredGroups: [GenerationEngine3ArtisticIntentGroupKind]

    /// When true, the Artistic Finding Collection must contain findings.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Intent groups produced by the implemented interpreters.
    static let artisticInterpretationDomainGroups: [GenerationEngine3ArtisticIntentGroupKind] = [
        .structural,
        .colour,
        .spatial,
    ]

    /// Default policy organising Structural, Colour, and Spatial findings.
    static let `default` = GenerationEngine3ArtisticIntentAssemblyPolicy(
        includedGroups: artisticInterpretationDomainGroups,
        requiredGroups: artisticInterpretationDomainGroups,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedGroups: [GenerationEngine3ArtisticIntentGroupKind],
        requiredGroups: [GenerationEngine3ArtisticIntentGroupKind] = [],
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

    /// Evaluates whether artistic-intent assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3ArtisticFindingCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedGroups.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic intent assembly policy declares no groups to organise."
            )
        }

        let uniqueIncluded = Set(includedGroups)
        if uniqueIncluded.count != includedGroups.count {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic intent assembly policy declares duplicate included groups."
            )
        }

        for required in requiredGroups {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Artistic intent assembly required group \(required.rawValue) is not included for organisation."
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
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Artistic intent assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic intent assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic intent assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic intent assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .missingRequiredFacet,
                    detail: "Artistic intent assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .ownershipViolation,
                    detail: "Artistic intent assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic intent assembly requires a non-empty Artistic Finding Collection."
            )
        }

        // Unknown lineage fails closed. Findings outside included groups are
        // omitted during organisation (same posture as Visual Evidence Assembly).
        for finding in collection.ordered {
            guard GenerationEngine3ArtisticIntentGroupKind.classifying(finding) != nil else {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Artistic intent assembly could not recover an intent-group kind from finding descriptor."
                )
            }
        }

        for required in requiredGroups {
            let members = collection.ordered.filter {
                GenerationEngine3ArtisticIntentGroupKind.classifying($0) == required
            }
            if members.isEmpty {
                return GenerationEngine3ContractError(
                    domain: .artisticInterpretation,
                    kind: .contractUnmet,
                    detail: "Artistic intent assembly requires Artistic Findings in group \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic intent groups and Artistic Intent.
    ///
    /// Uses Artistic Findings Framework records only. Does not create findings.
    /// Empty included groups are omitted.
    func organise(
        collection: GenerationEngine3ArtisticFindingCollection
    ) throws -> GenerationEngine3ArtisticIntent {
        var groups: [GenerationEngine3ArtisticFindingGroup] = []

        for kind in includedGroups {
            let members = collection.ordered.filter {
                GenerationEngine3ArtisticIntentGroupKind.classifying($0) == kind
            }
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3ArtisticFindingGroup(
                kind: kind,
                findings: members
            )
            groups.append(group)
        }

        let confidence = try Self.interpretationConfidence(
            from: groups.flatMap(\.findings)
        )

        return GenerationEngine3ArtisticIntent(
            context: collection.context,
            groups: groups,
            interpretationConfidence: confidence
        )
    }

    // MARK: - Confidence

    /// Derives aggregate Interpretation Confidence as the weakest finding confidence.
    ///
    /// Fail-closed when findings are empty.
    static func interpretationConfidence(
        from findings: [GenerationEngine3ArtisticFinding]
    ) throws -> GenerationEngine3ArtisticFindingConfidence {
        guard !findings.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic intent assembly cannot derive Interpretation Confidence from an empty finding set."
            )
        }

        return findings.map(\.confidence).min(by: confidenceIsWeaker) ?? .conflicting
    }

    /// Deterministic weakness order for Interpretation Confidence aggregation.
    private static func confidenceIsWeaker(
        _ lhs: GenerationEngine3ArtisticFindingConfidence,
        _ rhs: GenerationEngine3ArtisticFindingConfidence
    ) -> Bool {
        confidenceRank(lhs) > confidenceRank(rhs)
    }

    private static func confidenceRank(
        _ confidence: GenerationEngine3ArtisticFindingConfidence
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
