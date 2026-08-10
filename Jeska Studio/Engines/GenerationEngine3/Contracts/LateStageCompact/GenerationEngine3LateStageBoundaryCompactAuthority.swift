//
//  GenerationEngine3LateStageBoundaryCompactAuthority.swift
//  Jeska Studio
//
//  Generation Engine 3 — late-stage boundary compact authority supersets
//  (E3.59 R5-T Phase 1). Strategy compact + boundary evidence / integrity.
//  Does not project from Assemblies or adapt Strategy.
//

import Foundation

/// Immutable PE → QV boundary compact authority.
///
/// Extends Strategy compact with classifiability, PE→RG integrity IDs, and
/// finding-family integrity IDs. Upstream PE Assembly remains authoritative.
nonisolated struct GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority: Sendable, Hashable, Codable {
    let strategy: GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority
    let hasClassifiablePaintabilityContent: Bool
    let geometrySourceIntegrity: GenerationEngine3LateStageGeometrySourceIntegrity
    let integrityDecisionIdentifierSet: GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet

    /// Creates a PE → QV boundary compact authority.
    ///
    /// - Throws: when the lineage anchor is absent from the integrity ID set.
    init(
        strategy: GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority,
        hasClassifiablePaintabilityContent: Bool,
        geometrySourceIntegrity: GenerationEngine3LateStageGeometrySourceIntegrity,
        integrityDecisionIdentifierSet: GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet
    ) throws {
        guard case let .paintabilityEvaluation(_, decision) = strategy.lineageAnchor.identityKey else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "PE → QV boundary compact authority requires a Paintability Evaluation lineage anchor."
            )
        }
        guard integrityDecisionIdentifierSet.contains(decision) else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "PE → QV boundary compact authority lineage anchor must belong to the integrity decision identifier set."
            )
        }
        self.strategy = strategy
        self.hasClassifiablePaintabilityContent = hasClassifiablePaintabilityContent
        self.geometrySourceIntegrity = geometrySourceIntegrity
        self.integrityDecisionIdentifierSet = integrityDecisionIdentifierSet
    }
}

/// Immutable QV → Annotation boundary compact authority.
nonisolated struct GenerationEngine3QualityValidationBoundaryCompactAuthority: Sendable, Hashable, Codable {
    let strategy: GenerationEngine3QualityValidationStrategyCompactAuthority
    let integrityDecisionIdentifierSet: GenerationEngine3QualityValidationCompactIntegrityIdentifierSet

    init(
        strategy: GenerationEngine3QualityValidationStrategyCompactAuthority,
        integrityDecisionIdentifierSet: GenerationEngine3QualityValidationCompactIntegrityIdentifierSet
    ) throws {
        guard case let .qualityValidation(_, decision) = strategy.lineageAnchor.identityKey else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "QV → Annotation boundary compact authority requires a Quality Validation lineage anchor."
            )
        }
        guard integrityDecisionIdentifierSet.contains(decision) else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "QV → Annotation boundary compact authority lineage anchor must belong to the integrity decision identifier set."
            )
        }
        self.strategy = strategy
        self.integrityDecisionIdentifierSet = integrityDecisionIdentifierSet
    }
}

/// Immutable Annotation → Publication boundary compact authority.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority: Sendable, Hashable, Codable {
    let strategy: GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority
    let integrityDecisionIdentifierSet: GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet
    let evidence: GenerationEngine3AnnotationPublicationCompactEvidence

    init(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority,
        integrityDecisionIdentifierSet: GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet,
        evidence: GenerationEngine3AnnotationPublicationCompactEvidence
    ) throws {
        guard case let .labelPlanning(_, decision) = strategy.lineageAnchor.identityKey else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation → Publication boundary compact authority requires an Annotation & Label Planning lineage anchor."
            )
        }
        guard integrityDecisionIdentifierSet.contains(decision) else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation → Publication boundary compact authority lineage anchor must belong to the integrity decision identifier set."
            )
        }
        self.strategy = strategy
        self.integrityDecisionIdentifierSet = integrityDecisionIdentifierSet
        self.evidence = evidence
    }
}

/// Umbrella boundary compact authority for the three late-stage hand-offs.
nonisolated enum GenerationEngine3LateStageBoundaryCompactAuthority: Sendable, Hashable, Codable {
    case paintabilityEvaluation(GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority)
    case qualityValidation(GenerationEngine3QualityValidationBoundaryCompactAuthority)
    case annotationAndLabelPlanning(GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority)

    var sourceDomain: GenerationEngine3LateStageCompactSourceDomain {
        switch self {
        case .paintabilityEvaluation: return .paintabilityEvaluation
        case .qualityValidation: return .qualityValidation
        case .annotationAndLabelPlanning: return .labelPlanning
        }
    }

    var strategyCompactAuthority: GenerationEngine3LateStageStrategyCompactAuthority {
        switch self {
        case let .paintabilityEvaluation(value):
            return .paintabilityEvaluation(value.strategy)
        case let .qualityValidation(value):
            return .qualityValidation(value.strategy)
        case let .annotationAndLabelPlanning(value):
            return .annotationAndLabelPlanning(value.strategy)
        }
    }
}
