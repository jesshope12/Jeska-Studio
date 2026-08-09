//
//  GenerationEngine3PublicationAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Publication Assembly entrypoint.
//

import Foundation

/// Consolidates completed Strategy, Primary, and Secondary publication without
/// creating decisions, mutating admitted authorities, exporting, rendering, or
/// writing CAM publication readiness.
nonisolated struct GenerationEngine3PublicationAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .publication

    @discardableResult
    static func assemble(
        strategy: GenerationEngine3PublicationStrategy,
        primary: GenerationEngine3PrimaryPublication,
        secondary: GenerationEngine3SecondaryPublication,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3PublicationAssemblyPolicy = .default,
        publicationPassIdentity: GenerationEngine3PublicationPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: GenerationEngine3PublicationDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3PublicationAssemblyResult {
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
                detail: "Publication Decision collection pass identity does not match Assembly pass identity."
            )
            try recordRejection(error, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(error)
        }

        if let eligibilityError = policy.evaluateEligibility(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            collection: decisionCollection,
            against: run
        ) {
            try recordRejection(eligibilityError, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(eligibilityError)
        }

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance
        let planningBefore = annotationAndLabelPlanning
        let validationBefore = qualityValidation
        let paintabilityBefore = paintabilityEvaluation
        let geometryBefore = refinedGeometry
        let regionBefore = regionModel
        let representationBefore = artworkRepresentation
        let strategyBefore = strategy
        let primaryBefore = primary
        let secondaryBefore = secondary
        let collectionBefore = decisionCollection

        let publication: GenerationEngine3Publication
        let lineageGroups: [GenerationEngine3PublicationAssemblyLineageGroup]
        do {
            let organised = try policy.organise(
                strategy: strategy,
                primary: primary,
                secondary: secondary,
                collection: decisionCollection
            )
            publication = organised.publication
            lineageGroups = organised.lineageGroups
        } catch {
            let contractError = (error as? GenerationEngine3ContractError)
                ?? GenerationEngine3ContractError(
                    domain: .publication,
                    kind: .contractUnmet,
                    detail: "Publication assembly failed closed: \(error.localizedDescription)"
                )
            try recordRejection(contractError, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(contractError)
        }

        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
              annotationAndLabelPlanning == planningBefore,
              qualityValidation == validationBefore,
              paintabilityEvaluation == paintabilityBefore,
              refinedGeometry == geometryBefore,
              regionModel == regionBefore,
              artworkRepresentation == representationBefore,
              strategy == strategyBefore,
              primary == primaryBefore,
              secondary == secondaryBefore,
              decisionCollection == collectionBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .publication,
                kind: .illegalMutation,
                detail: "Publication assembly must not mutate CAM identity, lifecycle, facets, provenance, admitted authorities, subsystem outputs, or the shared collection."
            )
            try recordRejection(error, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(error)
        }

        let context = decisionCollection.context
        let assembly = GenerationEngine3PublicationAssembly(
            sourceIdentity: context.sourceIdentity,
            authoringPassIdentity: context.authoringPassIdentity,
            constructionPassIdentity: context.constructionPassIdentity,
            refinementPassIdentity: context.refinementPassIdentity,
            evaluationPassIdentity: context.evaluationPassIdentity,
            validationPassIdentity: context.validationPassIdentity,
            planningPassIdentity: context.planningPassIdentity,
            publicationPassIdentity: publicationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: context,
            publication: publication,
            lineageGroups: lineageGroups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Publication assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) lineage groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "publicationConfidence": assembly.publicationConfidence.rawValue,
                "publicationState": assembly.publicationState.rawValue,
                "strategyDecisionCount": String(strategy.count),
                "primaryDecisionCount": String(primary.count),
                "secondaryDecisionCount": String(secondary.count),
                "planningConfidence": annotationAndLabelPlanning.planningConfidence.rawValue,
                "planningState": annotationAndLabelPlanning.planningState.rawValue,
            ])
        )
        try run.appendDiagnostic(diagnostic)
        return .assembled(assembly)
    }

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
