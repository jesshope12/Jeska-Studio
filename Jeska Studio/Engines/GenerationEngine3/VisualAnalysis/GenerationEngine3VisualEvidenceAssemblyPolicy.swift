//
//  GenerationEngine3VisualEvidenceAssemblyPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Visual Evidence Assembly policy.
//
//  Declares how Visual Evidence Framework records are organised into one
//  coherent package. Does not create Visual Evidence, interpret meaning, or
//  create Artistic Findings.
//

import Foundation

/// Deterministic Visual Evidence Assembly posture for Visual Analysis.
///
/// Same Visual Evidence Collection, run binding, configuration, and policy
/// produce the same organised groups. Reads Visual Evidence Framework records
/// only.
nonisolated struct GenerationEngine3VisualEvidenceAssemblyPolicy: Sendable, Hashable, Codable {
    /// Categories organised into groups, in deterministic assembly order.
    let includedCategories: [GenerationEngine3VisualEvidenceCategory]

    /// Categories that must contribute at least one evidence item.
    let requiredCategories: [GenerationEngine3VisualEvidenceCategory]

    /// When true, the Visual Evidence Collection must contain evidence.
    let requiresNonEmptyCollection: Bool

    /// When true, the Generation Run must be lifecycle `.admitted` or later.
    let requiresAdmittedLifecycle: Bool

    /// When true, collection Source Identity must match run / CAM provenance.
    let requiresMatchingSourceIdentity: Bool

    /// Categories produced by the implemented Visual Evidence analysers.
    static let visualEvidenceDomainCategories: [GenerationEngine3VisualEvidenceCategory] = [
        .structural,
        .colour,
        .spatial,
        .integrity,
    ]

    /// Default policy organising the four Visual Evidence analyser categories.
    static let `default` = GenerationEngine3VisualEvidenceAssemblyPolicy(
        includedCategories: visualEvidenceDomainCategories,
        requiredCategories: visualEvidenceDomainCategories,
        requiresNonEmptyCollection: true,
        requiresAdmittedLifecycle: true,
        requiresMatchingSourceIdentity: true
    )

    init(
        includedCategories: [GenerationEngine3VisualEvidenceCategory],
        requiredCategories: [GenerationEngine3VisualEvidenceCategory] = [],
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

    /// Evaluates whether visual-evidence assembly may proceed.
    ///
    /// Returns a contract error when fail-closed preconditions are unmet.
    /// Does not mutate the run, collection, or Canonical Artwork Model.
    func evaluateEligibility(
        collection: GenerationEngine3VisualEvidenceCollection,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        if includedCategories.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual evidence assembly policy declares no categories to organise."
            )
        }

        let uniqueIncluded = Set(includedCategories)
        if uniqueIncluded.count != includedCategories.count {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual evidence assembly policy declares duplicate included categories."
            )
        }

        for required in requiredCategories {
            guard uniqueIncluded.contains(required) else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Visual evidence assembly required category \(required.rawValue) is not included for organisation."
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
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Visual evidence assembly requires an admitted Generation Run; found lifecycle \(stage.rawValue)."
                )
            }
        }

        let context = collection.context

        guard context.runIdentity == run.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual evidence assembly context run identity does not match Generation Run identity."
            )
        }

        guard context.configurationIdentity == run.configuration.identity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual evidence assembly context configuration identity does not match Generation Run configuration."
            )
        }

        guard context.artworkIdentity == run.provenance.artworkIdentity else {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual evidence assembly context artwork identity does not match Generation Run provenance."
            )
        }

        if requiresMatchingSourceIdentity {
            guard let runSource = run.provenance.sourceIdentity,
                  let modelSource = run.canonicalArtwork.identity.sourceIdentity
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .missingRequiredFacet,
                    detail: "Visual evidence assembly requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
                )
            }

            guard context.sourceIdentity == runSource,
                  context.sourceIdentity == modelSource
            else {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .ownershipViolation,
                    detail: "Visual evidence assembly Source Identity does not match run or Canonical Artwork Model."
                )
            }
        }

        if requiresNonEmptyCollection, collection.isEmpty {
            return GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual evidence assembly requires a non-empty Visual Evidence Collection."
            )
        }

        for required in requiredCategories {
            if collection.evidence(in: required).isEmpty {
                return GenerationEngine3ContractError(
                    domain: .visualAnalysis,
                    kind: .contractUnmet,
                    detail: "Visual evidence assembly requires Visual Evidence in category \(required.rawValue)."
                )
            }
        }

        return nil
    }

    /// Organises `collection` into deterministic category groups.
    ///
    /// Uses Visual Evidence Framework records only. Does not create or interpret
    /// evidence. Empty included categories are omitted.
    func organise(
        collection: GenerationEngine3VisualEvidenceCollection
    ) throws -> [GenerationEngine3VisualEvidenceGroup] {
        var groups: [GenerationEngine3VisualEvidenceGroup] = []

        for category in includedCategories {
            let members = collection.evidence(in: category)
            guard !members.isEmpty else { continue }
            let group = try GenerationEngine3VisualEvidenceGroup(
                category: category,
                evidence: members
            )
            groups.append(group)
        }

        return groups
    }
}
