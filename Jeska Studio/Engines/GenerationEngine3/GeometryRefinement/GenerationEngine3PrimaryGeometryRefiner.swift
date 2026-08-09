//
//  GenerationEngine3PrimaryGeometryRefiner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Geometry Refinement subsystem entrypoint.
//
//  Transforms Geometry Refinement Strategy into deterministic Primary Geometry
//  Refinement Decisions. Reads Geometry Refinement Strategy, Region Model,
//  and Canonical Artwork Model identity only.
//
//  Does not perform Secondary Geometry Refinement, Refined Geometry Assembly,
//  Paintability Evaluation, write non-owned facets, advance lifecycle, or
//  perform generation behaviour.
//

import Foundation

/// Geometry Refinement Primary Geometry Refinement service.
///
/// Answers only: how should primary region geometry be refined under the
/// active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryGeometryRefiner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .geometryRefinement

    /// Refines primary geometry decisions from `strategy` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Geometry Refinement Strategy and Region Model lineage
    /// - records immutable Primary Geometry Refinement Decisions into the collection
    /// - preserves Region Model and Geometry Refinement Strategy lineage on each record
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Geometry Refinement ownership
    /// - does not write Secondary Geometry Refinement / paintability content
    @discardableResult
    static func refine(
        strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel,
        policy: GenerationEngine3PrimaryGeometryRefinementPolicy = .default,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3GeometryRefinementDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryGeometryRefinementResult {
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
                detail: "Geometry Refinement Decision collection pass identity does not match Primary Geometry Refinement pass identity."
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

        let proposals: [GenerationEngine3PrimaryGeometryRefinementDecisionProposal]
        do {
            proposals = try policy.proposals(from: strategy, regionModel: regionModel)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement proposal generation failed closed: \(error.localizedDescription)"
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
        var primaryDecisions: [GenerationEngine3PrimaryGeometryRefinementDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceRegionConstructionDecisionIdentifier: proposal.sourceRegionConstructionDecisionIdentifier
                )
                let primaryDecision = try GenerationEngine3PrimaryGeometryRefinementDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                )
                primaryDecisions.append(primaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Primary Geometry Refinement Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .geometryRefinement,
                kind: .illegalMutation,
                detail: "Primary Geometry Refinement must preserve existing Geometry Refinement Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        // Ownership / CAM preservation: Primary Geometry Refinement must not
        // mutate model identity, lifecycle, facets, or provenance. Refined
        // Refined Geometry Assembly consolidates completed refinement; facet writes remain later.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .illegalMutation,
                detail: "Primary Geometry Refinement must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let refinement = GenerationEngine3PrimaryGeometryRefinement(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinementPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Primary Geometry Refinement complete: \(primaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "primaryGeometryRefinementDecisionCount": String(primaryDecisions.count),
                "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "geometryRefinementStrategyDecisionCount": String(strategy.count),
                "constructionConfidence": regionModel.constructionConfidence.rawValue,
                "constructionState": regionModel.constructionState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .refined(refinement)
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
