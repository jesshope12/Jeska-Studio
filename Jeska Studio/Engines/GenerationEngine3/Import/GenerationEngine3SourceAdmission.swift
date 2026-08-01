//
//  GenerationEngine3SourceAdmission.swift
//  Jeska Studio
//
//  Generation Engine 3 — Source Identity & Admission (Import boundary).
//
//  Determines whether an external source may become the trusted source for a
//  Generation Run. Establishes Source Identity, binds provenance, initialises
//  Source Identity facet ownership, and advances lifecycle to Admitted.
//
//  Does not decode files, read pixels, analyse imagery, or perform generation.
//

import Foundation

/// Import admission service — sole Engine 3 entry boundary for external sources.
///
/// Accepts candidate descriptors, applies admission policy, and on success
/// binds Source Identity into the Generation Run / Canonical Artwork Model.
nonisolated struct GenerationEngine3SourceAdmission: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .import

    /// Attempts to admit `descriptor` into `run` under `policy`.
    ///
    /// Success:
    /// - establishes Source Identity
    /// - binds run provenance and model identity (one-time)
    /// - marks Source Identity facet `current`
    /// - advances lifecycle to `admitted`
    /// - records diagnostics
    ///
    /// Failure is fail-closed: the run is left unchanged (not falsely Admitted).
    @discardableResult
    static func admit(
        descriptor: GenerationEngine3SourceDescriptor,
        policy: GenerationEngine3AdmissionPolicy = .default,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3AdmissionResult {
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

        // Duplicate / already-bound source rejection (re-admission requires a new run).
        if run.provenance.sourceIdentity != nil || run.canonicalArtwork.identity.hasSourceIdentity {
            let error = GenerationEngine3ContractError(
                domain: .import,
                kind: .illegalMutation,
                detail: "Source identity is already bound; re-admission requires a new Generation Run."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        guard run.lifecycleStage == .sourced else {
            let error = GenerationEngine3ContractError(
                domain: .import,
                kind: .illegalMutation,
                detail: "Admission requires lifecycle stage sourced; found \(run.lifecycleStage.rawValue)."
            )
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)
        }

        switch policy.evaluate(descriptor: descriptor, configuration: run.configuration) {
        case let .rejected(error):
            try recordRejection(
                error,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(error)

        case let .accepted(sourceIdentity, acceptedDescriptor, configurationIdentity):
            // Apply on a working copy so failure cannot leave a false Admitted state.
            var working = run
            do {
                try working.bindSourceIdentity(sourceIdentity)
                try working.transitionFacetPresence(
                    .sourceIdentity,
                    to: .current,
                    by: .import
                )
                try working.transitionLifecycle(to: .admitted)
            } catch {
                let contractError = (error as? GenerationEngine3ContractError) ?? GenerationEngine3ContractError(
                    domain: .import,
                    kind: .contractUnmet,
                    detail: "Admission application failed closed: \(error.localizedDescription)"
                )
                try recordRejection(
                    contractError,
                    using: recorder,
                    diagnostics: &diagnostics,
                    into: &run
                )
                return .rejected(contractError)
            }

            let record = GenerationEngine3SourceAdmissionRecord(
                sourceIdentity: sourceIdentity,
                descriptor: acceptedDescriptor,
                configurationIdentity: configurationIdentity,
                runIdentity: run.runIdentity
            )

            run = working

            let diagnostic = try diagnostics.record(
                using: recorder,
                detail: "Source admitted: \(acceptedDescriptor.sourceKind.rawValue).",
                severity: .info,
                category: .lifecycle,
                metadata: GenerationEngine3DiagnosticMetadata(entries: [
                    "sourceKind": acceptedDescriptor.sourceKind.rawValue,
                    "sourceReference": acceptedDescriptor.sourceReference,
                ])
            )
            try run.appendDiagnostic(diagnostic)

            return .admitted(record)
        }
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
