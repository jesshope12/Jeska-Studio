//
//  GenerationEngine3InitialisationPolicy.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model initialisation policy.
//
//  Declares Import starting-state posture after successful Source Validation.
//  Does not decode imagery, populate observation facets, or generate artwork.
//

import Foundation

/// Deterministic posture for Canonical Artwork Model initialisation.
///
/// Import architecture completes at lifecycle stage `admitted`. This policy
/// does not advance into Scene Understanding or later stages.
nonisolated struct GenerationEngine3InitialisationPolicy: Sendable, Hashable, Codable {
    /// Lifecycle stage Import must leave the model in.
    ///
    /// Architecture: Import completes at `admitted`. No later stage is defined
    /// for Import-owned lifecycle progression.
    let targetLifecycleStage: GenerationEngine3LifecycleStage

    /// When true, Source Identity facet must be (or become) `current`.
    let requiresSourceIdentityFacetCurrent: Bool

    /// When true, all non–Source-Identity facets must remain `absent`.
    let requiresDownstreamFacetsAbsent: Bool

    /// When true, validation record identity must match the run binding.
    let requiresValidationIdentityMatch: Bool

    /// Default Import initialisation posture.
    static let `default` = GenerationEngine3InitialisationPolicy(
        targetLifecycleStage: .admitted,
        requiresSourceIdentityFacetCurrent: true,
        requiresDownstreamFacetsAbsent: true,
        requiresValidationIdentityMatch: true
    )

    init(
        targetLifecycleStage: GenerationEngine3LifecycleStage = .admitted,
        requiresSourceIdentityFacetCurrent: Bool = true,
        requiresDownstreamFacetsAbsent: Bool = true,
        requiresValidationIdentityMatch: Bool = true
    ) {
        self.targetLifecycleStage = targetLifecycleStage
        self.requiresSourceIdentityFacetCurrent = requiresSourceIdentityFacetCurrent
        self.requiresDownstreamFacetsAbsent = requiresDownstreamFacetsAbsent
        self.requiresValidationIdentityMatch = requiresValidationIdentityMatch
    }

    /// Facet slots that must remain absent after Import initialisation.
    static var downstreamFacetSlots: [GenerationEngine3FacetSlot] {
        GenerationEngine3FacetSlot.allCases.filter { $0 != .sourceIdentity }
    }

    /// Evaluates whether `run` may be initialised from `validation`.
    ///
    /// Read-only precondition check. Does not mutate the run or model.
    func evaluatePreconditions(
        validation: GenerationEngine3SourceValidationRecord,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        guard run.runIdentity == validation.runIdentity else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .ownershipViolation,
                detail: "Validation record run identity does not match Generation Run identity."
            )
        }

        guard run.configuration.identity == validation.configurationIdentity else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Validation record configuration identity does not match Generation Run configuration."
            )
        }

        guard run.lifecycleStage == targetLifecycleStage else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Canonical Artwork initialisation requires lifecycle stage \(targetLifecycleStage.rawValue); found \(run.lifecycleStage.rawValue)."
            )
        }

        guard run.canonicalArtwork.lifecycleStage == targetLifecycleStage else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Canonical Artwork Model lifecycle must be \(targetLifecycleStage.rawValue) before initialisation completes."
            )
        }

        guard run.canonicalArtwork.isOwnedBy(runIdentity: run.runIdentity) else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .ownershipViolation,
                detail: "Canonical Artwork Model is not owned by the Generation Run."
            )
        }

        guard let boundIdentity = run.provenance.sourceIdentity else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .missingRequiredFacet,
                detail: "Canonical Artwork initialisation requires bound Source Identity on the Generation Run."
            )
        }

        if requiresValidationIdentityMatch, boundIdentity != validation.sourceIdentity {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Validation Source Identity does not match Generation Run provenance Source Identity."
            )
        }

        guard run.canonicalArtwork.identity.hasSourceIdentity else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .missingRequiredFacet,
                detail: "Canonical Artwork Model is missing Source Identity."
            )
        }

        if let modelIdentity = run.canonicalArtwork.identity.sourceIdentity,
           modelIdentity != boundIdentity {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Canonical Artwork Model Source Identity does not match run provenance."
            )
        }

        guard let linkage = run.canonicalArtwork.provenanceLinkage else {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Canonical Artwork Model is missing provenance linkage."
            )
        }

        if linkage.sourceIdentity != boundIdentity {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Provenance linkage does not match bound Source Identity."
            )
        }

        if requiresSourceIdentityFacetCurrent {
            let presence = run.canonicalArtwork.facetPresence(for: .sourceIdentity)
            switch presence {
            case .current, .absent, .provisional:
                break
            case .supersededWithinRun, .invalidatedByReentry:
                return GenerationEngine3ContractError(
                    domain: .import,
                    kind: .illegalMutation,
                    detail: "Source Identity facet presence \(presence.rawValue) cannot be initialised by Import."
                )
            }
        }

        if requiresDownstreamFacetsAbsent {
            for slot in Self.downstreamFacetSlots {
                let presence = run.canonicalArtwork.facetPresence(for: slot)
                if presence != .absent {
                    return GenerationEngine3ContractError(
                        domain: .import,
                        kind: .ownershipViolation,
                        detail: "Import initialisation requires facet \(slot.rawValue) to be absent; found \(presence.rawValue)."
                    )
                }
            }
        }

        // Import architecture does not define progression beyond admitted.
        if targetLifecycleStage != .admitted {
            return GenerationEngine3ContractError(
                domain: .import,
                kind: .illegalMutation,
                detail: "Import initialisation may only target lifecycle stage admitted."
            )
        }

        return nil
    }
}
