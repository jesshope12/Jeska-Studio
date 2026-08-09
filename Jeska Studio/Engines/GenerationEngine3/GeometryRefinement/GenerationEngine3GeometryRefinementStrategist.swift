//
//  GenerationEngine3GeometryRefinementStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Geometry Refinement Strategy subsystem entrypoint.
//
//  Transforms a Region Model into deterministic Geometry Refinement Strategy
//  Decisions. Reads Region Model and Canonical Artwork Model identity only.
//
//  Does not perform Primary Geometry Refinement, Secondary Geometry Refinement,
//  Refined Geometry Assembly, Paintability Evaluation, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Geometry Refinement Strategy service.
///
/// Answers only: how should the Region Model be executed under the active
/// policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3GeometryRefinementStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .geometryRefinement

    /// Strategises refinement decisions from `regionModel` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Geometry Refinement Strategy Decisions into the collection
    /// - preserves Region Model lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial geometry refinement strategy decisions from this attempt
    /// - does not mutate facets outside Geometry Refinement ownership
    /// - does not write refined geometry or paintability content
    @discardableResult
    static func strategise(
        regionModel: GenerationEngine3RegionModel,
        policy: GenerationEngine3GeometryRefinementStrategyPolicy = .default,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3GeometryRefinementDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3GeometryRefinementStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .geometryRefinement,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.refinementPassIdentity == refinementPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Decision collection pass identity does not match Geometry Refinement Strategy pass identity."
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
            regionModel: regionModel,
            refinementContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3GeometryRefinementStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: regionModel)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy proposal generation failed closed: \(error.localizedDescription)"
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

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var strategyDecisions: [GenerationEngine3GeometryRefinementStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceRegionConstructionDecisionIdentifier: proposal.sourceRegionConstructionDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3GeometryRefinementStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Geometry Refinement Strategy must not mutate
        // model identity, lifecycle, facets, or provenance. Refined Geometry
        // Refined Geometry Assembly consolidates completed refinement; facet writes remain later.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .illegalMutation,
                detail: "Geometry Refinement Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let strategy = GenerationEngine3GeometryRefinementStrategy(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinementPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Geometry Refinement Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "geometryRefinementStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "constructionConfidence": regionModel.constructionConfidence.rawValue,
                "constructionState": regionModel.constructionState.rawValue,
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
