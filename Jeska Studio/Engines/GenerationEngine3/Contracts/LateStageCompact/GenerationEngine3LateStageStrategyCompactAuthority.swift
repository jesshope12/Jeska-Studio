//
//  GenerationEngine3LateStageStrategyCompactAuthority.swift
//  Jeska Studio
//
//  Generation Engine 3 — late-stage Strategy compact authority surfaces
//  (E3.59 R5-T Phase 1). Immutable Strategy input contracts only. Not wired to
//  Strategy policies, projections, or runtime composition.
//

import Foundation

/// Immutable PE → QV Strategy compact authority.
///
/// Consumption projection for Quality Validation Strategy. Upstream Paintability
/// Evaluation Assembly remains authoritative. Does not copy PE decision collections.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority: Sendable, Hashable, Codable {
    static let sourceDomain: GenerationEngine3LateStageCompactSourceDomain = .paintabilityEvaluation

    let sourcePassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity
    let identity: GenerationEngine3LateStageCompactIdentityBinding
    let passLineage: GenerationEngine3LateStageCompactPassLineage
    let confidence: GenerationEngine3PaintabilityEvaluationConfidence
    let state: GenerationEngine3PaintabilityEvaluationState
    let nonEmpty: Bool
    let lineageAnchor: GenerationEngine3LateStageLineageAnchor

    /// Creates a PE Strategy compact authority.
    ///
    /// - Throws: when the lineage anchor is not a Paintability Evaluation reference,
    ///   or when pass lineage / source pass disagree.
    init(
        sourcePassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        identity: GenerationEngine3LateStageCompactIdentityBinding,
        passLineage: GenerationEngine3LateStageCompactPassLineage,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence,
        state: GenerationEngine3PaintabilityEvaluationState,
        nonEmpty: Bool,
        lineageAnchor: GenerationEngine3LateStageLineageAnchor
    ) throws {
        guard lineageAnchor.sourceDomain == .paintabilityEvaluation else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy compact authority requires a Paintability Evaluation lineage anchor."
            )
        }
        guard passLineage.evaluationPassIdentity == sourcePassIdentity else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Strategy compact authority source pass must match pass lineage evaluation pass."
            )
        }
        guard passLineage.validationPassIdentity == nil, passLineage.planningPassIdentity == nil else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy compact authority must not carry validation or planning passes."
            )
        }
        if case let .paintabilityEvaluation(pass, _) = lineageAnchor.identityKey {
            guard pass == sourcePassIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .paintabilityEvaluation,
                    kind: .ownershipViolation,
                    detail: "Paintability Evaluation Strategy compact authority lineage anchor pass must match source pass."
                )
            }
        }
        self.sourcePassIdentity = sourcePassIdentity
        self.identity = identity
        self.passLineage = passLineage
        self.confidence = confidence
        self.state = state
        self.nonEmpty = nonEmpty
        self.lineageAnchor = lineageAnchor
    }
}

/// Immutable QV → Annotation Strategy compact authority.
nonisolated struct GenerationEngine3QualityValidationStrategyCompactAuthority: Sendable, Hashable, Codable {
    static let sourceDomain: GenerationEngine3LateStageCompactSourceDomain = .qualityValidation

    let sourcePassIdentity: GenerationEngine3QualityValidationPassIdentity
    let identity: GenerationEngine3LateStageCompactIdentityBinding
    let passLineage: GenerationEngine3LateStageCompactPassLineage
    let confidence: GenerationEngine3QualityValidationConfidence
    let state: GenerationEngine3QualityValidationState
    let nonEmpty: Bool
    let lineageAnchor: GenerationEngine3LateStageLineageAnchor

    init(
        sourcePassIdentity: GenerationEngine3QualityValidationPassIdentity,
        identity: GenerationEngine3LateStageCompactIdentityBinding,
        passLineage: GenerationEngine3LateStageCompactPassLineage,
        confidence: GenerationEngine3QualityValidationConfidence,
        state: GenerationEngine3QualityValidationState,
        nonEmpty: Bool,
        lineageAnchor: GenerationEngine3LateStageLineageAnchor
    ) throws {
        guard lineageAnchor.sourceDomain == .qualityValidation else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy compact authority requires a Quality Validation lineage anchor."
            )
        }
        guard passLineage.validationPassIdentity == sourcePassIdentity else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy compact authority source pass must match pass lineage validation pass."
            )
        }
        guard passLineage.planningPassIdentity == nil else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy compact authority must not carry a planning pass."
            )
        }
        if case let .qualityValidation(pass, _) = lineageAnchor.identityKey {
            guard pass == sourcePassIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .ownershipViolation,
                    detail: "Quality Validation Strategy compact authority lineage anchor pass must match source pass."
                )
            }
        }
        self.sourcePassIdentity = sourcePassIdentity
        self.identity = identity
        self.passLineage = passLineage
        self.confidence = confidence
        self.state = state
        self.nonEmpty = nonEmpty
        self.lineageAnchor = lineageAnchor
    }
}

/// Immutable Annotation → Publication Strategy compact authority.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority: Sendable, Hashable, Codable {
    static let sourceDomain: GenerationEngine3LateStageCompactSourceDomain = .labelPlanning

    let sourcePassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    let identity: GenerationEngine3LateStageCompactIdentityBinding
    let passLineage: GenerationEngine3LateStageCompactPassLineage
    let confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
    let state: GenerationEngine3AnnotationAndLabelPlanningState
    let nonEmpty: Bool
    let lineageAnchor: GenerationEngine3LateStageLineageAnchor

    init(
        sourcePassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        identity: GenerationEngine3LateStageCompactIdentityBinding,
        passLineage: GenerationEngine3LateStageCompactPassLineage,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence,
        state: GenerationEngine3AnnotationAndLabelPlanningState,
        nonEmpty: Bool,
        lineageAnchor: GenerationEngine3LateStageLineageAnchor
    ) throws {
        guard lineageAnchor.sourceDomain == .labelPlanning else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy compact authority requires an Annotation & Label Planning lineage anchor."
            )
        }
        guard passLineage.planningPassIdentity == sourcePassIdentity else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy compact authority source pass must match pass lineage planning pass."
            )
        }
        guard passLineage.validationPassIdentity != nil else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy compact authority requires preserved Quality Validation pass lineage."
            )
        }
        if case let .labelPlanning(pass, _) = lineageAnchor.identityKey {
            guard pass == sourcePassIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .ownershipViolation,
                    detail: "Annotation & Label Planning Strategy compact authority lineage anchor pass must match source pass."
                )
            }
        }
        self.sourcePassIdentity = sourcePassIdentity
        self.identity = identity
        self.passLineage = passLineage
        self.confidence = confidence
        self.state = state
        self.nonEmpty = nonEmpty
        self.lineageAnchor = lineageAnchor
    }
}

/// Umbrella Strategy compact authority for the three late-stage hand-offs.
///
/// Discriminated by source domain. Not a competing Assembly authority.
nonisolated enum GenerationEngine3LateStageStrategyCompactAuthority: Sendable, Hashable, Codable {
    case paintabilityEvaluation(GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority)
    case qualityValidation(GenerationEngine3QualityValidationStrategyCompactAuthority)
    case annotationAndLabelPlanning(GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority)

    var sourceDomain: GenerationEngine3LateStageCompactSourceDomain {
        switch self {
        case .paintabilityEvaluation: return .paintabilityEvaluation
        case .qualityValidation: return .qualityValidation
        case .annotationAndLabelPlanning: return .labelPlanning
        }
    }

    var identity: GenerationEngine3LateStageCompactIdentityBinding {
        switch self {
        case let .paintabilityEvaluation(value): return value.identity
        case let .qualityValidation(value): return value.identity
        case let .annotationAndLabelPlanning(value): return value.identity
        }
    }

    var lineageAnchor: GenerationEngine3LateStageLineageAnchor {
        switch self {
        case let .paintabilityEvaluation(value): return value.lineageAnchor
        case let .qualityValidation(value): return value.lineageAnchor
        case let .annotationAndLabelPlanning(value): return value.lineageAnchor
        }
    }

    var nonEmpty: Bool {
        switch self {
        case let .paintabilityEvaluation(value): return value.nonEmpty
        case let .qualityValidation(value): return value.nonEmpty
        case let .annotationAndLabelPlanning(value): return value.nonEmpty
        }
    }
}
