//
//  GenerationEngine3PaintabilityEvaluationAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Paintability Evaluation Assembly subsystem entrypoint.
//
//  Consolidates completed Paintability Evaluation Strategy, Primary Paintability
//  Evaluation, and Secondary Paintability Evaluation into one coherent
//  Paintability Evaluation ready for Quality Validation. Consumes Strategy,
//  Primary, Secondary, authoritative Refined Geometry, Geometry Refinement
//  provenance / lineage, and Generation Configuration identity only.
//
//  Does not evaluate paintability, rerun Primary or Secondary evaluation,
//  create new evaluation decisions, reinterpret existing decisions, repair
//  geometry, modify Refined Geometry, validate artwork quality, assign labels,
//  publish artwork, write non-owned facets, or advance Canonical Artwork Model
//  lifecycle.
//

import Foundation

/// Paintability Evaluation Assembly service.
///
/// Answers only: how should all completed Paintability Evaluation evidence be
/// consolidated into one authoritative Paintability Evaluation under the active
/// policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PaintabilityEvaluationAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .paintabilityEvaluation

    /// Consolidates Strategy, Primary, and Secondary into authoritative Paintability Evaluation.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates completeness across Strategy / Primary / Secondary descriptor lineages
    /// - validates shared evaluation pass and Refined Geometry identity
    /// - deterministically consolidates existing decisions without creating new ones
    /// - preserves Primary and Secondary decision bodies and ordering semantics
    /// - aggregates Paintability Evaluation Confidence as the weakest decision confidence
    /// - advances Paintability Evaluation domain state to `validationReady` when confidence allows
    /// - preserves Canonical Artwork Model facets, lifecycle, and Refined Geometry
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not produce authoritative Paintability Evaluation, Decision Collection, or Confidence
    /// - does not transition to `validationReady`
    /// - does not mutate facets outside Paintability Evaluation ownership
    /// - does not advance Canonical Artwork Model lifecycle
    /// - leaves Strategy, Primary, Secondary, and Refined Geometry unchanged
    @discardableResult
    static func assemble(
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        policy: GenerationEngine3PaintabilityEvaluationAssemblyPolicy = .default,
        evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PaintabilityEvaluationAssemblyResult {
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
                detail: "Paintability Evaluation Decision collection pass identity does not match Paintability Evaluation Assembly pass identity."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        #if DEBUG
        GenerationEngine3PaintabilityCollectionProbe.reset()
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.paintabilityEvaluationAssembly.cardinality",
            "strategy=\(strategy.count) primary=\(primary.count) secondary=\(secondary.count) collection=\(decisionCollection.count) refinedGeometry=\(refinedGeometry.decisionCount)"
        )
        #endif

        if let eligibilityError = try paintabilityStage(
            "eligibility",
            {
                policy.evaluateEligibility(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary,
                    refinedGeometry: refinedGeometry,
                    collection: decisionCollection,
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

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance
        let refinedGeometryBefore = refinedGeometry
        let strategyBefore = strategy
        let primaryBefore = primary
        let secondaryBefore = secondary
        let collectionBefore = decisionCollection

        let evaluation: GenerationEngine3PaintabilityEvaluation
        let lineageGroups: [GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup]
        do {
            let organised = try paintabilityStage("organise") {
                try policy.organise(
                    strategy: strategy,
                    primary: primary,
                    secondary: secondary,
                    collection: decisionCollection
                )
            }
            evaluation = organised.evaluation
            lineageGroups = organised.lineageGroups
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / non-mutation: Assembly must not mutate model identity,
        // lifecycle, facets, provenance, Refined Geometry, or upstream evaluation outputs.
        let identityUnchanged = paintabilityStage("equality.camIdentity") {
            run.canonicalArtwork.identity == identityBefore
                && run.lifecycleStage == lifecycleBefore
                && run.canonicalArtwork.facets == facetsBefore
                && run.provenance == provenanceBefore
        }
        let refinedGeometryUnchanged = paintabilityStage("equality.refinedGeometry") {
            refinedGeometry == refinedGeometryBefore
        }
        let strategyUnchanged = paintabilityStage("equality.strategy") {
            strategy == strategyBefore
        }
        let primaryUnchanged = paintabilityStage("equality.primary") {
            primary == primaryBefore
        }
        let secondaryUnchanged = paintabilityStage("equality.secondary") {
            secondary == secondaryBefore
        }
        let collectionUnchanged = paintabilityStage("equality.decisionCollection") {
            decisionCollection == collectionBefore
        }
        guard identityUnchanged,
              refinedGeometryUnchanged,
              strategyUnchanged,
              primaryUnchanged,
              secondaryUnchanged,
              collectionUnchanged
        else {
            let error = GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .illegalMutation,
                detail: "Paintability Evaluation assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, Refined Geometry, Strategy, Primary, Secondary, or the shared decision collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3PaintabilityEvaluationAssembly(
            sourceIdentity: decisionCollection.context.sourceIdentity,
            constructionPassIdentity: decisionCollection.context.constructionPassIdentity,
            refinementPassIdentity: decisionCollection.context.refinementPassIdentity,
            evaluationPassIdentity: evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: decisionCollection.context,
            evaluation: evaluation,
            lineageGroups: lineageGroups
        )

        let diagnostic = try paintabilityStage("diagnostic") {
            try diagnostics.record(
                using: recorder,
                detail: "Paintability Evaluation assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) lineage groups.",
                severity: .info,
                category: .contract,
                metadata: GenerationEngine3DiagnosticMetadata(entries: [
                    "decisionCount": String(assembly.decisionCount),
                    "groupCount": String(assembly.groupCount),
                    "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                    "evaluationConfidence": assembly.evaluationConfidence.rawValue,
                    "evaluationState": assembly.evaluationState.rawValue,
                    "strategyDecisionCount": String(strategy.count),
                    "primaryDecisionCount": String(primary.count),
                    "secondaryDecisionCount": String(secondary.count),
                    "refinementConfidence": refinedGeometry.refinementConfidence.rawValue,
                    "refinementState": refinedGeometry.refinementState.rawValue,
                ])
            )
        }
        try run.appendDiagnostic(diagnostic)

        #if DEBUG
        GenerationEngine3StudioStageLog.publicationNote(
            "semantic.paintabilityEvaluationAssembly.collectionProbe",
            GenerationEngine3PaintabilityCollectionProbe.snapshot()
        )
        #endif

        return .assembled(assembly)
    }

    // MARK: - Private

    private static func paintabilityStage<T>(
        _ name: String,
        _ work: () throws -> T
    ) rethrows -> T {
        try GenerationEngine3StudioStageLog.publicationSubstage(
            "semantic.paintabilityEvaluationAssembly.\(name)",
            work
        )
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
