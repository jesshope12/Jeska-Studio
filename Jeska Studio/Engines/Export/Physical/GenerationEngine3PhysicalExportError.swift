//
//  GenerationEngine3PhysicalExportError.swift
//  Jeska Studio
//
//  Generation Engine 3 — physical Export Integration fail-closed errors (E3.71).
//
//  Export serialises admitted physical Publication. It does not own palette,
//  regions, geometry, annotations, or physical quality, and it is not a
//  Generation Engine 3 domain case.
//

import Foundation

/// Structured physical Export failure. Diagnostic only — not physical authority.
nonisolated enum GenerationEngine3PhysicalExportFailureReason: String, Sendable, Hashable, Codable, CaseIterable {
    case missingPhysicalPayload
    case publicationNotPhysicallyAdmitted
    case invalidPhysicalQuality
    case qualityLineageMismatch
    case unknownPhysicalPolicy
    case invalidSerialisationContract
}

/// Fail-closed physical Export error.
///
/// Export is downstream of Publication. This type does not add an `export`
/// case to `GenerationEngine3Domain`.
nonisolated struct GenerationEngine3PhysicalExportError: Error, Hashable {
    let reason: GenerationEngine3PhysicalExportFailureReason
    let detail: String
    let publicationError: GenerationEngine3ContractError?

    init(
        reason: GenerationEngine3PhysicalExportFailureReason,
        detail: String,
        publicationError: GenerationEngine3ContractError? = nil
    ) {
        self.reason = reason
        self.detail = detail
        self.publicationError = publicationError
    }
}

extension GenerationEngine3PhysicalExportError: LocalizedError {
    var errorDescription: String? { detail }
}
