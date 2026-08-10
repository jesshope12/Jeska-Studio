//
//  GenerationEngine3LateStageCompactProjectionExpectation.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed compact projection admission expectations
//  (E3.59 R5-T Phase 2). Read-only identity and pass-lineage expectations only.
//

import Foundation

/// Required identity and pass-lineage binding for one compact projection.
///
/// The expectation is supplied by the admitted boundary context. Projection
/// builders reconcile it with the authoritative source product rather than
/// inventing missing provenance. PE requires this because its product context
/// intentionally does not carry the Artwork Authoring pass.
nonisolated struct GenerationEngine3LateStageCompactProjectionExpectation: Sendable, Hashable, Codable {
    let sourceDomain: GenerationEngine3LateStageCompactSourceDomain
    let identity: GenerationEngine3LateStageCompactIdentityBinding
    let passLineage: GenerationEngine3LateStageCompactPassLineage

    init(
        sourceDomain: GenerationEngine3LateStageCompactSourceDomain,
        identity: GenerationEngine3LateStageCompactIdentityBinding,
        passLineage: GenerationEngine3LateStageCompactPassLineage
    ) {
        self.sourceDomain = sourceDomain
        self.identity = identity
        self.passLineage = passLineage
    }
}

/// Shared fail-closed checks used by boundary-specific projection builders.
nonisolated enum GenerationEngine3LateStageCompactProjectionValidation {
    static func require(
        _ condition: @autoclosure () -> Bool,
        domain: GenerationEngine3Domain,
        kind: GenerationEngine3FailureKind = .contractUnmet,
        _ detail: String
    ) throws {
        guard condition() else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: kind,
                detail: detail
            )
        }
    }

    static func validateIdentity(
        artworkIdentity: GenerationEngine3ArtworkIdentity,
        runIdentity: GenerationEngine3RunIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        expecting expected: GenerationEngine3LateStageCompactIdentityBinding,
        domain: GenerationEngine3Domain
    ) throws {
        try require(
            artworkIdentity == expected.artworkIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Compact projection artwork identity does not match the admitted boundary expectation."
        )
        try require(
            runIdentity == expected.runIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Compact projection run identity does not match the admitted boundary expectation."
        )
        try require(
            sourceIdentity == expected.sourceIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Compact projection source identity does not match the admitted boundary expectation."
        )
        try require(
            configurationIdentity == expected.configurationIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Compact projection configuration identity does not match the admitted boundary expectation."
        )
    }

    /// Rejects duplicate source decision identities before constructing compact sets.
    static func validateUniqueIdentifiers<ID: Hashable>(
        _ identifiers: [ID],
        domain: GenerationEngine3Domain
    ) throws {
        try require(
            Set(identifiers).count == identifiers.count,
            domain: domain,
            "Compact projection source decision identity is duplicate or ambiguous."
        )
    }
}
