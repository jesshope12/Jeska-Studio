//
//  GenerationEngine3SecondaryPublisher.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Publication subsystem entrypoint.
//
//  Transforms Primary Publication into deterministic complementary Secondary
//  Publication Decisions. Reads Primary, Strategy, Annotation & Label Planning,
//  Quality Validation, Paintability Evaluation, Refined Geometry, Region Model,
//  Artwork Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Publication Assembly, Export, rendering, mutate upstream
//  authorities, rewrite Primary decisions, write non-owned facets, advance
//  lifecycle to publicationReady, or perform generation behaviour.
//

import Foundation

/// Publication Secondary publication service.
///
/// Answers only: what complementary relationship judgements extend Primary
/// under the active Strategy and policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SecondaryPublisher: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .publication

    /// Evaluates complementary publication relationships from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary, Strategy, and admitted-authority lineage
    /// - records immutable Secondary Publication Decisions into the collection
    /// - preserves Strategy and Primary decisions byte-identically
    /// - produces intermediate Secondary publication Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate Primary durable output
    /// - does not write Assembly / Export / rendering / publicationReady content
    @discardableResult
    static func evaluate(
        primary: GenerationEngine3PrimaryPublication,
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3SecondaryPublicationPolicy = .default,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PublicationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryPublicationResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .publication,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.publicationPassIdentity == publicationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .ownershipViolation,
                detail: "Publication Decision collection pass identity does not match Secondary Publication pass identity."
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
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            publicationContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3SecondaryPublicationDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: primary,
                strategy: strategy,
                annotationAndLabelPlanning: annotationAndLabelPlanning,
                qualityValidation: qualityValidation,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: regionModel,
                artworkRepresentation: artworkRepresentation
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication proposal generation failed closed: \(error.localizedDescription)"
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
        let annotationAndLabelPlanningBefore = annotationAndLabelPlanning
        let qualityValidationBefore = qualityValidation
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation
        let primaryBefore = primary
        let strategyBefore = strategy
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let primaryIdentifiersBefore = Set(primary.primaryDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Snapshot primary decision bodies so Secondary cannot silently rewrite them.
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let primaryConfidenceBefore = primary.publicationConfidence
        let primaryStateBefore = primary.publicationState

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var secondaryDecisions: [GenerationEngine3SecondaryPublicationDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceAnnotationAndLabelPlanningDecisionIdentifier:
                        proposal.sourceAnnotationAndLabelPlanningDecisionIdentifier,
                    sourceQualityValidationDecisionIdentifier:
                        proposal.sourceQualityValidationDecisionIdentifier
                )
                let secondaryDecision = try GenerationEngine3SecondaryPublicationDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                )
                secondaryDecisions.append(secondaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .publication,
                kind: .illegalMutation,
                detail: "Secondary Publication must preserve existing Strategy and Primary Publication Decisions in the collection."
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
                    domain: .publication,
                    kind: .illegalMutation,
                    detail: "Secondary Publication must not modify Primary Publication decisions."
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

        let publicationConfidence: GenerationEngine3PublicationConfidence
        do {
            publicationConfidence = try GenerationEngine3SecondaryPublicationPolicy.publicationConfidence(
                from: secondaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let publicationState = GenerationEngine3SecondaryPublicationPolicy.intermediatePublicationState(
            from: publicationConfidence
        )
        guard publicationState != .publicationReady else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Secondary Publication must not publish publicationReady; Assembly owns domain readiness."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              annotationAndLabelPlanning == annotationAndLabelPlanningBefore,
              qualityValidation == qualityValidationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore,
              primary == primaryBefore,
              strategy == strategyBefore,
              primary.publicationConfidence == primaryConfidenceBefore,
              primary.publicationState == primaryStateBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .illegalMutation,
                detail: "Secondary Publication must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, admitted upstream authorities, Strategy, or Primary Publication."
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

        let evaluation = GenerationEngine3SecondaryPublication(
            sourceIdentity: annotationAndLabelPlanning.context.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: qualityValidation.context.validationPassIdentity,
            planningPassIdentity: annotationAndLabelPlanning.context.planningPassIdentity,
            publicationPassIdentity: publicationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: annotationAndLabelPlanning.planningConfidence,
            planningState: annotationAndLabelPlanning.planningState,
            primaryPublicationConfidence: primary.publicationConfidence,
            publicationConfidence: publicationConfidence,
            publicationState: publicationState,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Secondary Publication complete: \(secondaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "secondaryPublicationDecisionCount": String(secondaryDecisions.count),
                "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "primaryPublicationDecisionCount": String(primary.count),
                "publicationStrategyDecisionCount": String(strategy.count),
                "planningConfidence": annotationAndLabelPlanning.planningConfidence.rawValue,
                "planningState": annotationAndLabelPlanning.planningState.rawValue,
                "primaryPublicationConfidence": primary.publicationConfidence.rawValue,
                "publicationConfidence": publicationConfidence.rawValue,
                "publicationState": publicationState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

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
