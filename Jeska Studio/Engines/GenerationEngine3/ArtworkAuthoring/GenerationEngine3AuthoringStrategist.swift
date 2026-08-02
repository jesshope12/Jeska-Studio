//
//  GenerationEngine3AuthoringStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Authoring Strategy subsystem entrypoint.
//
//  Transforms a validated Artwork Plan into deterministic Authoring Strategy
//  Decisions. Reads Artwork Plan and Canonical Artwork Model identity only.
//
//  Does not perform Structural Authoring, Detail Authoring, Region Construction,
//  Geometry Refinement, Paintability Evaluation, Representation Assembly,
//  write non-owned facets, advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Artwork Authoring Authoring Strategy service.
///
/// Answers only: how should the validated Artwork Plan be executed under the
/// active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3AuthoringStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkAuthoring

    /// Strategises authoring decisions from `plan` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Authoring Strategy Decisions into the collection
    /// - preserves Artwork Plan lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial authoring strategy decisions from this attempt
    /// - does not mutate facets outside Artwork Authoring ownership
    /// - does not write Structural Authoring / Detail Authoring / region content
    @discardableResult
    static func strategise(
        plan: GenerationEngine3ArtworkPlan,
        policy: GenerationEngine3AuthoringStrategyPolicy = .default,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AuthoringDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3AuthoringStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .artworkAuthoring,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.authoringPassIdentity == authoringPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .ownershipViolation,
                detail: "Authoring Decision collection pass identity does not match Authoring Strategy pass identity."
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
            plan: plan,
            authoringContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3AuthoringStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: plan)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy proposal generation failed closed: \(error.localizedDescription)"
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
        var strategyDecisions: [GenerationEngine3AuthoringStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourcePlanningDecisionIdentifier: proposal.sourcePlanningDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3AuthoringStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Authoring Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Authoring Strategy must not mutate
        // model identity, lifecycle, facets, or provenance. Representation
        // Assembly and facet writes are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Authoring Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let strategy = GenerationEngine3AuthoringStrategy(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: authoringPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Authoring Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "authoringStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "planningConfidence": plan.planningConfidence.rawValue,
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
