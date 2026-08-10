//
//  GenerationEngine3LateStageSourceDecisionReference.swift
//  Jeska Studio
//
//  Generation Engine 3 — late-stage compact authority source decision reference
//  (E3.59 R5-T Phase 1). Opaque identity + minting metadata only. Does not copy
//  upstream decision bodies, select anchors, or project from Assemblies.
//

import Foundation

/// Late-stage domains permitted as compact authority sources.
///
/// Mirrors `GenerationEngine3Domain` cases used by PE → QV, QV → Annotation,
/// and Annotation → Publication compact hand-offs. Does not introduce a parallel
/// domain taxonomy.
nonisolated enum GenerationEngine3LateStageCompactSourceDomain: String, Sendable, Hashable, Codable, CaseIterable {
    case paintabilityEvaluation
    case qualityValidation
    case labelPlanning

    /// Canonical Engine 3 domain for this compact source.
    var domain: GenerationEngine3Domain {
        switch self {
        case .paintabilityEvaluation: return .paintabilityEvaluation
        case .qualityValidation: return .qualityValidation
        case .labelPlanning: return .labelPlanning
        }
    }

    /// Creates a late-stage compact source domain from a canonical domain.
    ///
    /// Returns `nil` when the domain is outside the late-stage compact contract.
    init?(domain: GenerationEngine3Domain) {
        switch domain {
        case .paintabilityEvaluation: self = .paintabilityEvaluation
        case .qualityValidation: self = .qualityValidation
        case .labelPlanning: self = .labelPlanning
        default: return nil
        }
    }
}

/// Pass + decision identity that uniquely identifies one authoritative upstream decision.
///
/// Uniqueness is `(sourceDomain, sourcePassIdentity, sourceDecisionIdentifier)`.
/// Ambiguous cross-domain mixing is rejected at construction of enclosing references.
nonisolated enum GenerationEngine3LateStageSourceDecisionIdentityKey: Sendable, Hashable, Codable {
    case paintabilityEvaluation(
        pass: GenerationEngine3PaintabilityEvaluationPassIdentity,
        decision: GenerationEngine3PaintabilityEvaluationDecisionIdentifier
    )
    case qualityValidation(
        pass: GenerationEngine3QualityValidationPassIdentity,
        decision: GenerationEngine3QualityValidationDecisionIdentifier
    )
    case labelPlanning(
        pass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        decision: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier
    )

    var sourceDomain: GenerationEngine3LateStageCompactSourceDomain {
        switch self {
        case .paintabilityEvaluation: return .paintabilityEvaluation
        case .qualityValidation: return .qualityValidation
        case .labelPlanning: return .labelPlanning
        }
    }
}

/// Optional upstream source decision identifier carried for lineage minting.
///
/// Opaque ID only — does not embed upstream decision bodies.
nonisolated enum GenerationEngine3LateStageUpstreamSourceDecisionIdentifier: Sendable, Hashable, Codable {
    case geometryRefinement(GenerationEngine3GeometryRefinementDecisionIdentifier)
    case paintabilityEvaluation(GenerationEngine3PaintabilityEvaluationDecisionIdentifier)
    case qualityValidation(GenerationEngine3QualityValidationDecisionIdentifier)
}

/// Immutable reference to exactly one authoritative upstream decision.
///
/// Carries minting metadata (`ordinal`, `descriptor`) required by approved Strategy
/// proposal construction. Does not store a full decision body or collection.
nonisolated struct GenerationEngine3LateStageSourceDecisionReference: Sendable, Hashable, Codable {
    /// Domain + pass + decision identity key.
    let identityKey: GenerationEngine3LateStageSourceDecisionIdentityKey

    /// Upstream decision ordinal copied for deterministic proposal minting.
    let ordinal: UInt64

    /// Upstream decision descriptor copied for deterministic proposal minting.
    let descriptor: String

    /// Optional further-upstream source decision ID (for example planning → QV).
    let upstreamSourceDecisionIdentifier: GenerationEngine3LateStageUpstreamSourceDecisionIdentifier?

    /// Source domain of the referenced authoritative decision.
    var sourceDomain: GenerationEngine3LateStageCompactSourceDomain {
        identityKey.sourceDomain
    }

    /// Creates a source decision reference.
    ///
    /// - Throws: `GenerationEngine3ContractError` when the descriptor is empty after trim.
    init(
        identityKey: GenerationEngine3LateStageSourceDecisionIdentityKey,
        ordinal: UInt64,
        descriptor: String,
        upstreamSourceDecisionIdentifier: GenerationEngine3LateStageUpstreamSourceDecisionIdentifier? = nil
    ) throws {
        let trimmed = descriptor.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw GenerationEngine3ContractError(
                domain: identityKey.sourceDomain.domain,
                kind: .contractUnmet,
                detail: "Late-stage source decision reference requires a non-empty descriptor for deterministic minting."
            )
        }
        self.identityKey = identityKey
        self.ordinal = ordinal
        self.descriptor = trimmed
        self.upstreamSourceDecisionIdentifier = upstreamSourceDecisionIdentifier
    }

    /// Whether two references identify the same authoritative upstream decision.
    ///
    /// Compares only domain + pass + decision identity. Minting metadata may differ
    /// only if projection policy is inconsistent; callers should treat metadata as
    /// deterministic companions of the same identity key.
    func identifiesSameSource(as other: GenerationEngine3LateStageSourceDecisionReference) -> Bool {
        identityKey == other.identityKey
    }
}

/// Immutable finding-first lineage anchor representation (selection result only).
///
/// Phase 1 does not implement finding-first selection. Callers supply the already
/// selected anchor reference. The reference must identify a finding-family decision
/// under the approved R5-S rule; semantic enforcement belongs to Phase 2 projection.
nonisolated struct GenerationEngine3LateStageLineageAnchor: Sendable, Hashable, Codable {
    /// Selected lineage anchor as a source decision reference.
    let reference: GenerationEngine3LateStageSourceDecisionReference

    /// Creates a lineage anchor from an existing source decision reference.
    init(reference: GenerationEngine3LateStageSourceDecisionReference) {
        self.reference = reference
    }

    var sourceDomain: GenerationEngine3LateStageCompactSourceDomain {
        reference.sourceDomain
    }

    var identityKey: GenerationEngine3LateStageSourceDecisionIdentityKey {
        reference.identityKey
    }

    var ordinal: UInt64 { reference.ordinal }
    var descriptor: String { reference.descriptor }
    var upstreamSourceDecisionIdentifier: GenerationEngine3LateStageUpstreamSourceDecisionIdentifier? {
        reference.upstreamSourceDecisionIdentifier
    }
}
