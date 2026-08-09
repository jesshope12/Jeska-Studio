//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Annotation & Label Planning subsystem entrypoint.
//
//  Transforms Annotation & Label Planning Strategy and admitted completed-generation
//  authorities into deterministic Primary planning Decisions. Reads Strategy,
//  Quality Validation, Paintability Evaluation, Refined Geometry, Region Model,
//  Artwork Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Secondary planning, Assembly, Publication, rendering,
//  mutate upstream authorities, write non-owned facets, advance lifecycle to
//  planningReady, or perform generation behaviour.
//

import Foundation

/// Annotation & Label Planning Primary planning service.
///
/// Answers only: what primary/direct annotation and label planning judgements do
/// admitted authorities support under the active Strategy and policy?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryAnnotationAndLabelPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .labelPlanning

    /// Evaluates primary planning from Strategy and admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Strategy and admitted-authority lineage
    /// - records immutable Primary Decisions into the collection
    /// - preserves Quality Validation and Strategy lineage on each record
    /// - produces intermediate Primary planning Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Annotation & Label Planning ownership
    /// - does not write Secondary / Assembly / Publication / rendering content
    @discardableResult
    static func evaluate(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryAnnotationAndLabelPlanningResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .labelPlanning,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.planningPassIdentity == planningPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .ownershipViolation,
                detail: "Annotation & Label Planning Decision collection pass identity does not match Primary Annotation & Label Planning pass identity."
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
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: strategy,
                qualityValidation: qualityValidation,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: regionModel,
                artworkRepresentation: artworkRepresentation
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning proposal generation failed closed: \(error.localizedDescription)"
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
        var primaryDecisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    labelAssociation: proposal.labelAssociation,
                    labelPlacement: proposal.labelPlacement,
                    sourceQualityValidationDecisionIdentifier: proposal.sourceQualityValidationDecisionIdentifier
                )
                let primaryDecision = try GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                )
                primaryDecisions.append(primaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Primary Annotation & Label Planning must preserve existing Annotation & Label Planning Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
        do {
            planningConfidence = try GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: primaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let planningState = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.intermediatePlanningState(
            from: planningConfidence
        )
        guard planningState != .planningReady else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Primary Annotation & Label Planning must not publish planningReady; Assembly owns domain readiness."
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
              qualityValidation == qualityValidationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore,
              strategy == strategyBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Primary Annotation & Label Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, Strategy, or admitted upstream authorities."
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

        let evaluation = GenerationEngine3PrimaryAnnotationAndLabelPlanning(
            sourceIdentity: qualityValidation.context.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: qualityValidation.context.validationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            validationConfidence: qualityValidation.validationConfidence,
            validationState: qualityValidation.validationState,
            planningConfidence: planningConfidence,
            planningState: planningState,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Primary Annotation & Label Planning complete: \(primaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "primaryAnnotationAndLabelPlanningDecisionCount": String(primaryDecisions.count),
                "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "annotationAndLabelPlanningStrategyDecisionCount": String(strategy.count),
                "validationConfidence": qualityValidation.validationConfidence.rawValue,
                "validationState": qualityValidation.validationState.rawValue,
                "planningConfidence": planningConfidence.rawValue,
                "planningState": planningState.rawValue,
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
