//
//  GenerationEngine3QualityValidationStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Strategy subsystem entrypoint.
//
//  Transforms admitted completed-generation authorities into deterministic
//  Quality Validation Strategy Decisions. Reads Paintability Evaluation,
//  Refined Geometry, Region Model, Artwork Representation, and Canonical
//  Artwork Model identity only.
//
//  Does not perform Primary Quality Validation, Secondary Quality Validation,
//  Quality Validation Assembly, Annotation, Publication, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Quality Validation Strategy service.
///
/// Answers only: may Quality Validation execute, and in what deterministic
/// order under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3QualityValidationStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .qualityValidation

    /// Projects the retained authoritative PE product, then delegates to compact consumption.
    @discardableResult
    static func strategise(
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3QualityValidationStrategyPolicy = .default,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3QualityValidationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3QualityValidationStrategyResult {
        let compactAuthority: GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority?
        let compactProjectionError: GenerationEngine3ContractError?
        do {
            compactAuthority = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                    sourceDomain: .paintabilityEvaluation,
                    identity: GenerationEngine3LateStageCompactIdentityBinding(
                        artworkIdentity: paintabilityEvaluation.context.artworkIdentity,
                        runIdentity: paintabilityEvaluation.context.runIdentity,
                        sourceIdentity: paintabilityEvaluation.context.sourceIdentity,
                        configurationIdentity: paintabilityEvaluation.context.configurationIdentity
                    ),
                    passLineage: GenerationEngine3LateStageCompactPassLineage(
                        authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
                        constructionPassIdentity: regionModel.context.constructionPassIdentity,
                        refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
                        evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity
                    )
                )
            )
            compactProjectionError = nil
        } catch {
            compactAuthority = nil
            let cause = error as? GenerationEngine3ContractError
            compactProjectionError = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: cause?.kind ?? .contractUnmet,
                detail: "Quality Validation Strategy PE compact projection failed closed: \(cause?.detail ?? error.localizedDescription)"
            )
        }
        return try strategise(
            compactAuthority: compactAuthority,
            compactProjectionError: compactProjectionError,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: policy,
            validationPassIdentity: validationPassIdentity,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    /// Strategises validation decisions from admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Quality Validation Strategy Decisions into the collection
    /// - preserves Paintability Evaluation lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial quality validation strategy decisions from this attempt
    /// - does not mutate facets outside Quality Validation ownership
    /// - does not write quality validation product, annotation, or publication content
    @discardableResult
    static func strategise(
        compactAuthority: GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority?,
        compactProjectionError: GenerationEngine3ContractError? = nil,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3QualityValidationStrategyPolicy = .default,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3QualityValidationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3QualityValidationStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .qualityValidation,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.validationPassIdentity == validationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Decision collection pass identity does not match Quality Validation Strategy pass identity."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let eligibilityError = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.eligibility",
            {
                policy.evaluateEligibility(
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: regionModel,
                    artworkRepresentation: artworkRepresentation,
                    validationContext: decisionCollection.context,
                    against: run
                )
            }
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
                domain: .qualityValidation,
                kind: .missingRequiredFacet,
                detail: "Quality Validation Strategy requires PE compact authority; full Paintability Evaluation collection fallback is prohibited."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        if let compactError = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.validateCompactAuthority",
            {
                validateCompactAuthority(
                    compactAuthority,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    validationContext: decisionCollection.context,
                    against: run
                )
            }
        ) {
            try recordRejection(
                compactError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(compactError)
        }

        let proposals: [GenerationEngine3QualityValidationStrategyDecisionProposal]
        do {
            proposals = try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.qualityValidationStrategy.proposals"
            ) {
                try policy.proposals(from: compactAuthority)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy proposal generation failed closed: \(error.localizedDescription)"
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
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3QualityValidationStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourcePaintabilityEvaluationDecisionIdentifier: proposal.sourcePaintabilityEvaluationDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3QualityValidationStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Quality Validation Strategy must not mutate
        // model identity, lifecycle, facets, provenance, or upstream authorities.
        let identityUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.equality.camIdentity"
        ) {
            run.canonicalArtwork.identity == identityBefore
                && run.lifecycleStage == lifecycleBefore
                && run.canonicalArtwork.facets == facetsBefore
                && run.provenance == provenanceBefore
        }
        let paintabilityUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.equality.paintabilityEvaluation"
        ) {
            paintabilityEvaluation == paintabilityBefore
        }
        let refinedGeometryUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.equality.refinedGeometry"
        ) {
            refinedGeometry == refinedGeometryBefore
        }
        let regionModelUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.equality.regionModel"
        ) {
            regionModel == regionModelBefore
        }
        let artworkRepresentationUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.qualityValidationStrategy.equality.artworkRepresentation"
        ) {
            artworkRepresentation == artworkRepresentationBefore
        }
        guard identityUnchanged,
              paintabilityUnchanged,
              refinedGeometryUnchanged,
              regionModelUnchanged,
              artworkRepresentationUnchanged
        else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Quality Validation Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or admitted upstream authorities."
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

        let strategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: compactAuthority.strategy.identity.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: compactAuthority.strategy.sourcePassIdentity,
            validationPassIdentity: validationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            evaluationConfidence: compactAuthority.strategy.confidence,
            evaluationState: compactAuthority.strategy.state,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Quality Validation Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "qualityValidationStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "evaluationConfidence": compactAuthority.strategy.confidence.rawValue,
                "evaluationState": compactAuthority.strategy.state.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .strategised(strategy)
    }

    // MARK: - Private

    private static func validateCompactAuthority(
        _ authority: GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        validationContext: GenerationEngine3QualityValidationDecisionContext,
        against run: GenerationEngine3Run
    ) -> GenerationEngine3ContractError? {
        let strategy = authority.strategy
        let identity = strategy.identity
        let sourceContext = paintabilityEvaluation.context
        let lineage = strategy.passLineage

        guard identity.artworkIdentity == run.provenance.artworkIdentity,
              identity.runIdentity == run.runIdentity,
              identity.configurationIdentity == run.configuration.identity,
              identity.artworkIdentity == validationContext.artworkIdentity,
              identity.runIdentity == validationContext.runIdentity,
              identity.sourceIdentity == validationContext.sourceIdentity,
              identity.configurationIdentity == validationContext.configurationIdentity
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy PE compact authority identity does not match the run or validation context."
            )
        }
        guard strategy.sourcePassIdentity == sourceContext.evaluationPassIdentity,
              lineage.authoringPassIdentity == validationContext.authoringPassIdentity,
              lineage.constructionPassIdentity == sourceContext.constructionPassIdentity,
              lineage.refinementPassIdentity == sourceContext.refinementPassIdentity,
              lineage.evaluationPassIdentity == sourceContext.evaluationPassIdentity,
              lineage.validationPassIdentity == nil,
              lineage.planningPassIdentity == nil
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Strategy PE compact authority pass lineage is invalid."
            )
        }
        guard strategy.nonEmpty,
              authority.hasClassifiablePaintabilityContent,
              !authority.integrityDecisionIdentifierSet.isEmpty,
              authority.geometrySourceIntegrity.nonEmpty,
              strategy.state == .validationReady,
              strategy.confidence == .strong || strategy.confidence == .moderate
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy PE compact authority lacks required state, confidence, evidence, or integrity."
            )
        }
        guard case let .paintabilityEvaluation(pass, anchorIdentifier) =
                strategy.lineageAnchor.identityKey,
              pass == strategy.sourcePassIdentity,
              authority.integrityDecisionIdentifierSet.contains(anchorIdentifier),
              let anchorDecision = paintabilityEvaluation.decision(for: anchorIdentifier),
              GenerationEngine3PaintabilityEvaluationGroupKind.classifying(anchorDecision) != nil,
              anchorDecision.context == sourceContext,
              anchorDecision.ordinal == strategy.lineageAnchor.ordinal,
              anchorDecision.descriptor == strategy.lineageAnchor.descriptor
        else {
            return GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation Strategy PE compact finding-first anchor is missing, invalid, or unresolved."
            )
        }
        for identifier in authority.integrityDecisionIdentifierSet.orderedDecisionIdentifiers {
            guard let decision = paintabilityEvaluation.decision(for: identifier),
                  GenerationEngine3PaintabilityEvaluationGroupKind.classifying(decision) != nil
            else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy PE compact integrity reference is invalid or unresolved."
                )
            }
        }
        for identifier in authority.geometrySourceIntegrity.orderedGeometryRefinementDecisionIdentifiers {
            guard refinedGeometry.orderedDecisions.contains(where: {
                $0.identifier == identifier
            }) else {
                return GenerationEngine3ContractError(
                    domain: .qualityValidation,
                    kind: .contractUnmet,
                    detail: "Quality Validation Strategy PE compact geometry integrity reference is invalid or unresolved."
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
