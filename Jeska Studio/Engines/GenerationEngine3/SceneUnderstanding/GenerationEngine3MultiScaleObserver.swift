//
//  GenerationEngine3MultiScaleObserver.swift
//  Jeska Studio
//
//  Generation Engine 3 — Multi-scale Observation subsystem entrypoint.
//
//  Records deterministic multi-scale observations from an admitted Source
//  Provider into the Observation Framework. Reads declared provider surfaces
//  and Canonical Artwork Model identity only.
//
//  Does not inspect pixels, infer importance, identify subjects, decide
//  simplification, perform Visual Analysis, create Visual Evidence, write
//  non-owned facets, advance lifecycle to Understood, or perform generation
//  behaviour.
//

import Foundation

/// Scene Understanding Multi-scale Observation service.
///
/// Answers only: what structural and visual relationships exist across
/// different scales for this admitted source under the active policy?
/// Fail-closed on ownership or contract breach.
nonisolated struct GenerationEngine3MultiScaleObserver: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .sceneUnderstanding

    /// Records multi-scale observations from `provider` into `collection`.
    ///
    /// Success:
    /// - validates admitted-run / Source Identity / context ownership
    /// - records immutable multi-scale observations into the collection
    /// - preserves Canonical Artwork Model facets and lifecycle
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns a contract error
    /// - does not leave partial multi-scale observations from this attempt
    /// - does not mutate facets outside Scene Understanding ownership
    @discardableResult
    static func observe(
        provider: some GenerationEngine3SourceProvider,
        policy: GenerationEngine3MultiScaleObservationPolicy = .default,
        observationPassIdentity: GenerationEngine3ObservationPassIdentity,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3MultiScaleObservationResult {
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
                detail: "Observation collection pass identity does not match Multi-scale Observation pass identity."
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
        var multiScaleObservations: [GenerationEngine3MultiScaleObservation] = []

        do {
            for proposal in proposals {
                let frameworkObservation = try workingCollection.record(
                    identifier: proposal.identifier,
                    category: .scale,
                    confidence: proposal.confidence,
                    descriptor: proposal.descriptor
                )
                let multiScale = try GenerationEngine3MultiScaleObservation(
                    kind: proposal.kind,
                    observation: frameworkObservation
                )
                multiScaleObservations.append(multiScale)
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .contractUnmet,
                detail: "Multi-scale observation recording failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        // Ownership / CAM preservation: Multi-scale Observation must not mutate
        // model identity, lifecycle, facets, or provenance.
        guard run.canonicalArtwork.identity == identityBefore,
              run.lifecycleStage == lifecycleBefore,
              run.canonicalArtwork.facets == facetsBefore,
              run.provenance == provenanceBefore
        else {
            let error = GenerationEngine3ContractError(
                domain: .sceneUnderstanding,
                kind: .illegalMutation,
                detail: "Multi-scale observation must not mutate Canonical Artwork Model identity, lifecycle, facets, or provenance."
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

        let record = GenerationEngine3MultiScaleObservationRecord(
            sourceIdentity: provider.sourceIdentity,
            observationPassIdentity: observationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            multiScaleObservations: multiScaleObservations
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Multi-scale observations recorded: \(multiScaleObservations.count).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "sourceType": provider.sourceType.rawValue,
                "sourceReference": provider.metadata.sourceReference,
                "multiScaleCount": String(multiScaleObservations.count),
                "kinds": multiScaleObservations.map(\.kind.rawValue).joined(separator: ","),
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
