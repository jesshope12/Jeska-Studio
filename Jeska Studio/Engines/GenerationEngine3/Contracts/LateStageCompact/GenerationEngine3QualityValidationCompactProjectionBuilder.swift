//
//  GenerationEngine3QualityValidationCompactProjectionBuilder.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic QV → Annotation compact authority
//  projection (E3.59 R5-T Phase 2). Read-only and Strategy-independent.
//

import Foundation

/// Pure, fail-closed projection of authoritative Quality Validation into the
/// immutable QV → Annotation compact authority surface.
nonisolated enum GenerationEngine3QualityValidationCompactProjectionBuilder {
    static func project(
        _ qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        expecting expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws -> GenerationEngine3QualityValidationBoundaryCompactAuthority {
        let domain = GenerationEngine3Domain.qualityValidation
        let context = qualityValidation.context
        let ordered = qualityValidation.orderedDecisions

        try GenerationEngine3LateStageCompactProjectionValidation.require(
            expectation.sourceDomain == .qualityValidation,
            domain: domain,
            kind: .ownershipViolation,
            "QV → Annotation compact projection received the wrong source domain."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.validateIdentity(
            artworkIdentity: context.artworkIdentity,
            runIdentity: context.runIdentity,
            sourceIdentity: context.sourceIdentity,
            configurationIdentity: context.configurationIdentity,
            expecting: expectation.identity,
            domain: domain
        )
        try validateLineage(
            context: context,
            paintabilityEvaluation: paintabilityEvaluation,
            expectation: expectation
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !qualityValidation.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "QV → Annotation compact projection requires non-empty Quality Validation."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            qualityValidation.validationState == .validationReady,
            domain: domain,
            "QV → Annotation compact projection requires validation-ready Quality Validation."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            qualityValidation.validationConfidence == .strong
                || qualityValidation.validationConfidence == .moderate,
            domain: domain,
            "QV → Annotation compact projection requires strong or moderate Quality Validation confidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            ordered.allSatisfy { $0.context == context },
            domain: domain,
            kind: .ownershipViolation,
            "QV → Annotation compact projection found a decision outside the authoritative product context."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.validateUniqueIdentifiers(
            ordered.map(\.identifier),
            domain: domain
        )

        let findings = ordered.filter {
            GenerationEngine3QualityValidationGroupKind.classifying($0) != nil
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !findings.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "QV → Annotation compact projection requires a classifiable Quality Validation finding."
        )
        guard let anchorDecision = findings.first else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .missingRequiredFacet,
                detail: "QV → Annotation compact projection could not select a finding-first anchor."
            )
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            ordered.filter { $0.identifier == anchorDecision.identifier }.count == 1,
            domain: domain,
            "QV → Annotation compact projection anchor is unresolved or ambiguous."
        )

        let upstreamIdentifier = anchorDecision.sourcePaintabilityEvaluationDecisionIdentifier
        if let upstreamIdentifier {
            try GenerationEngine3LateStageCompactProjectionValidation.require(
                paintabilityEvaluation.orderedDecisions.filter {
                    $0.identifier == upstreamIdentifier
                }.count == 1,
                domain: domain,
                "QV → Annotation compact projection anchor Paintability Evaluation source ID is unresolved or ambiguous."
            )
        }

        let reference = try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .qualityValidation(
                pass: context.validationPassIdentity,
                decision: anchorDecision.identifier
            ),
            ordinal: anchorDecision.ordinal,
            descriptor: anchorDecision.descriptor,
            upstreamSourceDecisionIdentifier: upstreamIdentifier.map {
                .paintabilityEvaluation($0)
            }
        )
        let strategy = try GenerationEngine3QualityValidationStrategyCompactAuthority(
            sourcePassIdentity: context.validationPassIdentity,
            identity: expectation.identity,
            passLineage: expectation.passLineage,
            confidence: qualityValidation.validationConfidence,
            state: qualityValidation.validationState,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: reference)
        )
        let integrity = try GenerationEngine3QualityValidationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: findings.map(\.identifier)
        )
        return try GenerationEngine3QualityValidationBoundaryCompactAuthority(
            strategy: strategy,
            integrityDecisionIdentifierSet: integrity
        )
    }

    private static func validateLineage(
        context: GenerationEngine3QualityValidationDecisionContext,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws {
        let domain = GenerationEngine3Domain.qualityValidation
        let lineage = expectation.passLineage
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            lineage.validationPassIdentity == context.validationPassIdentity
                && lineage.planningPassIdentity == nil
                && lineage.authoringPassIdentity == context.authoringPassIdentity
                && lineage.constructionPassIdentity == context.constructionPassIdentity
                && lineage.refinementPassIdentity == context.refinementPassIdentity
                && lineage.evaluationPassIdentity == context.evaluationPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "QV → Annotation compact projection pass lineage does not match Quality Validation."
        )
        let evaluationContext = paintabilityEvaluation.context
        try GenerationEngine3LateStageCompactProjectionValidation.validateIdentity(
            artworkIdentity: evaluationContext.artworkIdentity,
            runIdentity: evaluationContext.runIdentity,
            sourceIdentity: evaluationContext.sourceIdentity,
            configurationIdentity: evaluationContext.configurationIdentity,
            expecting: expectation.identity,
            domain: domain
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            evaluationContext.constructionPassIdentity == lineage.constructionPassIdentity
                && evaluationContext.refinementPassIdentity == lineage.refinementPassIdentity
                && evaluationContext.evaluationPassIdentity == lineage.evaluationPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "QV → Annotation retained Paintability Evaluation pass lineage does not match."
        )
    }
}
