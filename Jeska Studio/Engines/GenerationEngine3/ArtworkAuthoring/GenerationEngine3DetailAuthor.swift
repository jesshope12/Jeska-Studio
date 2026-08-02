//
//  GenerationEngine3DetailAuthor.swift
//  Jeska Studio
//
//  Generation Engine 3 — Detail Authoring subsystem entrypoint.
//
//  Transforms Structural Authoring into deterministic Detail Authoring
//  Decisions. Reads Structural Authoring, Authoring Strategy, Artwork Plan,
//  and Canonical Artwork Model identity only.
//
//  Does not perform Representation Assembly, Region Construction, Geometry
//  Refinement, Paintability Evaluation, write non-owned facets, advance
//  lifecycle, or perform generation behaviour.
//

import Foundation

/// Artwork Authoring Detail Authoring service.
///
/// Answers only: how should the detailed aspects of the Artwork Representation
/// be authored under the active policy? Fail-closed on ownership or contract
/// breach.
nonisolated struct GenerationEngine3DetailAuthor: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artworkAuthoring

    /// Authors detail decisions from `structural` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Structural Authoring, Authoring Strategy, and Artwork Plan lineage
    /// - records immutable Detail Authoring Decisions into the collection
    /// - preserves Artwork Plan, Authoring Strategy, and Structural Authoring lineage
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial detail decisions from this attempt
    /// - does not mutate facets outside Artwork Authoring ownership
    /// - does not write Representation Assembly / region / geometry content
    @discardableResult
    static func author(
        structural: GenerationEngine3StructuralAuthoring,
        strategy: GenerationEngine3AuthoringStrategy,
        plan: GenerationEngine3ArtworkPlan,
        policy: GenerationEngine3DetailAuthoringPolicy = .default,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AuthoringDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3DetailAuthoringResult {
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
                detail: "Authoring Decision collection pass identity does not match Detail Authoring pass identity."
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
            structural: structural,
            strategy: strategy,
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

        let proposals: [GenerationEngine3DetailAuthoringDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: structural,
                strategy: strategy,
                plan: plan
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring proposal generation failed closed: \(error.localizedDescription)"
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
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let structuralIdentifiersBefore = Set(structural.structuralDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var detailDecisions: [GenerationEngine3DetailAuthoringDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourcePlanningDecisionIdentifier: proposal.sourcePlanningDecisionIdentifier
                )
                let detailDecision = try GenerationEngine3DetailAuthoringDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourceStructuralDecisionIdentifier: proposal.sourceStructuralDecisionIdentifier
                )
                detailDecisions.append(detailDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Detail Authoring Decision recording failed closed: \(error.localizedDescription)"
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
              structuralIdentifiersBefore.isSubset(of: collectionIdentifiersAfter),
              collectionIdentifiersBefore.isSubset(of: collectionIdentifiersAfter)
        else {
            let error = GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .illegalMutation,
                detail: "Detail Authoring must preserve existing Authoring Strategy and Structural Authoring Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        // Ownership / CAM preservation: Detail Authoring must not mutate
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
                detail: "Detail Authoring must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let authoring = GenerationEngine3DetailAuthoring(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: authoringPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            detailDecisions: detailDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Detail Authoring complete: \(detailDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "detailAuthoringDecisionCount": String(detailDecisions.count),
                "kinds": detailDecisions.map(\.kind.rawValue).joined(separator: ","),
                "structuralAuthoringDecisionCount": String(structural.count),
                "authoringStrategyDecisionCount": String(strategy.count),
                "planningConfidence": plan.planningConfidence.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .authored(authoring)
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
