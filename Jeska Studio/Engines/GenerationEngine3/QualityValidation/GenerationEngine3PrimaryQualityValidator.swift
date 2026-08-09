//
//  GenerationEngine3PrimaryQualityValidator.swift
//  Jeska Studio
//
//  Generation Engine 3 — Primary Quality Validation subsystem entrypoint.
//
//  Transforms Quality Validation Strategy and admitted completed-generation
//  authorities into deterministic Primary Quality Validation Decisions. Reads
//  Strategy, Paintability Evaluation, Refined Geometry, Region Model, Artwork
//  Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Secondary Quality Validation, Quality Validation Assembly,
//  Annotation, Publication, mutate upstream authorities, write non-owned facets,
//  advance lifecycle to validation-ready, or perform generation behaviour.
//

import Foundation

/// Quality Validation Primary Validation service.
///
/// Answers only: what primary overall-quality judgements do admitted completed-
/// generation authorities support under the active Strategy and policy?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3PrimaryQualityValidator: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .qualityValidation

    /// Evaluates primary quality from Strategy and admitted authorities into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Quality Validation Strategy and admitted-authority lineage
    /// - records immutable Primary Quality Validation Decisions into the collection
    /// - preserves Paintability Evaluation and Strategy lineage on each record
    /// - produces intermediate Primary Quality Validation Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial primary decisions from this attempt
    /// - does not mutate facets outside Quality Validation ownership
    /// - does not write Secondary / Assembly / Annotation / Publication content
    @discardableResult
    static func evaluate(
        strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PrimaryQualityValidationPolicy = .default,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3QualityValidationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PrimaryQualityValidationResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .qualityValidation,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard decisionCollection.context.validationPassIdentity == validationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .ownershipViolation,
                detail: "Quality Validation Decision collection pass identity does not match Primary Quality Validation pass identity."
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
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            validationContext: decisionCollection.context,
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

        let proposals: [GenerationEngine3PrimaryQualityValidationDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: strategy,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: regionModel,
                artworkRepresentation: artworkRepresentation
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation proposal generation failed closed: \(error.localizedDescription)"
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
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var primaryDecisions: [GenerationEngine3PrimaryQualityValidationDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourcePaintabilityEvaluationDecisionIdentifier: proposal.sourcePaintabilityEvaluationDecisionIdentifier
                )
                let primaryDecision = try GenerationEngine3PrimaryQualityValidationDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier
                )
                primaryDecisions.append(primaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Primary Quality Validation must preserve existing Quality Validation Strategy Decisions in the collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let validationConfidence: GenerationEngine3QualityValidationConfidence
        do {
            validationConfidence = try GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(
                from: primaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let validationState = GenerationEngine3PrimaryQualityValidationPolicy.intermediateValidationState(
            from: validationConfidence
        )
        guard validationState != .validationReady else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Primary Quality Validation must not publish validationReady; Assembly owns domain readiness."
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
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Primary Quality Validation must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, or admitted upstream authorities."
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

        let evaluation = GenerationEngine3PrimaryQualityValidation(
            sourceIdentity: paintabilityEvaluation.context.sourceIdentity,
            authoringPassIdentity: artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: validationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            evaluationConfidence: paintabilityEvaluation.evaluationConfidence,
            evaluationState: paintabilityEvaluation.evaluationState,
            validationConfidence: validationConfidence,
            validationState: validationState,
            primaryDecisions: primaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Primary Quality Validation complete: \(primaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "primaryQualityValidationDecisionCount": String(primaryDecisions.count),
                "kinds": primaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "qualityValidationStrategyDecisionCount": String(strategy.count),
                "evaluationConfidence": paintabilityEvaluation.evaluationConfidence.rawValue,
                "evaluationState": paintabilityEvaluation.evaluationState.rawValue,
                "validationConfidence": validationConfidence.rawValue,
                "validationState": validationState.rawValue,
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
