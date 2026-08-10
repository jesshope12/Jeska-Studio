//
//  GenerationEngine3PublicationStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Strategy subsystem entrypoint.
//
//  Transforms admitted Annotation & Label Planning and completed-generation
//  authorities into deterministic Publication Strategy Decisions. Reads
//  Annotation & Label Planning, Quality Validation, Paintability Evaluation,
//  Refined Geometry, Region Model, Artwork Representation, and Canonical
//  Artwork Model identity only.
//
//  Does not perform Primary / Secondary Publication, Assembly, Export,
//  rendering, write non-owned facets, advance lifecycle, or publish
//  publicationReady.
//

import Foundation

/// Publication Strategy service.
///
/// Answers only: may Publication execute, and in what deterministic order
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PublicationStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .publication

    /// Projects retained authoritative planning, then delegates to compact consumption.
    @discardableResult
    static func strategise(
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PublicationStrategyPolicy = .default,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PublicationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PublicationStrategyResult {
        let compactAuthority: GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority?
        let compactProjectionError: GenerationEngine3ContractError?
        do {
            compactAuthority =
                try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                    annotationAndLabelPlanning,
                    qualityValidation: qualityValidation,
                    expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                        sourceDomain: .labelPlanning,
                        identity: GenerationEngine3LateStageCompactIdentityBinding(
                            artworkIdentity: annotationAndLabelPlanning.context.artworkIdentity,
                            runIdentity: annotationAndLabelPlanning.context.runIdentity,
                            sourceIdentity: annotationAndLabelPlanning.context.sourceIdentity,
                            configurationIdentity: annotationAndLabelPlanning.context.configurationIdentity
                        ),
                        passLineage: GenerationEngine3LateStageCompactPassLineage(
                            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
                            constructionPassIdentity: regionModel.context.constructionPassIdentity,
                            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
                            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
                            validationPassIdentity: qualityValidation.context.validationPassIdentity,
                            planningPassIdentity: annotationAndLabelPlanning.context.planningPassIdentity
                        )
                    )
                )
            compactProjectionError = nil
        } catch {
            compactAuthority = nil
            let cause = error as? GenerationEngine3ContractError
            compactProjectionError = GenerationEngine3ContractError(
                domain: .publication,
                kind: cause?.kind ?? .contractUnmet,
                detail: "Publication Strategy Annotation compact projection failed closed: \(cause?.detail ?? error.localizedDescription)"
            )
        }
        return try strategise(
            compactAuthority: compactAuthority,
            compactProjectionError: compactProjectionError,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: policy,
            publicationPassIdentity: publicationPassIdentity,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    /// Strategises publication decisions from admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Publication Strategy Decisions into the collection
    /// - preserves Annotation & Label Planning lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial publication strategy decisions from this attempt
    /// - does not mutate facets outside Publication ownership
    /// - does not write Publication product, publicationReady, Export, or CAM content
    @discardableResult
    static func strategise(
        compactAuthority: GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority?,
        compactProjectionError: GenerationEngine3ContractError? = nil,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PublicationStrategyPolicy = .default,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PublicationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PublicationStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .publication,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.publicationPassIdentity == publicationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Decision collection pass identity does not match Publication Strategy pass identity."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let eligibilityError = policy.evaluateEligibility(
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            publicationContext: decisionCollection.context,
            against: run
        ) {
            try recordRejection(
                eligibilityError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(eligibilityError)
        }

        guard let compactAuthority else {
            let error = compactProjectionError ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .missingRequiredFacet,
                detail: "Publication Strategy requires Annotation compact authority; full Annotation collection fallback is prohibited."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let compactError = validateCompactAuthority(
            compactAuthority,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            publicationContext: decisionCollection.context,
            against: run
        ) {
            try recordRejection(
                compactError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(compactError)
        }

        let proposals: [GenerationEngine3PublicationStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: compactAuthority)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy proposal generation failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance
        let annotationAndLabelPlanningBefore = annotationAndLabelPlanning
        let qualityValidationBefore = qualityValidation
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3PublicationStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceAnnotationAndLabelPlanningDecisionIdentifier:
                        proposal.sourceAnnotationAndLabelPlanningDecisionIdentifier,
                    sourceQualityValidationDecisionIdentifier:
                        proposal.sourceQualityValidationDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3PublicationStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Publication Strategy must not mutate
        // model identity, lifecycle, facets, provenance, or upstream authorities.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              annotationAndLabelPlanning == annotationAndLabelPlanningBefore,
              qualityValidation == qualityValidationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .illegalMutation,
                detail: "Publication Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or admitted upstream authorities."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        decisionCollection = workingCollection

        let strategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: compactAuthority.strategy.identity.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: qualityValidation.context.validationPassIdentity,
            planningPassIdentity: compactAuthority.strategy.sourcePassIdentity,
            publicationPassIdentity: publicationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: compactAuthority.strategy.confidence,
            planningState: compactAuthority.strategy.state,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Publication Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "publicationStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "planningConfidence": compactAuthority.strategy.confidence.rawValue,
                "planningState": compactAuthority.strategy.state.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .strategised(strategy)
    }

    // MARK: - Private

    private static func validateCompactAuthority(
        _ authority: GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        publicationContext: GenerationEngine3PublicationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let strategy = authority.strategy
        let identity = strategy.identity
        let sourceContext = annotationAndLabelPlanning.context
        let lineage = strategy.passLineage
        let evidence = authority.evidence

        guard identity.artworkIdentity == run.provenance.artworkIdentity,
              identity.runIdentity == run.runIdentity,
              identity.configurationIdentity == run.configuration.identity,
              identity.artworkIdentity == publicationContext.artworkIdentity,
              identity.runIdentity == publicationContext.runIdentity,
              identity.sourceIdentity == publicationContext.sourceIdentity,
              identity.configurationIdentity == publicationContext.configurationIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy Annotation compact authority identity does not match the run or publication context."
            )
        }
        guard strategy.sourcePassIdentity == sourceContext.planningPassIdentity,
              lineage.authoringPassIdentity == publicationContext.authoringPassIdentity,
              lineage.constructionPassIdentity == publicationContext.constructionPassIdentity,
              lineage.refinementPassIdentity == publicationContext.refinementPassIdentity,
              lineage.evaluationPassIdentity == publicationContext.evaluationPassIdentity,
              lineage.validationPassIdentity == publicationContext.validationPassIdentity,
              lineage.planningPassIdentity == sourceContext.planningPassIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Strategy Annotation compact authority pass lineage is invalid."
            )
        }
        guard strategy.nonEmpty,
              !authority.integrityDecisionIdentifierSet.isEmpty,
              strategy.state == .planningReady,
              strategy.confidence == .strong || strategy.confidence == .moderate,
              evidence.hasAnnotationEvidence,
              evidence.hasLabelEvidence,
              evidence.hasLabelAssociationOrPlacement,
              evidence.planningLineageOK,
              evidence.allDescriptorsNonEmpty,
              evidence.structurePresent
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy Annotation compact authority lacks required state, confidence, evidence, or integrity."
            )
        }
        guard case let .labelPlanning(pass, anchorIdentifier) =
                strategy.lineageAnchor.identityKey,
              pass == strategy.sourcePassIdentity,
              authority.integrityDecisionIdentifierSet.contains(anchorIdentifier),
              let anchorDecision = annotationAndLabelPlanning.orderedDecisions.first(where: {
                  $0.identifier == anchorIdentifier
              }),
              GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying(anchorDecision) != nil,
              anchorDecision.context == sourceContext,
              anchorDecision.ordinal == strategy.lineageAnchor.ordinal,
              anchorDecision.descriptor == strategy.lineageAnchor.descriptor,
              case let .qualityValidation(validationIdentifier)? =
                  strategy.lineageAnchor.upstreamSourceDecisionIdentifier,
              qualityValidation.orderedDecisions.contains(where: {
                  $0.identifier == validationIdentifier
              })
        else {
            return GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication Strategy Annotation compact finding-first anchor or QV source reference is missing, invalid, or unresolved."
            )
        }
        for identifier in authority.integrityDecisionIdentifierSet.orderedDecisionIdentifiers {
            guard let decision = annotationAndLabelPlanning.orderedDecisions.first(where: {
                $0.identifier == identifier
            }), GenerationEngine3AnnotationAndLabelPlanningGroupKind.classifying(decision) != nil
            else {
                return GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication Strategy Annotation compact integrity reference is invalid or unresolved."
                )
            }
        }
        return nil
    }

    private static func recordRejection(
        _ error: GenerationEngine3ContractError,
        using recorder: GenerationEngine3DiagnosticRecorder,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        into run: inout GenerationEngine3Run
    ) throws {
        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: error.detail,
            severity: .error,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "failureKind": error.kind.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)
    }
}
