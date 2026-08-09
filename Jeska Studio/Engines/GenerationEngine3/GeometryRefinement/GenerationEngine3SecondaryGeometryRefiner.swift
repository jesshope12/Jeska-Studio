//
//  GenerationEngine3SecondaryGeometryRefiner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Geometry Refinement subsystem entrypoint.
//
//  Transforms Primary Geometry Refinement into deterministic Secondary Geometry
//  Refinement Decisions. Reads Primary Geometry Refinement, Geometry Refinement
//  Strategy, Region Model, and Canonical Artwork Model identity only.
//
//  Does not perform Refined Geometry Assembly, Paintability Evaluation, write
//  non-owned facets, advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Geometry Refinement Secondary Geometry Refinement service.
///
/// Answers only: how should complementary geometry be refined around the
/// primary refined geometry under the active policy? Fail-closed on ownership
/// or contract breach.
nonisolated struct GenerationEngine3SecondaryGeometryRefiner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .geometryRefinement

    /// Refines secondary geometry decisions from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary Geometry Refinement, Geometry Refinement Strategy, and
    ///   Region Model lineage
    /// - records immutable Secondary Geometry Refinement Decisions into the collection
    /// - preserves Region Model, Geometry Refinement Strategy, and Primary lineage
    /// - preserves existing Primary Geometry Refinement Decisions
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate facets outside Geometry Refinement ownership
    /// - does not write Refined Geometry Assembly / paintability content
    @discardableResult
    static func refine(
        primary: GenerationEngine3PrimaryGeometryRefinement,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        regionModel: GenerationEngine3RegionModel,
        policy: GenerationEngine3SecondaryGeometryRefinementPolicy = .default,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3GeometryRefinementDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryGeometryRefinementResult {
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
                detail: "Geometry Refinement Decision collection pass identity does not match Secondary Geometry Refinement pass identity."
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

        let proposals: [GenerationEngine3SecondaryGeometryRefinementDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: primary,
                strategy: strategy,
                regionModel: regionModel
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement proposal generation failed closed: \(error.localizedDescription)"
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
        let primaryIdentifiersBefore = Set(primary.primaryDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Snapshot primary decision bodies so Secondary cannot silently rewrite them.
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var secondaryDecisions: [GenerationEngine3SecondaryGeometryRefinementDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceRegionConstructionDecisionIdentifier: proposal.sourceRegionConstructionDecisionIdentifier
                )
                let secondaryDecision = try GenerationEngine3SecondaryGeometryRefinementDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                )
                secondaryDecisions.append(secondaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Secondary Geometry Refinement Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .geometryRefinement,
                kind: .illegalMutation,
                detail: "Secondary Geometry Refinement must preserve existing Geometry Refinement Strategy and Primary Geometry Refinement Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        for (identifier, decisionBefore) in primaryDecisionsBefore {
            guard let decisionAfter = workingCollection.decision(for: identifier),
                  decisionAfter == decisionBefore
            else {
                let error = GenerationEngine3ContractError(
                    domain: .geometryRefinement,
                    kind: .illegalMutation,
                    detail: "Secondary Geometry Refinement must not modify Primary Geometry Refinement decisions."
                )
                try recordRejection(
                    error,
                    using: recorder,
                    diagnostics: &diagnostics,
                    into: &run
                )
                return .rejected(error)
            }
        }

        // Ownership / CAM preservation: Secondary Geometry Refinement must not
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
                detail: "Secondary Geometry Refinement must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let refinement = GenerationEngine3SecondaryGeometryRefinement(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinementPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Secondary Geometry Refinement complete: \(secondaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "secondaryGeometryRefinementDecisionCount": String(secondaryDecisions.count),
                "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "primaryGeometryRefinementDecisionCount": String(primary.count),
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
