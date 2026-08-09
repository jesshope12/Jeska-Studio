//
//  GenerationEngine3QualityValidationAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Quality Validation Assembly subsystem entrypoint.
//
//  Consolidates completed Quality Validation Strategy, Primary Quality
//  Validation, and Secondary Quality Validation into one coherent Quality
//  Validation ready for Annotation & Label Planning. Consumes Strategy,
//  Primary, Secondary, admitted completed-generation authorities, provenance /
//  lineage, and Generation Configuration identity only.
//
//  Does not evaluate quality, rerun Primary or Secondary validation, create new
//  validation decisions, reinterpret existing decisions, repair upstream
//  artefacts, plan annotation, decide publication, write non-owned facets, or
//  advance Canonical Artwork Model lifecycle.
//

import Foundation

/// Quality Validation Assembly service.
///
/// Answers only: how should all completed Quality Validation evidence be
/// consolidated into one authoritative Quality Validation under the active
/// policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3QualityValidationAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .qualityValidation

    /// Consolidates Strategy, Primary, and Secondary into authoritative Quality Validation.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates completeness across Strategy / Primary / Secondary descriptor lineages
    /// - validates shared validation pass and admitted-authority identity
    /// - deterministically consolidates existing decisions without creating new ones
    /// - preserves Primary and Secondary decision bodies and ordering semantics
    /// - aggregates Quality Validation Confidence as the weakest decision confidence
    /// - advances Quality Validation domain state to `validationReady` when confidence allows
    /// - preserves Canonical Artwork Model facets, lifecycle, and upstream authorities
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not produce authoritative Quality Validation
    /// - does not transition to `validationReady`
    /// - does not mutate facets outside Quality Validation ownership
    /// - does not advance Canonical Artwork Model lifecycle
    /// - leaves Strategy, Primary, Secondary, and upstream authorities unchanged
    @discardableResult
    static func assemble(
        strategy: GenerationEngine3QualityValidationStrategy,
        primary: GenerationEngine3PrimaryQualityValidation,
        secondary: GenerationEngine3SecondaryQualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3QualityValidationAssemblyPolicy = .default,
        validationPassIdentity: GenerationEngine3QualityValidationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: GenerationEngine3QualityValidationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3QualityValidationAssemblyResult {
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
                detail: "Quality Validation Decision collection pass identity does not match Quality Validation Assembly pass identity."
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
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            collection: decisionCollection,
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

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance
        let paintabilityBefore = paintabilityEvaluation
        let refinedGeometryBefore = refinedGeometry
        let regionModelBefore = regionModel
        let artworkRepresentationBefore = artworkRepresentation
        let strategyBefore = strategy
        let primaryBefore = primary
        let secondaryBefore = secondary
        let collectionBefore = decisionCollection

        let validation: GenerationEngine3QualityValidation
        let lineageGroups: [GenerationEngine3QualityValidationAssemblyLineageGroup]
        do {
            let organised = try policy.organise(
                strategy: strategy,
                primary: primary,
                secondary: secondary,
                collection: decisionCollection
            )
            validation = organised.validation
            lineageGroups = organised.lineageGroups
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == refinedGeometryBefore,
              regionModel == regionModelBefore,
              artworkRepresentation == artworkRepresentationBefore,
              strategy == strategyBefore,
              primary == primaryBefore,
              secondary == secondaryBefore,
              decisionCollection == collectionBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .illegalMutation,
                detail: "Quality Validation assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, provenance, admitted upstream authorities, Strategy, Primary, Secondary, or the shared decision collection."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3QualityValidationAssembly(
            sourceIdentity: decisionCollection.context.sourceIdentity,
            authoringPassIdentity: decisionCollection.context.authoringPassIdentity,
            constructionPassIdentity: decisionCollection.context.constructionPassIdentity,
            refinementPassIdentity: decisionCollection.context.refinementPassIdentity,
            evaluationPassIdentity: decisionCollection.context.evaluationPassIdentity,
            validationPassIdentity: validationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: decisionCollection.context,
            validation: validation,
            lineageGroups: lineageGroups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Quality Validation assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) lineage groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "validationConfidence": assembly.validationConfidence.rawValue,
                "validationState": assembly.validationState.rawValue,
                "strategyDecisionCount": String(strategy.count),
                "primaryDecisionCount": String(primary.count),
                "secondaryDecisionCount": String(secondary.count),
                "evaluationConfidence": paintabilityEvaluation.evaluationConfidence.rawValue,
                "evaluationState": paintabilityEvaluation.evaluationState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .assembled(assembly)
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
