//
//  GenerationEngine3PrimaryRegionConstructor.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Region Construction subsystem entrypoint.
//
//  Transforms Construction Strategy into deterministic Primary Region
//  Construction Decisions. Reads Construction Strategy, Artwork Representation,
//  and Canonical Artwork Model identity only.
//
//  Does not perform Secondary Region Construction, Region Model Assembly,
//  Geometry Refinement, Paintability Evaluation, write non-owned facets,
//  advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Region Construction Primary Region Construction service.
///
/// Answers only: how should the primary paintable regions be constructed under
/// the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryRegionConstructor: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .regionConstruction

    /// Constructs primary region decisions from `strategy` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Construction Strategy and Artwork Representation lineage
    /// - records immutable Primary Region Construction Decisions into the collection
    /// - preserves Artwork Representation and Construction Strategy lineage on each record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Region Construction ownership
    /// - does not write Secondary Region Construction / geometry content
    @discardableResult
    static func construct(
        strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PrimaryRegionConstructionPolicy = .default,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3RegionConstructionDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryRegionConstructionResult {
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
                detail: "Region Construction Decision collection pass identity does not match Primary Region Construction pass identity."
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

        let proposals: [GenerationEngine3PrimaryRegionConstructionDecisionProposal]
        do {
            proposals = try policy.proposals(from: strategy, representation: representation)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction proposal generation failed closed: \(error.localizedDescription)"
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
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var primaryDecisions: [GenerationEngine3PrimaryRegionConstructionDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceAuthoringDecisionIdentifier: proposal.sourceAuthoringDecisionIdentifier
                )
                let primaryDecision = try GenerationEngine3PrimaryRegionConstructionDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                )
                primaryDecisions.append(primaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Primary Region Construction Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .regionConstruction,
                kind: .illegalMutation,
                detail: "Primary Region Construction must preserve existing Construction Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        // Ownership / CAM preservation: Primary Region Construction must not
        // mutate model identity, lifecycle, facets, or provenance. Region Model
        // Assembly and facet writes are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .illegalMutation,
                detail: "Primary Region Construction must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let construction = GenerationEngine3PrimaryRegionConstruction(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: constructionPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Primary Region Construction complete: \(primaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "primaryRegionConstructionDecisionCount": String(primaryDecisions.count),
                "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "constructionStrategyDecisionCount": String(strategy.count),
                "authoringConfidence": representation.authoringConfidence.rawValue,
                "authoringState": representation.authoringState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .constructed(construction)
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
