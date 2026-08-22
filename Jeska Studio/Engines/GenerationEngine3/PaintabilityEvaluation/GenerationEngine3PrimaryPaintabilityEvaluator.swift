//
//  GenerationEngine3PrimaryPaintabilityEvaluator.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Paintability Evaluation subsystem entrypoint.
//
//  Transforms Paintability Evaluation Strategy and Refined Geometry into
//  deterministic Primary Paintability Evaluation Decisions. Reads Strategy,
//  Refined Geometry, and Canonical Artwork Model identity only.
//
//  Does not perform Secondary Paintability Evaluation, Paintability Evaluation
//  Assembly, Quality Validation, mutate Refined Geometry, write non-owned facets,
//  advance lifecycle to validation-ready, or perform generation behaviour.
//

import Foundation

/// Paintability Evaluation Primary Evaluation service.
///
/// Answers only: what primary paintability judgements does authoritative
/// Refined Geometry support under the active Strategy and policy?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryPaintabilityEvaluator: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Evaluates primary paintability from `strategy` and `refinedGeometry` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Paintability Evaluation Strategy and Refined Geometry lineage
    /// - records immutable Primary Paintability Evaluation Decisions into the collection
    /// - preserves Refined Geometry and Strategy lineage on each record
    /// - produces intermediate Primary Paintability Evaluation Confidence
    /// - preserves Canonical Artwork Model facets, lifecycle, and Refined Geometry
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Paintability Evaluation ownership
    /// - does not write Secondary / Assembly / quality content
    @discardableResult
    static func evaluate(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        policy: GenerationEngine3PrimaryPaintabilityEvaluationPolicy = .default,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PaintabilityEvaluationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryPaintabilityEvaluationResult {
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
                detail: "Paintability Evaluation Decision collection pass identity does not match Primary Paintability Evaluation pass identity."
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
            strategy: strategy,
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
            "semantic.primaryPaintabilityEvaluation.cardinality",
            "strategy=\(strategy.count) refinedGeometry=\(refinedGeometry.decisionCount) collection=\(decisionCollection.count)"
        )
        #endif

        let proposals: [GenerationEngine3PrimaryPaintabilityEvaluationDecisionProposal]
        do {
            proposals = try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.primaryPaintabilityEvaluation.proposals"
            ) {
                try policy.proposals(from: strategy, refinedGeometry: refinedGeometry)
            }
            GenerationEngine3StudioStageLog.publicationNote(
                "semantic.primaryPaintabilityEvaluation.proposalCount",
                "count=\(proposals.count)"
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation proposal generation failed closed: \(error.localizedDescription)"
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
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var primaryDecisions: [GenerationEngine3PrimaryPaintabilityEvaluationDecision] = []

        do {
            try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.primaryPaintabilityEvaluation.recordDecisions"
            ) {
                for proposal in proposals {
                    let frameworkDecision = try workingCollection.record(
                        identifier: proposal.identifier,
                        category: proposal.category,
                        confidence: proposal.confidence,
                        descriptor: proposal.descriptor,
                        sourceGeometryRefinementDecisionIdentifier: proposal.sourceGeometryRefinementDecisionIdentifier
                    )
                    let primaryDecision = try GenerationEngine3PrimaryPaintabilityEvaluationDecision(
                        kind: proposal.kind,
                        decision: frameworkDecision,
                        sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                    )
                    primaryDecisions.append(primaryDecision)
                }
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let collectionIdentifiersAfter = Set(workingCollection.ordered.map(\.identifier))
        guard strategyIdentifiersBefore.isSubset(of: collectionIdentifiersAfter),
              collectionIdentifiersBefore.isSubset(of: collectionIdentifiersAfter)
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Primary Paintability Evaluation must preserve existing Paintability Evaluation Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        do {
            evaluationConfidence = try GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: primaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Primary Paintability Evaluation confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM / geometry preservation: Primary Paintability Evaluation
        // must not mutate model identity, lifecycle, facets, provenance, or Refined Geometry.
        let identityUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.primaryPaintabilityEvaluation.equality.camIdentity"
        ) {
            run.canonicalArtwork.identity == identityBefore
                && run.lifecycleStage == lifecycleBefore
                && run.canonicalArtwork.facets == facetsBefore
                && run.provenance == provenanceBefore
        }
        let refinedGeometryUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.primaryPaintabilityEvaluation.equality.refinedGeometry"
        ) {
            refinedGeometry == refinedGeometryBefore
        }
        guard identityUnchanged, refinedGeometryUnchanged
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Primary Paintability Evaluation must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or Refined Geometry."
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

        let evaluation = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            evaluationConfidence: evaluationConfidence,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.primaryPaintabilityEvaluation.diagnostic"
        ) {
            try diagnostics.record(
                using: recorder,
                detail: "Primary Paintability Evaluation complete: \(primaryDecisions.count).",
                severity: .info,
                category: .contract,
                metadata: GenerationEngine3DiagnosticMetadata(entries: [
                    "primaryPaintabilityEvaluationDecisionCount": String(primaryDecisions.count),
                    "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                    "paintabilityEvaluationStrategyDecisionCount": String(strategy.count),
                    "refinementConfidence": refinedGeometry.refinementConfidence.rawValue,
                    "refinementState": refinedGeometry.refinementState.rawValue,
                    "evaluationConfidence": evaluationConfidence.rawValue,
                ])
            )
        }
        try run.appendDiagnostic(diagnostic)

        #if DEBUG
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.primaryPaintabilityEvaluation.collectionProbe",
            GenerationEngine3PaintabilityCollectionProbe.snapshot()
        )
        #endif

        return .evaluated(evaluation)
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
