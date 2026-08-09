//
//  GenerationEngine3SecondaryQualityValidator.swift
//  Jeska Studio
//
//  Generation Engine 3 — Secondary Quality Validation subsystem entrypoint.
//
//  Transforms Primary Quality Validation into deterministic complementary
//  Secondary Quality Validation Decisions. Reads Primary, Strategy,
//  Paintability Evaluation, Refined Geometry, Region Model, Artwork
//  Representation, and Canonical Artwork Model identity only.
//
//  Does not perform Quality Validation Assembly, Annotation, Publication,
//  mutate upstream authorities, rewrite Primary decisions, write non-owned
//  facets, advance lifecycle to validation-ready, or perform generation behaviour.
//

import Foundation

/// Quality Validation Secondary Validation service.
///
/// Answers only: what complementary relationship judgements extend Primary
/// under the active Strategy and policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SecondaryQualityValidator: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .qualityValidation

    /// Evaluates complementary quality relationships from `primary` into `decisionCollection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates Primary, Strategy, and admitted-authority lineage
    /// - records immutable Secondary Quality Validation Decisions into the collection
    /// - preserves Strategy and Primary decisions byte-identically
    /// - produces intermediate Secondary Quality Validation Confidence and State
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial secondary decisions from this attempt
    /// - does not mutate Primary durable output
    /// - does not write Assembly / Annotation / Publication content
    @discardableResult
    static func evaluate(
        primary: GenerationEngine3PrimaryQualityValidation,
        strategy: GenerationEngine3QualityValidationStrategy,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3SecondaryQualityValidationPolicy = .default,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3QualityValidationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SecondaryQualityValidationResult {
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
                detail: "Quality Validation Decision collection pass identity does not match Secondary Quality Validation pass identity."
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

        let proposals: [GenerationEngine3SecondaryQualityValidationDecisionProposal]
        do {
            proposals = try policy.proposals(
                from: primary,
                strategy: strategy,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: regionModel,
                artworkRepresentation: artworkRepresentation
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation proposal generation failed closed: \(error.localizedDescription)"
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
        let primaryBefore = primary
        let strategyBefore = strategy
        let strategyIdentifiersBefore = Set(strategy.strategyDecisions.map(\.identifier))
        let primaryIdentifiersBefore = Set(primary.primaryDecisions.map(\.identifier))
        let collectionIdentifiersBefore = Set(decisionCollection.ordered.map(\.identifier))

        // Snapshot primary decision bodies so Secondary cannot silently rewrite them.
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let primaryConfidenceBefore = primary.validationConfidence
        let primaryStateBefore = primary.validationState

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = decisionCollection
        var secondaryDecisions: [GenerationEngine3SecondaryQualityValidationDecision] = []

        do {
            for proposal in proposals {
                let frameworkDecision = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: proposal.category,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor,
                    sourcePaintabilityEvaluationDecisionIdentifier: proposal.sourcePaintabilityEvaluationDecisionIdentifier
                )
                let secondaryDecision = try GenerationEngine3SecondaryQualityValidationDecision(
                    kind: proposal.kind,
                    decision: frameworkDecision,
                    sourceStrategyDecisionIdentifier: proposal.sourceStrategyDecisionIdentifier,
                    sourcePrimaryDecisionIdentifier: proposal.sourcePrimaryDecisionIdentifier
                )
                secondaryDecisions.append(secondaryDecision)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation Decision recording failed closed: \(error.localizedDescription)"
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
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Secondary Quality Validation must preserve existing Strategy and Primary Quality Validation Decisions in the collection."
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
                    domain: .qualityValidation,
                    kind: .illegalMutation,
                    detail: "Secondary Quality Validation must not modify Primary Quality Validation decisions."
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

        let validationConfidence: GenerationEngine3QualityValidationConfidence
        do {
            validationConfidence = try GenerationEngine3SecondaryQualityValidationPolicy.validationConfidence(
                from: secondaryDecisions
            )
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation confidence production failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        let validationState = GenerationEngine3SecondaryQualityValidationPolicy.intermediateValidationState(
            from: validationConfidence
        )
        guard validationState != .validationReady else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Secondary Quality Validation must not publish validationReady; Assembly owns domain readiness."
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
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore,
              primary == primaryBefore,
              strategy == strategyBefore,
              primary.validationConfidence == primaryConfidenceBefore,
              primary.validationState == primaryStateBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Secondary Quality Validation must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, admitted upstream authorities, Strategy, or Primary Quality Validation."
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

        let evaluation = GenerationEngine3SecondaryQualityValidation(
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
            primaryValidationConfidence: primary.validationConfidence,
            validationConfidence: validationConfidence,
            validationState: validationState,
            secondaryDecisions: secondaryDecisions
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Secondary Quality Validation complete: \(secondaryDecisions.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "secondaryQualityValidationDecisionCount": String(secondaryDecisions.count),
                "kinds": secondaryDecisions.map(\.kind.rawValue).joined(separator: ","),
                "primaryQualityValidationDecisionCount": String(primary.count),
                "qualityValidationStrategyDecisionCount": String(strategy.count),
                "evaluationConfidence": paintabilityEvaluation.evaluationConfidence.rawValue,
                "evaluationState": paintabilityEvaluation.evaluationState.rawValue,
                "primaryValidationConfidence": primary.validationConfidence.rawValue,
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
