//
//  GenerationEngine3AnnotationAndLabelPlanningAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Annotation & Label Planning Assembly entrypoint.
//

import Foundation

/// Consolidates completed Strategy, Primary, and Secondary planning without
/// creating decisions, mutating admitted authorities, rendering, or publishing.
nonisolated struct GenerationEngine3AnnotationAndLabelPlanningAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .labelPlanning

    @discardableResult
    static func assemble(
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        qualityValidation: GenerationEngine3QualityValidation,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        regionModel: GenerationEngine3RegionModel,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        policy: GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy = .default,
        planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity,
        into run: inout GenerationEngine3Run,
        decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningAssemblyResult {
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
                detail: "Annotation & Label Planning Decision collection pass identity does not match Assembly pass identity."
            )
            try recordRejection(error, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(error)
        }

        if let eligibilityError = policy.evaluateEligibility(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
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
        let validationBefore = qualityValidation
        let paintabilityBefore = paintabilityEvaluation
        let geometryBefore = refinedGeometry
        let regionBefore = regionModel
        let representationBefore = artworkRepresentation
        let strategyBefore = strategy
        let primaryBefore = primary
        let secondaryBefore = secondary
        let collectionBefore = decisionCollection

        let planning: GenerationEngine3AnnotationAndLabelPlanning
        let lineageGroups: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup]
        do {
            let organised = try policy.organise(
                strategy: strategy,
                primary: primary,
                secondary: secondary,
                collection: decisionCollection
            )
            planning = organised.planning
            lineageGroups = organised.lineageGroups
        } catch {
            let contractError = (error as? GenerationEngine3ContractError)
                ?? GenerationEngine3ContractError(
                    domain: .labelPlanning,
                    kind: .contractUnmet,
                    detail: "Annotation & Label Planning assembly failed closed: \(error.localizedDescription)"
                )
            try recordRejection(contractError, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(contractError)
        }

        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore,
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
                domain: .labelPlanning,
                kind: .illegalMutation,
                detail: "Annotation & Label Planning assembly must not mutate CAM identity, lifecycle, facets, provenance, admitted authorities, subsystem outputs, or the shared collection."
            )
            try recordRejection(error, using: recorder, diagnostics: &diagnostics, into: &run)
            return .rejected(error)
        }

        let context = decisionCollection.context
        let assembly = GenerationEngine3AnnotationAndLabelPlanningAssembly(
            sourceIdentity: context.sourceIdentity,
            authoringPassIdentity: context.authoringPassIdentity,
            constructionPassIdentity: context.constructionPassIdentity,
            refinementPassIdentity: context.refinementPassIdentity,
            evaluationPassIdentity: context.evaluationPassIdentity,
            validationPassIdentity: context.validationPassIdentity,
            planningPassIdentity: planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: context,
            planning: planning,
            lineageGroups: lineageGroups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Annotation & Label Planning assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) lineage groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "planningConfidence": assembly.planningConfidence.rawValue,
                "planningState": assembly.planningState.rawValue,
                "strategyDecisionCount": String(strategy.count),
                "primaryDecisionCount": String(primary.count),
                "secondaryDecisionCount": String(secondary.count),
                "validationConfidence": qualityValidation.validationConfidence.rawValue,
                "validationState": qualityValidation.validationState.rawValue,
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
