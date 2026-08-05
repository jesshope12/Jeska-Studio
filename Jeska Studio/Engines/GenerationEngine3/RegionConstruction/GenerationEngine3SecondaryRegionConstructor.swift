//
//  GenerationEngine3SecondaryRegionConstructor.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Region Construction subsystem entrypoint.
//
//  Transforms Primary Region Construction into deterministic Secondary Region
//  Construction Decisions. Reads Primary Region Construction, Construction
//  Strategy, Artwork Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Region Model Assembly, Geometry Refinement, Paintability
//  Evaluation, write non-owned facets, advance lifecycle, or perform
//  generation behaviour.
//

import Foundation

/// Region Construction Secondary Region Construction service.
///
/// Answers only: how should supporting regions be constructed around the
/// primary region structure under the active policy? Fail-closed on ownership
/// or contract breach.
nonisolated struct GenerationEngine3SecondaryRegionConstructor: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .regionConstruction

    /// Constructs secondary region decisions from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary Region Construction, Construction Strategy, and
    ///   Artwork Representation lineage
    /// - records immutable Secondary Region Construction Decisions into the collection
    /// - preserves Artwork Representation, Construction Strategy, and Primary lineage
    /// - preserves existing Primary Region Construction Decisions
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate facets outside Region Construction ownership
    /// - does not write Region Model Assembly / geometry content
    @discardableResult
    static func construct(
        primary: GenerationEngine3PrimaryRegionConstruction,
        strategy: GenerationEngine3ConstructionStrategy,
        representation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3SecondaryRegionConstructionPolicy = .default,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3RegionConstructionDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryRegionConstructionResult {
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
                detail: "Region Construction Decision collection pass identity does not match Secondary Region Construction pass identity."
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

        let proposals: [GenerationEngine3SecondaryRegionConstructionDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: primary,
                strategy: strategy,
                representation: representation
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction proposal generation failed closed: \(error.localizedDescription)"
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
        var secondaryDecisions: [GenerationEngine3SecondaryRegionConstructionDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceAuthoringDecisionIdentifier: proposal.sourceAuthoringDecisionIdentifier
                )
                let secondaryDecision = try GenerationEngine3SecondaryRegionConstructionDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                )
                secondaryDecisions.append(secondaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Secondary Region Construction Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .regionConstruction,
                kind: .illegalMutation,
                detail: "Secondary Region Construction must preserve existing Construction Strategy and Primary Region Construction Decisions in the collection."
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
                    domain: .regionConstruction,
                    kind: .illegalMutation,
                    detail: "Secondary Region Construction must not modify Primary Region Construction decisions."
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

        // Ownership / CAM preservation: Secondary Region Construction must not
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
                detail: "Secondary Region Construction must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let construction = GenerationEngine3SecondaryRegionConstruction(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: constructionPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Secondary Region Construction complete: \(secondaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "secondaryRegionConstructionDecisionCount": String(secondaryDecisions.count),
                "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "primaryRegionConstructionDecisionCount": String(primary.count),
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
