//
//  GenerationEngine3Error.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed error contract.
//

import Foundation

/// Architectural categories for Generation Engine 3 fail-closed outcomes.
nonisolated enum GenerationEngine3FailureKind: String, Sendable, Hashable, CaseIterable {
    /// Source material was not admitted.
    case admissionRejected

    /// Required upstream facet or meaning is absent.
    case missingRequiredFacet

    /// A write or claim violated domain ownership.
    case ownershipViolation

    /// A subsystem could not meet its contract.
    case contractUnmet

    /// Publication readiness was not established.
    case notPublicationReady

    /// A Canonical Artwork Model lifecycle or facet mutation violated policy.
    case illegalMutation
}

/// Fail-closed error surface for Generation Engine 3.
///
/// Errors explain why authorship cannot lawfully progress or publish.
/// They are not a channel for inventing missing authored meaning.
nonisolated protocol GenerationEngine3Error: Error, Sendable {
    /// Domain that detected or owns the failure.
    var domain: GenerationEngine3Domain { get }

    /// Architectural failure category.
    var kind: GenerationEngine3FailureKind { get }

    /// Engineering/diagnostic detail — not Canonical Artwork Model truth.
    var detail: String { get }
}

/// Concrete contract-level failure usable by infrastructure before domain engines exist.
nonisolated struct GenerationEngine3ContractError: GenerationEngine3Error, Hashable {
    let domain: GenerationEngine3Domain
    let kind: GenerationEngine3FailureKind
    let detail: String

    init(
        domain: GenerationEngine3Domain,
        kind: GenerationEngine3FailureKind,
        detail: String
    ) {
        self.domain = domain
        self.kind = kind
        self.detail = detail
    }
}
