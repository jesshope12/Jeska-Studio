//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanner.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Annotation & Label Planning subsystem entrypoint.
//
//  Transforms Primary Annotation & Label Planning into deterministic complementary
//  Secondary planning Decisions. Reads Primary, Strategy, Quality Validation,
//  Paintability Evaluation, Refined Geometry, Region Model, Artwork
//  Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Annotation & Label Planning Assembly, Publication, rendering,
//  mutate upstream authorities, rewrite Primary decisions, write non-owned
//  facets, advance lifecycle to planningReady, or perform generation behaviour.
//

import Foundation

/// Annotation & Label Planning Secondary planning service.
///
/// Answers only: what complementary relationship judgements extend Primary
/// under the active Strategy and policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SecondaryAnnotationAndLabelPlanner: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .labelPlanning

    /// Evaluates complementary annotation / label relationships from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary, Strategy, and admitted-authority lineage
    /// - records immutable Secondary planning Decisions into the collection
    /// - preserves Strategy and Primary decisions byte-identically
    /// - produces intermediate Secondary planning Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate Primary durable output
    /// - does not write Assembly / Publication / rendering content
    @discardableResult
    static func evaluate(
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy = .default,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryAnnotationAndLabelPlanningResult {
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
                detail: "Annotation & Label Planning Decision collection pass identity does not match Secondary Annotation & Label Planning pass identity."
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

        let proposals: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: primary,
                strategy: strategy,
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
                detail: "Secondary Annotation & Label Planning proposal generation failed closed: \(error.localizedDescription)"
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
        let primaryBefore = primary
        let strategyBefore = strategy
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let primaryIdentifiersBefore = Set(primary.primaryDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Snapshot primary decision bodies so Secondary cannot silently rewrite them.
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let primaryConfidenceBefore = primary.planningConfidence
        let primaryStateBefore = primary.planningState

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var secondaryDecisions: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourceQualityValidationDecisionIdentifier: proposal.sourceQualityValidationDecisionIdentifier
                )
                let secondaryDecision = try GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                )
                secondaryDecisions.append(secondaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Secondary Annotation & Label Planning must preserve existing Strategy and Primary planning Decisions in the collection."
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
                    domain: .labelPlanning,
                    kind: .illegalMutation,
                    detail: "Secondary Annotation & Label Planning must not modify Primary Annotation & Label Planning decisions."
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

        let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
        do {
            planningConfidence = try GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: secondaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let planningState = GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.intermediatePlanningState(
            from: planningConfidence
        )
        guard planningState != .planningReady else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Secondary Annotation & Label Planning must not publish planningReady; Assembly owns domain readiness."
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
              qualityValidation == qualityValidationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore,
              primary == primaryBefore,
              strategy == strategyBefore,
              primary.planningConfidence == primaryConfidenceBefore,
              primary.planningState == primaryStateBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Secondary Annotation & Label Planning must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, admitted upstream authorities, Strategy, or Primary Annotation & Label Planning."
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

        let evaluation = GenerationEngine3SecondaryAnnotationAndLabelPlanning(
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
            primaryPlanningConfidence: primary.planningConfidence,
            planningConfidence: planningConfidence,
            planningState: planningState,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Secondary Annotation & Label Planning complete: \(secondaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "secondaryAnnotationAndLabelPlanningDecisionCount": String(secondaryDecisions.count),
                "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "primaryAnnotationAndLabelPlanningDecisionCount": String(primary.count),
                "annotationAndLabelPlanningStrategyDecisionCount": String(strategy.count),
                "validationConfidence": qualityValidation.validationConfidence.rawValue,
                "validationState": qualityValidation.validationState.rawValue,
                "primaryPlanningConfidence": primary.planningConfidence.rawValue,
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
