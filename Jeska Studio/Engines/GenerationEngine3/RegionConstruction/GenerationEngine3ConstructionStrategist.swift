//
//  GenerationEngine3ConstructionStrategist.swift
//  Jeska Studio
//
//  Generation Engine 3 — Construction Strategy subsystem entrypoint.
//
//  Transforms an Artwork Representation into deterministic Construction
//  Strategy Decisions. Reads Artwork Representation and Canonical Artwork
//  Model identity only.
//
//  Does not perform Primary Region Construction, Secondary Region Construction,
//  Region Model Assembly, Geometry Refinement, Paintability Evaluation,
//  write non-owned facets, advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Region Construction Construction Strategy service.
///
/// Answers only: how should the Artwork Representation be executed under the
/// active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3ConstructionStrategist: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .regionConstruction

    /// Strategises construction decisions from `representation` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable Construction Strategy Decisions into the collection
    /// - preserves Artwork Representation lineage on each decision record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial construction strategy decisions from this attempt
    /// - does not mutate facets outside Region Construction ownership
    /// - does not write primary/secondary region or geometry content
    @discardableResult
    static func strategise(
        representation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3ConstructionStrategyPolicy = .default,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3RegionConstructionDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3ConstructionStrategyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .regionConstruction,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.constructionPassIdentity == constructionPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Construction Decision collection pass identity does not match Construction Strategy pass identity."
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
            representation: representation,
            constructionContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3ConstructionStrategyDecisionProposal]
        do {
            proposals = try policy.proposals(from: representation)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy proposal generation failed closed: \(error.localizedDescription)"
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
        var strategyDecisions: [GenerationEngine3ConstructionStrategyDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceAuthoringDecisionIdentifier: proposal.sourceAuthoringDecisionIdentifier
                )
                let strategyDecision = try GenerationEngine3ConstructionStrategyDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision
                )
                strategyDecisions.append(strategyDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Construction Strategy Decision recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Construction Strategy must not mutate
        // model identity, lifecycle, facets, or provenance. Region Model
        // Assembly and facet writes are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .illegalMutation,
                detail: "Construction Strategy must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let strategy = GenerationEngine3ConstructionStrategy(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: constructionPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            strategyDecisions: strategyDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Construction Strategy complete: \(strategyDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "constructionStrategyDecisionCount": String(strategyDecisions.count),
                "kinds": strategyDecisions.map(\.kind.rawValue).joined(separator: ","),
                "authoringConfidence": representation.authoringConfidence.rawValue,
                "authoringState": representation.authoringState.rawValue,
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
