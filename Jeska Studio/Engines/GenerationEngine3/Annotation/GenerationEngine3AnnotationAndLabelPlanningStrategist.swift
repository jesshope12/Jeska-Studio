//
//  GenerationEngine3AnnotationAndLabelPlanningStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Strategy subsystem entrypoint.
//
//  Transforms admitted Quality Validation and completed-generation authorities into
//  deterministic Annotation & Label Planning Strategy Decisions. Reads Quality
//  Validation, Paintability Evaluation, Refined Geometry, Region Model, Artwork
//  Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Primary / Secondary Annotation & Label Planning, Assembly,
//  placement, collision, readability, Publication, write non-owned facets,
//  advance lifecycle, or publish planningReady.
//

import Foundation

/// Annotation & Label Planning Strategy service.
///
/// Answers only: may Annotation & Label Planning execute, and in what deterministic
/// order under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .labelPlanning

    /// Projects retained authoritative QV, then delegates to compact consumption.
    @discardableResult
    static func strategise(
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy = .default,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningStrategyResult {
        let compactAuthority: GenerationEngine3QualityValidationBoundaryCompactAuthority?
        let compactProjectionError: GenerationEngine3ContractError?
        do {
            compactAuthority = try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                qualityValidation,
                paintabilityEvaluation: paintabilityEvaluation,
                expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                    sourceDomain: .qualityValidation,
                    identity: GenerationEngine3LateStageCompactIdentityBinding(
                        artworkIdentity: qualityValidation.context.artworkIdentity,
                        runIdentity: qualityValidation.context.runIdentity,
                        sourceIdentity: qualityValidation.context.sourceIdentity,
                        configurationIdentity: qualityValidation.context.configurationIdentity
                    ),
                    passLineage: GenerationEngine3LateStageCompactPassLineage(
                        authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
                        constructionPassIdentity: regionModel.context.constructionPassIdentity,
                        refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
                        evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
                        validationPassIdentity: qualityValidation.context.validationPassIdentity
                    )
                )
            )
            compactProjectionError = nil
        } catch {
            compactAuthority = nil
            let cause = error as? GenerationEngine3ContractError
            compactProjectionError = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: cause?.kind ?? .contractUnmet,
                detail: "Annotation & Label Planning Strategy QV compact projection failed closed: \(cause?.detail ?? error.localizedDescription)"
            )
        }
        return try strategise(
            compactAuthority: compactAuthority,
            compactProjectionError: compactProjectionError,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: policy,
            planningPassIdentity: planningPassIdentity,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    /// Strategises planning decisions from admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Annotation & Label Planning Strategy Decisions into the collection
    /// - preserves Quality Validation lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial planning strategy decisions from this attempt
    /// - does not mutate facets outside Annotation & Label Planning ownership
    /// - does not write Annotation Plan, Label Plan, planningReady, or publication content
    @discardableResult
    static func strategise(
        compactAuthority: GenerationEngine3QualityValidationBoundaryCompactAuthority?,
        compactProjectionError: GenerationEngine3ContractError? = nil,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy = .default,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .labelPlanning,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.planningPassIdentity == planningPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Decision collection pass identity does not match Annotation & Label Planning Strategy pass identity."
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
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningContext: decisionCollection.context,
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
                domain: .labelPlanning,
                kind: .missingRequiredFacet,
                detail: "Annotation & Label Planning Strategy requires QV compact authority; full Quality Validation collection fallback is prohibited."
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
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            planningContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: compactAuthority)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy proposal generation failed closed: \(error.localizedDescription)"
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
        let qualityValidationBefore = qualityValidation
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceQualityValidationDecisionIdentifier: proposal.sourceQualityValidationDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Annotation & Label Planning Strategy must not mutate
        // model identity, lifecycle, facets, provenance, or upstream authorities.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              qualityValidation == qualityValidationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Annotation & Label Planning Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or admitted upstream authorities."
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

        let strategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: compactAuthority.strategy.identity.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: compactAuthority.strategy.sourcePassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            validationConfidence: compactAuthority.strategy.confidence,
            validationState: compactAuthority.strategy.state,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Annotation & Label Planning Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "annotationAndLabelPlanningStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "validationConfidence": compactAuthority.strategy.confidence.rawValue,
                "validationState": compactAuthority.strategy.state.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .strategised(strategy)
    }

    // MARK: - Private

    private static func validateCompactAuthority(
        _ authority: GenerationEngine3QualityValidationBoundaryCompactAuthority,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        planningContext: GenerationEngine3AnnotationAndLabelPlanningDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let strategy = authority.strategy
        let identity = strategy.identity
        let sourceContext = qualityValidation.context
        let lineage = strategy.passLineage

        guard identity.artworkIdentity == run.provenance.artworkIdentity,
              identity.runIdentity == run.runIdentity,
              identity.configurationIdentity == run.configuration.identity,
              identity.artworkIdentity == planningContext.artworkIdentity,
              identity.runIdentity == planningContext.runIdentity,
              identity.sourceIdentity == planningContext.sourceIdentity,
              identity.configurationIdentity == planningContext.configurationIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy QV compact authority identity does not match the run or planning context."
            )
        }
        guard strategy.sourcePassIdentity == sourceContext.validationPassIdentity,
              lineage.authoringPassIdentity == planningContext.authoringPassIdentity,
              lineage.constructionPassIdentity == planningContext.constructionPassIdentity,
              lineage.refinementPassIdentity == planningContext.refinementPassIdentity,
              lineage.evaluationPassIdentity == planningContext.evaluationPassIdentity,
              lineage.validationPassIdentity == sourceContext.validationPassIdentity,
              lineage.planningPassIdentity == nil
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Strategy QV compact authority pass lineage is invalid."
            )
        }
        guard strategy.nonEmpty,
              !authority.integrityDecisionIdentifierSet.isEmpty,
              strategy.state == .validationReady,
              strategy.confidence == .strong || strategy.confidence == .moderate
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy QV compact authority lacks required state, confidence, evidence, or integrity."
            )
        }
        guard case let .qualityValidation(pass, anchorIdentifier) =
                strategy.lineageAnchor.identityKey,
              pass == strategy.sourcePassIdentity,
              authority.integrityDecisionIdentifierSet.contains(anchorIdentifier),
              let anchorDecision = qualityValidation.orderedDecisions.first(where: {
                  $0.identifier == anchorIdentifier
              }),
              GenerationEngine3QualityValidationGroupKind.classifying(anchorDecision) != nil,
              anchorDecision.context == sourceContext,
              anchorDecision.ordinal == strategy.lineageAnchor.ordinal,
              anchorDecision.descriptor == strategy.lineageAnchor.descriptor
        else {
            return GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning Strategy QV compact finding-first anchor is missing, invalid, or unresolved."
            )
        }
        if case let .paintabilityEvaluation(identifier)? =
            strategy.lineageAnchor.upstreamSourceDecisionIdentifier
        {
            guard paintabilityEvaluation.orderedDecisions.contains(where: {
                $0.identifier == identifier
            }) else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy QV compact upstream source reference is unresolved."
                )
            }
        }
        for identifier in authority.integrityDecisionIdentifierSet.orderedDecisionIdentifiers {
            guard let decision = qualityValidation.orderedDecisions.first(where: {
                $0.identifier == identifier
            }), GenerationEngine3QualityValidationGroupKind.classifying(decision) != nil
            else {
                return GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning Strategy QV compact integrity reference is invalid or unresolved."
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
