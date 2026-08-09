//
//  GenerationEngine3PrimaryPublisher.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Publication subsystem entrypoint.
//
//  Transforms Publication Strategy and admitted Annotation & Label Planning /
//  completed-generation authorities into deterministic Primary Publication
//  Decisions. Reads Strategy, Annotation & Label Planning, Quality Validation,
//  Paintability Evaluation, Refined Geometry, Region Model, Artwork
//  Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Secondary publication, Assembly, Export, rendering,
//  mutate upstream authorities, write non-owned facets, advance lifecycle to
//  publicationReady, or perform generation behaviour.
//

import Foundation

/// Publication Primary publication service.
///
/// Answers only: what primary/direct publication judgements do admitted
/// authorities support under the active Strategy and policy?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryPublisher: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .publication

    /// Evaluates primary publication from Strategy and admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Strategy and admitted-authority lineage
    /// - records immutable Primary Decisions into the collection
    /// - preserves Annotation & Label Planning and Strategy lineage on each record
    /// - produces intermediate Primary publication Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Publication ownership
    /// - does not write Secondary / Assembly / Export / rendering / publicationReady content
    @discardableResult
    static func evaluate(
        strategy: GenerationEngine3PublicationStrategy,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PrimaryPublicationPolicy = .default,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PublicationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryPublicationResult {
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
                detail: "Publication Decision collection pass identity does not match Primary Publication pass identity."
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

        let proposals: [GenerationEngine3PrimaryPublicationDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: strategy,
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
                detail: "Primary Publication proposal generation failed closed: \(error.localizedDescription)"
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
        let strategyBefore = strategy
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var primaryDecisions: [GenerationEngine3PrimaryPublicationDecision] = []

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
                let primaryDecision = try GenerationEngine3PrimaryPublicationDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                )
                primaryDecisions.append(primaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .publication,
                kind: .illegalMutation,
                detail: "Primary Publication must preserve existing Publication Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let publicationConfidence: GenerationEngine3PublicationConfidence
        do {
            publicationConfidence = try GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(
                from: primaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let publicationState = GenerationEngine3PrimaryPublicationPolicy.intermediatePublicationState(
            from: publicationConfidence
        )
        guard publicationState != .publicationReady else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Primary Publication must not publish publicationReady; Assembly owns domain readiness."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        // Ownership / CAM / upstream preservation.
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
              strategy == strategyBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .illegalMutation,
                detail: "Primary Publication must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, Strategy, or admitted upstream authorities."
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

        let evaluation = GenerationEngine3PrimaryPublication(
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
            publicationConfidence: publicationConfidence,
            publicationState: publicationState,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Primary Publication complete: \(primaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "primaryPublicationDecisionCount": String(primaryDecisions.count),
                "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "publicationStrategyDecisionCount": String(strategy.count),
                "planningConfidence": annotationAndLabelPlanning.planningConfidence.rawValue,
                "planningState": annotationAndLabelPlanning.planningState.rawValue,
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
