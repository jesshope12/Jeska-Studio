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

        let proposals: [GenerationEngine3AnnotationAndLabelPlanningStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: qualityValidation)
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
            sourceIdentity: qualityValidation.context.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: qualityValidation.context.validationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            validationConfidence: qualityValidation.validationConfidence,
            validationState: qualityValidation.validationState,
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
                "validationConfidence": qualityValidation.validationConfidence.rawValue,
                "validationState": qualityValidation.validationState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .strategised(strategy)
    }

    // MARK: - Private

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
