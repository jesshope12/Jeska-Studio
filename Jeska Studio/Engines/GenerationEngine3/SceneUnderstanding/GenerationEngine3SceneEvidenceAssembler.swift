//
//  GenerationEngine3SceneEvidenceAssembler.swift
//  Jeska Studio
//
//  Generation Engine 3 — Scene Evidence Assembly subsystem entrypoint.
//
//  Organises deterministic Observation Framework records into coherent Scene
//  Evidence ready for Visual Analysis. Reads ObservationCollection and
//  Canonical Artwork Model identity only.
//
//  Does not interpret observations, assign artistic meaning, create Artistic
//  Findings, perform Visual Analysis, create Visual Evidence, write non-owned
//  facets, advance lifecycle, or perform generation behaviour.
//

import Foundation

/// Scene Understanding Scene Evidence Assembly service.
///
/// Answers only: how should observations be organised for this admitted run
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3SceneEvidenceAssembler: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .sceneUnderstanding

    /// Organises `collection` into Scene Evidence for Visual Analysis.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - groups related observations by Observation Framework category
    /// - preserves observation lineage and deterministic ordering
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not emit partial assembly as success
    /// - does not mutate facets outside Scene Understanding ownership
    @discardableResult
    static func assemble(
        collection: GenerationEngine3ObservationCollection,
        policy: GenerationEngine3SceneEvidenceAssemblyPolicy = .default,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SceneEvidenceAssemblyResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .sceneUnderstanding,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        guard collection.context.observationPassIdentity == observationPassIdentity else {
            let error = GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .ownershipViolation,
                detail: "Observation collection pass identity does not match Scene Evidence Assembly pass identity."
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

        let groups: [GenerationEngine3SceneEvidenceGroup]
        do {
            groups = try policy.organise(collection: collection)
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Scene evidence assembly failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Scene Evidence Assembly must not mutate
        // model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .illegalMutation,
                detail: "Scene evidence assembly must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        let assembly = GenerationEngine3SceneEvidenceAssembly(
            sourceIdentity: collection.context.sourceIdentity,
            observationPassIdentity: observationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            context: collection.context,
            groups: groups
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Scene evidence assembled: \(assembly.observationCount) observations in \(assembly.groupCount) groups.",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "observationCount": String(assembly.observationCount),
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
