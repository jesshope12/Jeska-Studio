//
//  GenerationEngine3SourceValidation.swift
//  Jeska Studio
//
//  Generation Engine 3 — Source Validation (Import boundary).
//
//  Validates that an admitted Source Provider is structurally suitable before
//  the Generation Engine 3 pipeline continues. Produces deterministic findings
//  and records diagnostics.
//
//  Does not decode images, analyse pixels, judge artwork quality, populate
//  Canonical Artwork Model facets, modify Source Identity, or generate artwork.
//

import Foundation

/// Import Source Validation service.
///
/// Evaluates an admitted provider under a validation policy against the
/// Generation Run / Canonical Artwork Model binding. Fail-closed on blocking
/// findings. Does not advance lifecycle or mutate authorship facets.
nonisolated struct GenerationEngine3SourceValidation: GenerationEngine3Subsystem {
    static let domain: GenerationEngine3Domain = .import

    /// Validates `provider` against `run` under `policy`.
    ///
    /// Success:
    /// - confirms structural suitability of the admitted source
    /// - preserves Source Identity and Canonical Artwork Model state
    /// - records diagnostics
    ///
    /// Failure is fail-closed:
    /// - returns structured findings and a contract error
    /// - does not mutate Source Identity, facets, or lifecycle
    @discardableResult
    static func validate(
        provider: some GenerationEngine3SourceProvider,
        policy: GenerationEngine3ValidationPolicy = .default,
        against run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3ValidationResult {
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

        let findings = policy.evaluate(provider: provider, against: run)
        let blocking = findings.filter(\.isBlocking)

        if !blocking.isEmpty {
            let error = GenerationEngine3ContractError(
                domain: .import,
                kind: .contractUnmet,
                detail: blocking[0].detail
            )
            try recordRejection(
                error,
                findings: blocking,
                using: recorder,
                diagnostics: &diagnostics,
                into: &run
            )
            return .rejected(findings: findings, error: error)
        }

        let record = GenerationEngine3SourceValidationRecord(
            sourceIdentity: provider.sourceIdentity,
            sourceType: provider.sourceType,
            findings: findings,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity
        )

        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: "Source validated: \(provider.sourceType.rawValue).",
            severity: .info,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "sourceType": provider.sourceType.rawValue,
                "sourceReference": provider.metadata.sourceReference,
                "findingCount": String(findings.count),
            ])
        )
        try run.appendDiagnostic(diagnostic)

        return .validated(record)
    }

    // MARK: - Private

    private static func recordRejection(
        _ error: GenerationEngine3ContractError,
        findings: [GenerationEngine3ValidationFinding],
        using recorder: GenerationEngine3DiagnosticRecorder,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        into run: inout GenerationEngine3Run
    ) throws {
        let kinds = findings.map(\.kind.rawValue).joined(separator: ",")
        let diagnostic = try diagnostics.record(
            using: recorder,
            detail: error.detail,
            severity: .error,
            category: .contract,
            metadata: GenerationEngine3DiagnosticMetadata(entries: [
                "failureKind": error.kind.rawValue,
                "findingKinds": kinds,
                "blockingFindingCount": String(findings.count),
            ])
        )
        try run.appendDiagnostic(diagnostic)
    }
}
