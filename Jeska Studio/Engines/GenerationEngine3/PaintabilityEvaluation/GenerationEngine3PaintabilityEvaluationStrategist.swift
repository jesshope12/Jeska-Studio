//
//  GenerationEngine3PaintabilityEvaluationStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Strategy subsystem entrypoint.
//
//  Transforms Refined Geometry into deterministic Paintability Evaluation Strategy
//  Decisions. Reads Refined Geometry and Canonical Artwork Model identity only.
//
//  Does not perform Primary Paintability Evaluation, Secondary Paintability Evaluation,
//  Paintability Evaluation Assembly, Quality Validation, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Paintability Evaluation Strategy service.
///
/// Answers only: how should Refined Geometry be executed under the active
/// policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PaintabilityEvaluationStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Strategises evaluation decisions from `refinedGeometry` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Paintability Evaluation Strategy Decisions into the collection
    /// - preserves Refined Geometry lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial paintability evaluation strategy decisions from this attempt
    /// - does not mutate facets outside Paintability Evaluation ownership
    /// - does not write paintability evaluation product or quality content
    @discardableResult
    static func strategise(
        refinedGeometry: GenerationEngine3RefinedGeometry,
        policy: GenerationEngine3PaintabilityEvaluationStrategyPolicy = .default,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PaintabilityEvaluationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PaintabilityEvaluationStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .paintabilityEvaluation,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.evaluationPassIdentity == evaluationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .ownershipViolation,
                detail: "Paintability Evaluation Decision collection pass identity does not match Paintability Evaluation Strategy pass identity."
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
            refinedGeometry: refinedGeometry,
            evaluationContext: decisionCollection.context,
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

        #if DEBUG
        GenerationEngine3PaintabilityCollectionProbe.reset()
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.paintabilityEvaluationStrategy.cardinality",
            "refinedGeometryDecisions=\(refinedGeometry.decisionCount) groups=\(refinedGeometry.groups.count)"
        )
        #endif

        let proposals: [GenerationEngine3PaintabilityEvaluationStrategyDecisionProposal]
        do {
            proposals = try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.paintabilityEvaluationStrategy.proposals"
            ) {
                try policy.proposals(from: refinedGeometry)
            }
            GenerationEngine3StudioStageLog.publicationNote(
                "semantic.paintabilityEvaluationStrategy.proposalCount",
                "count=\(proposals.count)"
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy proposal generation failed closed: \(error.localizedDescription)"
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
        let refinedGeometryBefore = refinedGeometry

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3PaintabilityEvaluationStrategyDecision] = []

        do {
            try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.paintabilityEvaluationStrategy.recordDecisions"
            ) {
                for proposal in proposals {
                    let frameworkDecision = try workingCollection.record(
                        identifier: proposal.identifier,
                        category: proposal.category,
                        confidence: proposal.confidence,
                        descriptor: proposal.descriptor,
                        sourceGeometryRefinementDecisionIdentifier: proposal.sourceGeometryRefinementDecisionIdentifier
                    )
                    let strategyDecision = try GenerationEngine3PaintabilityEvaluationStrategyDecision(
                        kind: proposal.kind,
                        decision: frameworkDecision
                    )
                    strategyDecisions.append(strategyDecision)
                }
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Paintability Evaluation Strategy must not mutate
        // model identity, lifecycle, facets, or provenance. Paintability Evaluation
        // Assembly consolidates completed evaluation; facet writes remain later.
        let identityUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationStrategy.equality.camIdentity"
        ) {
            run.canonicalArtwork.identity == identityBefore
                && run.lifecycleStage == lifecycleBefore
                && run.canonicalArtwork.facets == facetsBefore
                && run.provenance == provenanceBefore
        }
        let refinedGeometryUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationStrategy.equality.refinedGeometry"
        ) {
            refinedGeometry == refinedGeometryBefore
        }
        guard identityUnchanged, refinedGeometryUnchanged
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Paintability Evaluation Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or Refined Geometry."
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

        let strategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Paintability Evaluation Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "paintabilityEvaluationStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "refinementConfidence": refinedGeometry.refinementConfidence.rawValue,
                "refinementState": refinedGeometry.refinementState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        #if DEBUG
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.paintabilityEvaluationStrategy.collectionProbe",
            GenerationEngine3PaintabilityCollectionProbe.snapshot()
        )
        #endif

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
