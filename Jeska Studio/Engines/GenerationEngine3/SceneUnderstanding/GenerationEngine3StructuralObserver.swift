//
//  GenerationEngine3StructuralObserver.swift
//  Jeska Studio
//
//  Generation Engine 3 — Structural Observation subsystem entrypoint.
//
//  Records deterministic structural observations from an admitted Source
//  Provider into the Observation Framework. Reads declared provider surfaces
//  and Canonical Artwork Model identity only.
//
//  Does not inspect pixels, analyse colour, perform Visual Analysis, create
//  Visual Evidence, write non-owned facets, advance lifecycle to Understood,
//  or perform generation behaviour.
//

import Foundation

/// Scene Understanding Structural Observation service.
///
/// Answers only: what structural facts can be recorded for this admitted source
/// under the active policy? Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3StructuralObserver: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .sceneUnderstanding

    /// Records structural observations from `provider` into `collection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable structural observations into the collection
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial structural observations from this attempt
    /// - does not mutate facets outside Scene Understanding ownership
    @discardableResult
    static func observe(
        provider: some GenerationEngine3SourceProvider,
        policy: GenerationEngine3StructuralObservationPolicy = .default,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3StructuralObservationResult {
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
                detail: "Observation collection pass identity does not match Structural Observation pass identity."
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
            provider: provider,
            against: run,
            context: collection.context
        ) {
            try recordRejection(
                eligibilityError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(eligibilityError)
        }

        let proposals = policy.proposals(for: provider)
        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        // Record onto a working collection so failure cannot leave partial writes.
        var workingCollection = collection
        var structuralObservations: [GenerationEngine3StructuralObservation] = []

        do {
            for proposal in proposals {
                let frameworkObservation = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: .structural,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor
                )
                let structural = try GenerationEngine3StructuralObservation(
                    kind: proposal.kind,
                    observation: frameworkObservation
                )
                structuralObservations.append(structural)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Structural observation recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Structural Observation must not mutate
        // model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .illegalMutation,
                detail: "Structural observation must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        collection = workingCollection

        let record = GenerationEngine3StructuralObservationRecord(
            sourceIdentity: provider.sourceIdentity,
            observationPassIdentity: observationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            structuralObservations: structuralObservations
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Structural observations recorded: \(structuralObservations.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "sourceType": provider.sourceType.rawValue,
                "sourceReference": provider.metadata.sourceReference,
                "structuralCount": String(structuralObservations.count),
                "kinds": structuralObservations.map(\.kind.rawValue).joined(separator: ","),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .observed(record)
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
