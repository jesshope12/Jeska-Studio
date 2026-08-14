//
//  GenerationEngine3PhysicalQualityValidationResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — authoritative physical quality validation result.
//
//  The structured result is the authority. Diagnostics explain failures.
//  This type does not publish, export, mutate physical inputs, or decide
//  semantic Quality Validation readiness.
//

import Foundation

/// Authoritative outcome of one Physical Quality Validation pass.
nonisolated struct GenerationEngine3PhysicalQualityValidationResult: Sendable, Hashable {
    let outcome: GenerationEngine3PhysicalQualityOutcome
    let policy: GenerationEngine3PhysicalQualityPolicy
    let passIdentity: GenerationEngine3PhysicalQualityPassIdentity
    let runIdentity: GenerationEngine3RunIdentity?
    let configurationIdentity: GenerationEngine3ConfigurationIdentity?
    let lineage: GenerationEngine3PhysicalQualityLineage
    let measurements: GenerationEngine3PhysicalQualityMeasurements
    let failures: [GenerationEngine3PhysicalQualityDiagnostic]
    let failureTallies: [GenerationEngine3PhysicalQualityFailureTally]

    var isValid: Bool { outcome == .valid }

    var isInvalid: Bool { outcome == .invalid }
}
