//
//  GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic PE → QV compact authority projection
//  (E3.59 R5-T Phase 2). Read-only; does not adapt Strategy or mutate sources.
//

import Foundation

/// Pure, fail-closed projection of authoritative Paintability Evaluation into
/// the immutable PE → QV compact authority surface.
nonisolated enum GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder {
    static func project(
        _ paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        expecting expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws -> GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority {
        let domain = GenerationEngine3Domain.paintabilityEvaluation
        let context = paintabilityEvaluation.context
        let ordered = paintabilityEvaluation.orderedDecisions

        try GenerationEngine3LateStageCompactProjectionValidation.require(
            expectation.sourceDomain == .paintabilityEvaluation,
            domain: domain,
            kind: .ownershipViolation,
            "PE → QV compact projection received the wrong source domain."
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
            refinedGeometry: refinedGeometry,
            expectation: expectation
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !paintabilityEvaluation.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "PE → QV compact projection requires non-empty Paintability Evaluation."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            paintabilityEvaluation.evaluationState == .validationReady,
            domain: domain,
            "PE → QV compact projection requires validation-ready Paintability Evaluation."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            paintabilityEvaluation.evaluationConfidence == .strong
                || paintabilityEvaluation.evaluationConfidence == .moderate,
            domain: domain,
            "PE → QV compact projection requires strong or moderate Paintability Evaluation confidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            ordered.allSatisfy { $0.context == context },
            domain: domain,
            kind: .ownershipViolation,
            "PE → QV compact projection found a decision outside the authoritative product context."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.validateUniqueIdentifiers(
            ordered.map(\.identifier),
            domain: domain
        )

        let findings = ordered.filter {
            GenerationEngine3PaintabilityEvaluationGroupKind.classifying($0) != nil
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !findings.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "PE → QV compact projection requires a classifiable Paintability Evaluation finding."
        )
        guard let anchorDecision = findings.first else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .missingRequiredFacet,
                detail: "PE → QV compact projection could not select a finding-first anchor."
            )
        }

        let geometrySourceIdentifiers = findings.compactMap(
            \.sourceGeometryRefinementDecisionIdentifier
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !geometrySourceIdentifiers.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "PE → QV compact projection requires non-empty PE → RG source integrity."
        )
        var seenGeometryIdentifiers: Set<GenerationEngine3GeometryRefinementDecisionIdentifier> = []
        let uniqueGeometrySourceIdentifiers = geometrySourceIdentifiers.filter {
            seenGeometryIdentifiers.insert($0).inserted
        }
        let geometryIdentifiers = Set(refinedGeometry.orderedDecisions.map(\.identifier))
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            uniqueGeometrySourceIdentifiers.allSatisfy(geometryIdentifiers.contains),
            domain: domain,
            "PE → QV compact projection contains a Geometry Refinement source ID that does not resolve in retained Refined Geometry."
        )

        let reference = try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .paintabilityEvaluation(
                pass: context.evaluationPassIdentity,
                decision: anchorDecision.identifier
            ),
            ordinal: anchorDecision.ordinal,
            descriptor: anchorDecision.descriptor,
            upstreamSourceDecisionIdentifier:
                anchorDecision.sourceGeometryRefinementDecisionIdentifier.map {
                    .geometryRefinement($0)
                }
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            ordered.filter { $0.identifier == anchorDecision.identifier }.count == 1,
            domain: domain,
            "PE → QV compact projection anchor is unresolved or ambiguous."
        )

        let strategy = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: context.evaluationPassIdentity,
            identity: expectation.identity,
            passLineage: expectation.passLineage,
            confidence: paintabilityEvaluation.evaluationConfidence,
            state: paintabilityEvaluation.evaluationState,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: reference)
        )
        let integrity = try GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: findings.map(\.identifier)
        )
        let geometryIntegrity = try GenerationEngine3LateStageGeometrySourceIntegrity(
            orderedGeometryRefinementDecisionIdentifiers: uniqueGeometrySourceIdentifiers
        )

        return try GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority(
            strategy: strategy,
            hasClassifiablePaintabilityContent: true,
            geometrySourceIntegrity: geometryIntegrity,
            integrityDecisionIdentifierSet: integrity
        )
    }

    private static func validateLineage(
        context: GenerationEngine3PaintabilityEvaluationDecisionContext,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws {
        let domain = GenerationEngine3Domain.paintabilityEvaluation
        let lineage = expectation.passLineage
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            lineage.validationPassIdentity == nil && lineage.planningPassIdentity == nil,
            domain: domain,
            "PE → QV compact projection expectation carries downstream pass lineage."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            context.constructionPassIdentity == lineage.constructionPassIdentity
                && context.refinementPassIdentity == lineage.refinementPassIdentity
                && context.evaluationPassIdentity == lineage.evaluationPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "PE → QV compact projection pass lineage does not match Paintability Evaluation."
        )
        let geometryContext = refinedGeometry.context
        try GenerationEngine3LateStageCompactProjectionValidation.validateIdentity(
            artworkIdentity: geometryContext.artworkIdentity,
            runIdentity: geometryContext.runIdentity,
            sourceIdentity: geometryContext.sourceIdentity,
            configurationIdentity: geometryContext.configurationIdentity,
            expecting: expectation.identity,
            domain: domain
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            geometryContext.constructionPassIdentity == lineage.constructionPassIdentity
                && geometryContext.refinementPassIdentity == lineage.refinementPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "PE → QV compact projection retained Refined Geometry pass lineage does not match."
        )
    }
}
