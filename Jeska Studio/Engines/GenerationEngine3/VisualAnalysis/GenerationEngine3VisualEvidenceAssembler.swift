//
//  GenerationEngine3VisualEvidenceAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Visual Evidence Assembly subsystem entrypoint.
//
//  Organises deterministic Visual Evidence Framework records into one coherent
//  package ready for Artistic Interpretation. Reads VisualEvidenceCollection
//  and Canonical Artwork Model identity only.
//
//  Does not create Visual Evidence, interpret meaning, create Artistic
//  Findings, create Artwork Plans, write non-owned facets, advance lifecycle,
//  or perform generation behaviour.
//

import Foundation

/// Visual Analysis Visual Evidence Assembly service.
///
/// Answers only: how should Visual Evidence be organised for this admitted run
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3VisualEvidenceAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .visualAnalysis

    /// Organises `collection` into a Visual Evidence package for Artistic Interpretation.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related evidence by Visual Evidence Model category
    /// - preserves evidence lineage and deterministic ordering
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Visual Analysis ownership
    @discardableResult
    static func assemble(
        collection: GenerationEngine3VisualEvidenceCollection,
        policy: GenerationEngine3VisualEvidenceAssemblyPolicy = .default,
        evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3VisualEvidenceAssemblyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .visualAnalysis,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard collection.context.evidencePassIdentity == evidencePassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .ownershipViolation,
                detail: "Visual Evidence collection pass identity does not match Visual Evidence Assembly pass identity."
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

        let groups: [GenerationEngine3VisualEvidenceGroup]
        do {
            groups = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual evidence assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Visual Evidence Assembly must not mutate
        // model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .illegalMutation,
                detail: "Visual evidence assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3VisualEvidenceAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            observationPassIdentity: collection.context.observationPassIdentity,
            evidencePassIdentity: evidencePassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            groups: groups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Visual evidence assembled: \(assembly.evidenceCount) evidence items in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "evidenceCount": String(assembly.evidenceCount),
                "groupCount": String(assembly.groupCount),
                "categories": assembly.categories.map(\.rawValue).joined(separator: ","),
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
