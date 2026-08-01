//
//  GenerationEngine3DiagnosticRecord.swift
//  Jeska Studio
//
//  Generation Engine 3 — diagnostic contribution owned by the Generation Run.
//

import Foundation

/// One diagnostic contribution from a subsystem to a Generation Run.
///
/// The Generation Run owns the collection. Subsystems contribute records.
/// The run does not interpret diagnostic meaning.
nonisolated struct GenerationEngine3DiagnosticRecord: GenerationEngine3Diagnostics, Sendable, Hashable {
    let domain: GenerationEngine3Domain
    let runIdentity: GenerationEngine3RunIdentity
    let detail: String

    init(
        domain: GenerationEngine3Domain,
        runIdentity: GenerationEngine3RunIdentity,
        detail: String
    ) {
        self.domain = domain
        self.runIdentity = runIdentity
        self.detail = detail
    }
}
