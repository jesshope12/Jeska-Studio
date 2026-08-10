//
//  GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic Annotation → Publication compact
//  authority projection (E3.59 R5-T Phase 2). Read-only and Strategy-independent.
//

import Foundation

/// Pure, fail-closed projection of authoritative Annotation & Label Planning
/// into the immutable Annotation → Publication compact authority surface.
nonisolated enum GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder {
    static func project(
        _ annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        expecting expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority {
        let domain = GenerationEngine3Domain.labelPlanning
        let context = annotationAndLabelPlanning.context
        let ordered = annotationAndLabelPlanning.orderedDecisions

        try GenerationEngine3LateStageCompactProjectionValidation.require(
            expectation.sourceDomain == .labelPlanning,
            domain: domain,
            kind: .ownershipViolation,
            "Annotation → Publication compact projection received the wrong source domain."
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
            qualityValidation: qualityValidation,
            expectation: expectation
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !annotationAndLabelPlanning.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires non-empty Annotation & Label Planning."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            annotationAndLabelPlanning.planningState == .planningReady,
            domain: domain,
            "Annotation → Publication compact projection requires planning-ready Annotation & Label Planning."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            annotationAndLabelPlanning.planningConfidence == .strong
                || annotationAndLabelPlanning.planningConfidence == .moderate,
            domain: domain,
            "Annotation → Publication compact projection requires strong or moderate planning confidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.validateUniqueIdentifiers(
            ordered.map(\.identifier),
            domain: domain
        )

        let planningLineageOK = ordered.allSatisfy { decision in
            guard decision.context == context,
                  let validationIdentifier =
                    decision.sourceQualityValidationDecisionIdentifier
            else {
                return false
            }
            return qualityValidation.orderedDecisions.filter {
                $0.identifier == validationIdentifier
            }.count == 1
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            planningLineageOK,
            domain: domain,
            kind: .ownershipViolation,
            "Annotation → Publication compact projection planning/QV decision lineage is missing, mismatched, unresolved, or ambiguous."
        )

        let allDescriptorsNonEmpty = ordered.allSatisfy {
            !$0.descriptor.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            allDescriptorsNonEmpty,
            domain: domain,
            "Annotation → Publication compact projection requires non-empty planning decision descriptors."
        )

        let findings = ordered.filter {
            GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying($0) != nil
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            !findings.isEmpty,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires a classifiable planning finding."
        )
        guard let anchorDecision = findings.first,
              let anchorValidationIdentifier =
                anchorDecision.sourceQualityValidationDecisionIdentifier
        else {
            throw GenerationEngine3ContractError(
                domain: domain,
                kind: .missingRequiredFacet,
                detail: "Annotation → Publication compact projection could not select a finding-first anchor with Quality Validation lineage."
            )
        }
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            ordered.filter { $0.identifier == anchorDecision.identifier }.count == 1,
            domain: domain,
            "Annotation → Publication compact projection anchor is unresolved or ambiguous."
        )

        let evidence = try makeEvidence(
            from: ordered,
            planningLineageOK: planningLineageOK,
            allDescriptorsNonEmpty: allDescriptorsNonEmpty
        )
        try validateRequiredEvidence(evidence)

        let reference = try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .labelPlanning(
                pass: context.planningPassIdentity,
                decision: anchorDecision.identifier
            ),
            ordinal: anchorDecision.ordinal,
            descriptor: anchorDecision.descriptor,
            upstreamSourceDecisionIdentifier: .qualityValidation(
                anchorValidationIdentifier
            )
        )
        let strategy =
            try GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority(
                sourcePassIdentity: context.planningPassIdentity,
                identity: expectation.identity,
                passLineage: expectation.passLineage,
                confidence: annotationAndLabelPlanning.planningConfidence,
                state: annotationAndLabelPlanning.planningState,
                nonEmpty: true,
                lineageAnchor: GenerationEngine3LateStageLineageAnchor(
                    reference: reference
                )
            )
        let integrity =
            try GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet(
                orderedDecisionIdentifiers: findings.map(\.identifier)
            )
        return try GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority(
            strategy: strategy,
            integrityDecisionIdentifierSet: integrity,
            evidence: evidence
        )
    }

    private static func makeEvidence(
        from ordered: [GenerationEngine3AnnotationAndLabelPlanningDecision],
        planningLineageOK: Bool,
        allDescriptorsNonEmpty: Bool
    ) throws -> GenerationEngine3AnnotationPublicationCompactEvidence {
        let hasAnnotationEvidence = ordered.contains {
            $0.category == .annotationEligibility
                || $0.category == .annotationAssociation
                || $0.category == .annotationOrdering
                || $0.category == .annotationPriority
        }
        let hasLabelAssociationPresence = ordered.contains {
            $0.category == .labelAssociation || $0.labelAssociation != nil
        }
        let hasLabelPlacementPresence = ordered.contains {
            $0.category == .labelPlacement || $0.labelPlacement != nil
        }
        let hasLabelEvidence = ordered.contains {
            $0.category == .labelEligibility
                || $0.category == .labelAssociation
                || $0.category == .labelPlacement
                || $0.category == .labelReadability
                || $0.category == .labelOrdering
                || $0.category == .labelPriority
                || $0.labelAssociation != nil
                || $0.labelPlacement != nil
        }
        return try GenerationEngine3AnnotationPublicationCompactEvidence(
            hasAnnotationEvidence: hasAnnotationEvidence,
            hasLabelAssociationPresence: hasLabelAssociationPresence,
            hasLabelPlacementPresence: hasLabelPlacementPresence,
            hasLabelEvidence: hasLabelEvidence,
            hasLabelAssociationOrPlacement:
                hasLabelAssociationPresence || hasLabelPlacementPresence,
            planningLineageOK: planningLineageOK,
            allDescriptorsNonEmpty: allDescriptorsNonEmpty,
            structurePresent: !ordered.isEmpty
        )
    }

    private static func validateRequiredEvidence(
        _ evidence: GenerationEngine3AnnotationPublicationCompactEvidence
    ) throws {
        let domain = GenerationEngine3Domain.labelPlanning
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            evidence.hasAnnotationEvidence,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires annotation evidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            evidence.hasLabelEvidence,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires label evidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            evidence.hasLabelAssociationOrPlacement,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires label association or placement evidence."
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            evidence.structurePresent,
            domain: domain,
            kind: .missingRequiredFacet,
            "Annotation → Publication compact projection requires planning structure."
        )
    }

    private static func validateLineage(
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        qualityValidation: GenerationEngine3QualityValidation,
        expectation: GenerationEngine3LateStageCompactProjectionExpectation
    ) throws {
        let domain = GenerationEngine3Domain.labelPlanning
        let lineage = expectation.passLineage
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            lineage.authoringPassIdentity == context.authoringPassIdentity
                && lineage.constructionPassIdentity
                    == context.constructionPassIdentity
                && lineage.refinementPassIdentity == context.refinementPassIdentity
                && lineage.evaluationPassIdentity == context.evaluationPassIdentity
                && lineage.validationPassIdentity == context.validationPassIdentity
                && lineage.planningPassIdentity == context.planningPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Annotation → Publication compact projection pass lineage does not match planning."
        )
        let validationContext = qualityValidation.context
        try GenerationEngine3LateStageCompactProjectionValidation.validateIdentity(
            artworkIdentity: validationContext.artworkIdentity,
            runIdentity: validationContext.runIdentity,
            sourceIdentity: validationContext.sourceIdentity,
            configurationIdentity: validationContext.configurationIdentity,
            expecting: expectation.identity,
            domain: domain
        )
        try GenerationEngine3LateStageCompactProjectionValidation.require(
            validationContext.authoringPassIdentity == lineage.authoringPassIdentity
                && validationContext.constructionPassIdentity
                    == lineage.constructionPassIdentity
                && validationContext.refinementPassIdentity
                    == lineage.refinementPassIdentity
                && validationContext.evaluationPassIdentity
                    == lineage.evaluationPassIdentity
                && validationContext.validationPassIdentity
                    == context.validationPassIdentity,
            domain: domain,
            kind: .ownershipViolation,
            "Annotation → Publication retained Quality Validation pass lineage does not match."
        )
    }
}
