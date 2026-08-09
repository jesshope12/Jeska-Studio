//
//  GenerationEngine3RefinedGeometryAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Refined Geometry Assembly subsystem entrypoint.
//
//  Consolidates completed Geometry Refinement Decision Collection records into
//  one coherent Refined Geometry ready for Paintability Evaluation. Consumes
//  Geometry Refinement Strategy, Primary Geometry Refinement, and Secondary
//  Geometry Refinement outputs via the shared decision collection, plus
//  Provenance and Generation Configuration identity only.
//
//  Does not perform geometry refinement, reinterpret refinement decisions,
//  generate new refinement proposals, evaluate paintability, validate artwork
//  quality, assign labels, publish artwork, write non-owned facets, or advance
//  Canonical Artwork Model lifecycle.
//

import Foundation

/// Geometry Refinement Refined Geometry Assembly service.
///
/// Answers only: how should all completed Geometry Refinement Decisions be
/// consolidated into one authoritative Refined Geometry under the active
/// policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3RefinedGeometryAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .geometryRefinement

    /// Consolidates `collection` into authoritative Refined Geometry for Paintability Evaluation.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - validates refinement completeness across Geometry Refinement Strategy /
    ///   Primary / Secondary Geometry Refinement descriptor lineages
    /// - deterministically consolidates Primary and Secondary refinement outputs
    /// - preserves Geometry Refinement Decision lineage and deterministic ordering
    /// - aggregates Geometry Refinement Confidence as the weakest decision confidence
    /// - advances Geometry Refinement domain state to `evaluationReady` when confidence allows
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not produce authoritative Refined Geometry, Decision Collection, or Confidence
    /// - does not mutate facets outside Geometry Refinement ownership
    /// - does not advance Canonical Artwork Model lifecycle
    /// - leaves Geometry Refinement domain readiness unchanged
    @discardableResult
    static func assemble(
        collection: GenerationEngine3GeometryRefinementDecisionCollection,
        policy: GenerationEngine3RefinedGeometryAssemblyPolicy = .default,
        refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3RefinedGeometryAssemblyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .geometryRefinement,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard collection.context.refinementPassIdentity == refinementPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .ownershipViolation,
                detail: "Geometry Refinement Decision collection pass identity does not match Refined Geometry Assembly pass identity."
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

        let refinedGeometry: GenerationEngine3RefinedGeometry
        let lineageGroups: [GenerationEngine3RefinedGeometryAssemblyLineageGroup]
        do {
            let organised = try policy.organise(collection: collection)
            refinedGeometry = organised.refinedGeometry
            lineageGroups = organised.lineageGroups
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Refined Geometry assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Refined Geometry Assembly must not mutate
        // model identity, lifecycle, facets, or provenance. Facet currency /
        // Canonical Artwork Model lifecycle advancement are later domains.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .illegalMutation,
                detail: "Refined Geometry assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3RefinedGeometryAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            constructionPassIdentity: collection.context.constructionPassIdentity,
            refinementPassIdentity: refinementPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            refinedGeometry: refinedGeometry,
            lineageGroups: lineageGroups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Refined Geometry assembled: \(assembly.decisionCount) decisions in \(assembly.groupCount) lineage groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "decisionCount": String(assembly.decisionCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "refinementConfidence": assembly.refinementConfidence.rawValue,
                "refinementState": assembly.refinementState.rawValue,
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
