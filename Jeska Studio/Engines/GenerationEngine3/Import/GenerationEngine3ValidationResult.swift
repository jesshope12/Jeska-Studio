//
//  GenerationEngine3ValidationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — Source Validation outcome.
//
//  Records whether an admitted source provider is structurally suitable to
//  continue into the Generation Engine 3 pipeline. Does not carry decoded
//  imagery, visual evidence, or artwork quality judgements.
//

import Foundation

/// Durable record of a successful Source Validation for one Generation Run.
nonisolated struct GenerationEngine3SourceValidationRecord: Sendable, Hashable, Codable {
    /// Validated Source Identity (unchanged from admission).
    let sourceIdentity: GenerationEngine3SourceIdentity

    /// Format-family of the validated provider.
    let sourceType: GenerationEngine3SourceType

    /// Structured findings produced during validation (empty when none).
    let findings: [GenerationEngine3ValidationFinding]

    /// Configuration posture identity participating in reproducibility.
    let configurationIdentity: GenerationEngine3ConfigurationIdentity

    /// Run that owns this validation.
    let runIdentity: GenerationEngine3RunIdentity

    init(
        sourceIdentity: GenerationEngine3SourceIdentity,
        sourceType: GenerationEngine3SourceType,
        findings: [GenerationEngine3ValidationFinding] = [],
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        runIdentity: GenerationEngine3RunIdentity
    ) {
        self.sourceIdentity = sourceIdentity
        self.sourceType = sourceType
        self.findings = findings
        self.configurationIdentity = configurationIdentity
        self.runIdentity = runIdentity
    }
}

/// Outcome of validating an admitted Source Provider against a Generation Run.
nonisolated enum GenerationEngine3ValidationResult: Sendable, Hashable {
    /// Provider is structurally suitable; Source Identity and CAM unchanged.
    case validated(GenerationEngine3SourceValidationRecord)

    /// Explicit rejection; fail-closed — no facet population or identity mutation.
    case rejected(
        findings: [GenerationEngine3ValidationFinding],
        error: GenerationEngine3ContractError
    )

    var isValidated: Bool {
        if case .validated = self { return true }
        return false
    }

    var record: GenerationEngine3SourceValidationRecord? {
        if case let .validated(record) = self { return record }
        return nil
    }

    var findings: [GenerationEngine3ValidationFinding] {
        switch self {
        case let .validated(record):
            return record.findings
        case let .rejected(findings, _):
            return findings
        }
    }

    var error: GenerationEngine3ContractError? {
        if case let .rejected(_, error) = self { return error }
        return nil
    }

    var blockingFindings: [GenerationEngine3ValidationFinding] {
        findings.filter(\.isBlocking)
    }
}
