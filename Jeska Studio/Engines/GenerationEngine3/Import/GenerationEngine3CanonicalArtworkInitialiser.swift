//
//  GenerationEngine3CanonicalArtworkInitialiser.swift
//  Jeska Studio
//
//  Generation Engine 3 — Canonical Artwork Model initialisation (Import).
//
//  Completes Import-owned starting state after successful Source Validation.
//  Confirms Source Identity ownership, provenance linkage, and default facet
//  presence. Leaves lifecycle at Admitted — Import architecture does not
//  advance into Scene Understanding.
//
//  Does not inspect pixels, populate observation/plan/region/quality facets,
//  or perform generation behaviour.
//

import Foundation

/// Import Canonical Artwork Model initialiser.
///
/// Finalises the admitted authored-truth starting state so Scene Understanding
/// may begin. Reuses Canonical Artwork Model mutation policy for any lawful
/// Import-owned facet presence repair. Fail-closed on contract breach.
nonisolated struct GenerationEngine3CanonicalArtworkInitialiser: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .import

    /// Initialises Canonical Artwork Model Import-owned starting state.
    ///
    /// Success:
    /// - confirms validation / run / model identity alignment
    /// - ensures Source Identity facet is `current` (Import-owned)
    /// - confirms downstream facets remain `absent`
    /// - preserves identity, provenance, and lifecycle `admitted`
    /// - records diagnostics declaring readiness for Scene Understanding
    ///
    /// Failure is fail-closed: the run is left without a false ready state.
    @discardableResult
    static func initialise(
        from validation: GenerationEngine3SourceValidationRecord,
        policy: GenerationEngine3InitialisationPolicy = .default,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3InitialisationResult {
        let recorder = GenerationEngine3DiagnosticRecorder(
            domain: .import,
            runIdentity: run.runIdentity
        )

        guard diagnostics.runIdentity == run.runIdentity else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }

        if let preconditionError = policy.evaluatePreconditions(validation: validation, against: run) {
            try recordRejection(
                preconditionError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(preconditionError)
        }

        // Apply Import-owned facet presence repair on a working copy.
        var working = run
        do {
            try ensureSourceIdentityFacetCurrent(
                on: &working,
                required: policy.requiresSourceIdentityFacetCurrent
            )

            // Re-check downstream absence and identity preservation after mutation.
            if let postError = policy.evaluatePreconditions(validation: validation, against: working) {
                throw postError
            }

            try GenerationEngine3IdentityPreservationPolicy.validate(
                before: run.canonicalArtwork.identity,
                after: working.canonicalArtwork.identity
            )

            guard working.provenance.sourceIdentity == run.provenance.sourceIdentity else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .illegalMutation,
                    detail: "Canonical Artwork initialisation must preserve Source Identity."
                )
            }

            guard working.lifecycleStage == policy.targetLifecycleStage else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .illegalMutation,
                    detail: "Canonical Artwork initialisation must not advance beyond Import lifecycle stage admitted."
                )
            }
        } catch {
            let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: "Canonical Artwork initialisation failed closed: \(error.localizedDescription)"
            )
            try recordRejection(
                contractError,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(contractError)
        }

        run = working

        let sourceIdentity = validation.sourceIdentity
        let record = GenerationEngine3CanonicalArtworkInitialisationRecord(
            sourceIdentity: sourceIdentity,
            lifecycleStage: run.lifecycleStage,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            readyForSceneUnderstanding: true
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Canonical Artwork Model initialised; ready for Scene Understanding.",
            severity: .info,
            category: .lifecycle,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "lifecycleStage": run.lifecycleStage.rawValue,
                "sourceIdentityFacet": run.canonicalArtwork.facetPresence(for: .sourceIdentity).rawValue,
                "readyForSceneUnderstanding": "true",
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .initialised(record)
    }

    // MARK: - Private

    /// Ensures Source Identity facet is `current` under Import ownership.
    ///
    /// Uses Canonical Artwork Model mutation policy. No-op when already current.
    private static func ensureSourceIdentityFacetCurrent(
        on run: inout GenerationEngine3Run,
        required: Bool
    ) throws {
        guard required else { return }

        let presence = run.canonicalArtwork.facetPresence(for: .sourceIdentity)
        switch presence {
        case .current:
            return
        case .absent, .provisional:
            try run.transitionFacetPresence(
                .sourceIdentity,
                to: .current,
                by: .import
            )
        case .supersededWithinRun, .invalidatedByReentry:
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .illegalMutation,
                detail: "Source Identity facet presence \(presence.rawValue) cannot be restored by initialisation."
            )
        }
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
