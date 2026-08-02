//
//  GenerationEngine3ArtisticIntentAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Artistic Intent Assembly subsystem entrypoint.
//
//  Organises deterministic Artistic Findings Framework records into one
//  coherent Artistic Intent ready for Artwork Planning. Reads
//  ArtisticFindingCollection and Canonical Artwork Model identity only.
//
//  Does not create Artistic Findings, create Artwork Plans, build regions,
//  modify geometry, assign paint numbers, write non-owned facets, advance
//  lifecycle, or perform generation behaviour.
//

import Foundation

/// Artistic Interpretation Artistic Intent Assembly service.
///
/// Answers only: how should Artistic Findings be organised into one coherent
/// artistic direction under the active policy? Fail-closed on ownership or
/// contract breach.
nonisolated struct GenerationEngine3ArtisticIntentAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .artisticInterpretation

    /// Organises `collection` into Artistic Intent for Artwork Planning.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related findings by Structural / Colour / Spatial lineage
    /// - preserves Artistic Finding lineage and deterministic ordering
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Artistic Interpretation ownership
    /// - does not advance lifecycle
    @discardableResult
    static func assemble(
        collection: GenerationEngine3ArtisticFindingCollection,
        policy: GenerationEngine3ArtisticIntentAssemblyPolicy = .default,
        interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3ArtisticIntentAssemblyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .artisticInterpretation,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard collection.context.interpretationPassIdentity == interpretationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .ownershipViolation,
                detail: "Artistic Finding collection pass identity does not match Artistic Intent Assembly pass identity."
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

        let intent: GenerationEngine3ArtisticIntent
        do {
            intent = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic intent assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Artistic Intent Assembly must not
        // mutate model identity, lifecycle, facets, or provenance. Facet
        // currency / Interpreted lifecycle advancement are later sprints.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .illegalMutation,
                detail: "Artistic intent assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3ArtisticIntentAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            evidencePassIdentity: collection.context.evidencePassIdentity,
            interpretationPassIdentity: interpretationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            intent: intent
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Artistic intent assembled: \(assembly.findingCount) findings in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "findingCount": String(assembly.findingCount),
                "groupCount": String(assembly.groupCount),
                "kinds": assembly.kinds.map(\.rawValue).joined(separator: ","),
                "interpretationConfidence": assembly.interpretationConfidence.rawValue,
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
