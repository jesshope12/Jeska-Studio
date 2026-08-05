//
//  GenerationEngine3RegionModelAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Region Model Assembly subsystem entrypoint.
//
//  Organises deterministic Region Construction Decision Collection records into
//  one coherent Region Model ready for Geometry Refinement. Reads
//  RegionConstructionDecisionCollection and Canonical Artwork Model identity only.
//
//  Does not create Region Construction Decisions, refine geometry, perform
//  Paintability Evaluation, write non-owned facets, advance lifecycle, or
//  perform generation behaviour.
//

import Foundation

/// Region Construction Region Model Assembly service.
///
/// Answers only: how should all Region Construction Decisions be organised into
/// one Region Model under the active policy? Fail-closed on ownership or
/// contract breach.
nonisolated struct GenerationEngine3RegionModelAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .regionConstruction

    /// Organises `collection` into a Region Model for Geometry Refinement.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related decisions by Construction Strategy / Primary /
    ///   Secondary Region Construction descriptor lineage
    /// - preserves Region Construction Decision lineage and deterministic ordering
    /// - aggregates Region Construction Confidence as the weakest decision confidence
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Region Construction ownership
    /// - does not advance lifecycle
    @discardableResult
    static func assemble(
        collection: GenerationEngine3RegionConstructionDecisionCollection,
        policy: GenerationEngine3RegionModelAssemblyPolicy = .default,
        constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3RegionModelAssemblyResult {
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

        guard collection.context.constructionPassIdentity == constructionPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .ownershipViolation,
                detail: "Region Construction Decision collection pass identity does not match Region Model Assembly pass identity."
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
            collection: collection,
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

        let regionModel: GenerationEngine3RegionModel
        do {
            regionModel = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Model assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Region Model Assembly must not mutate
        // model identity, lifecycle, facets, or provenance. Facet currency /
        // lifecycle advancement are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .illegalMutation,
                detail: "Region Model assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3RegionModelAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            authoringPassIdentity: collection.context.authoringPassIdentity,
            constructionPassIdentity: constructionPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            regionModel: regionModel
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Region Model assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "constructionConfidence": assembly.constructionConfidence.rawValue,
                "constructionState": assembly.constructionState.rawValue,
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
