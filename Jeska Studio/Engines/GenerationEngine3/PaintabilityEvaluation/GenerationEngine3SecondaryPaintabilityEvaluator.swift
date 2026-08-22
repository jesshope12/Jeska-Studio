//
//  GenerationEngine3SecondaryPaintabilityEvaluator.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Paintability Evaluation subsystem entrypoint.
//
//  Transforms Primary Paintability Evaluation into deterministic complementary
//  Secondary Paintability Evaluation Decisions. Reads Primary, Strategy,
//  Refined Geometry, and Canonical Artwork Model identity only.
//
//  Does not perform Paintability Evaluation Assembly, Quality Validation,
//  mutate Refined Geometry, rewrite Primary decisions, write non-owned facets,
//  advance lifecycle to validation-ready, or perform generation behaviour.
//

import Foundation

/// Paintability Evaluation Secondary Evaluation service.
///
/// Answers only: what complementary paintability judgements extend Primary
/// under the active Strategy and policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SecondaryPaintabilityEvaluator: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Evaluates complementary paintability from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary, Strategy, and Refined Geometry lineage
    /// - records immutable Secondary Paintability Evaluation Decisions into the collection
    /// - preserves Strategy and Primary decisions byte-identically
    /// - produces intermediate Secondary Paintability Evaluation Confidence
    /// - preserves Canonical Artwork Model facets, lifecycle, and Refined Geometry
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate Primary durable output
    /// - does not write Assembly / quality content
    @discardableResult
    static func evaluate(
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        policy: GenerationEngine3SecondaryPaintabilityEvaluationPolicy = .default,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PaintabilityEvaluationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryPaintabilityEvaluationResult {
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
                detail: "Paintability Evaluation Decision collection pass identity does not match Secondary Paintability Evaluation pass identity."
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
            primary: primary,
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
            "semantic.secondaryPaintabilityEvaluation.cardinality",
            "strategy=\(strategy.count) primary=\(primary.count) refinedGeometry=\(refinedGeometry.decisionCount) collection=\(decisionCollection.count)"
        )
        #endif

        let proposals: [GenerationEngine3SecondaryPaintabilityEvaluationDecisionProposal]
        do {
            proposals = try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.secondaryPaintabilityEvaluation.proposals"
            ) {
                try policy.proposals(
                    from: primary,
                    strategy: strategy,
                    refinedGeometry: refinedGeometry
                )
            }
            GenerationEngine3StudioStageLog.publicationNote(
                "semantic.secondaryPaintabilityEvaluation.proposalCount",
                "count=\(proposals.count)"
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation proposal generation failed closed: \(error.localizedDescription)"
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
        let primaryBefore = primary
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let primaryIdentifiersBefore = Set(primary.primaryDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Snapshot primary decision bodies so Secondary cannot silently rewrite them.
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var secondaryDecisions: [GenerationEngine3SecondaryPaintabilityEvaluationDecision] = []

        do {
            try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.secondaryPaintabilityEvaluation.recordDecisions"
            ) {
                for proposal in proposals {
                    let frameworkDecision = try workingCollection.record(
                        identifier: proposal.identifier,
                        category: proposal.category,
                        confidence: proposal.confidence,
                        descriptor: proposal.descriptor,
                        sourceGeometryRefinementDecisionIdentifier: proposal.sourceGeometryRefinementDecisionIdentifier
                    )
                    let secondaryDecision = try GenerationEngine3SecondaryPaintabilityEvaluationDecision(
                        kind: proposal.kind,
                        decision: frameworkDecision,
                        sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                        sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                    )
                    secondaryDecisions.append(secondaryDecision)
                }
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation Decision recording failed closed: \(error.localizedDescription)"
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
              primaryIdentifiersBefore.isSubset(of: collectionIdentifiersAfter),
              collectionIdentifiersBefore.isSubset(of: collectionIdentifiersAfter)
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Secondary Paintability Evaluation must preserve existing Strategy and Primary Paintability Evaluation Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        do {
            try GenerationEngine3StudioStageLog.publicationSubstage(
                "semantic.secondaryPaintabilityEvaluation.preservePrimaryBodies"
            ) {
                for (identifier, decisionBefore) in primaryDecisionsBefore {
                    guard let decisionAfter = workingCollection.decision(for: identifier),
                          decisionAfter == decisionBefore
                    else {
                        throw GenerationEngine3ContractError(
                            domain: .paintabilityEvaluation,
                            kind: .illegalMutation,
                            detail: "Secondary Paintability Evaluation must not modify Primary Paintability Evaluation decisions."
                        )
                    }
                }
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Secondary Paintability Evaluation must not modify Primary Paintability Evaluation decisions."
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        do {
            evaluationConfidence = try GenerationEngine3SecondaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: secondaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Secondary Paintability Evaluation confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let identityUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.secondaryPaintabilityEvaluation.equality.camIdentity"
        ) {
            run.canonicalArtwork.identity == identityBefore
                && run.lifecycleStage == lifecycleBefore
                && run.canonicalArtwork.facets == facetsBefore
                && run.provenance == provenanceBefore
        }
        let refinedGeometryUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.secondaryPaintabilityEvaluation.equality.refinedGeometry"
        ) {
            refinedGeometry == refinedGeometryBefore
        }
        let primaryUnchanged = GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.secondaryPaintabilityEvaluation.equality.primary"
        ) {
            primary == primaryBefore
        }
        guard identityUnchanged, refinedGeometryUnchanged, primaryUnchanged
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Secondary Paintability Evaluation must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, Refined Geometry, or Primary Paintability Evaluation."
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

        let evaluation = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            primaryEvaluationConfidence: primary.evaluationConfidence,
            evaluationConfidence: evaluationConfidence,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.secondaryPaintabilityEvaluation.diagnostic"
        ) {
            try diagnostics.record(
                using: recorder,
                detail: "Secondary Paintability Evaluation complete: \(secondaryDecisions.count).",
                severity: .info,
                category: .contract,
                metadata: GenerationEngine3DiagnosticMetadata(entries: [
                    "secondaryPaintabilityEvaluationDecisionCount": String(secondaryDecisions.count),
                    "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                    "primaryPaintabilityEvaluationDecisionCount": String(primary.count),
                    "paintabilityEvaluationStrategyDecisionCount": String(strategy.count),
                    "refinementConfidence": refinedGeometry.refinementConfidence.rawValue,
                    "refinementState": refinedGeometry.refinementState.rawValue,
                    "primaryEvaluationConfidence": primary.evaluationConfidence.rawValue,
                    "evaluationConfidence": evaluationConfidence.rawValue,
                ])
            )
        }
        try run.appendDiagnostic(diagnostic)

        #if DEBUG
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.secondaryPaintabilityEvaluation.collectionProbe",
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
