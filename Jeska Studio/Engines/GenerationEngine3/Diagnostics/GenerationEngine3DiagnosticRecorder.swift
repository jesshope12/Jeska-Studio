//
//  GenerationEngine3DiagnosticRecorder.swift
//  Jeska Studio
//
//  Generation Engine 3 — domain-scoped factory for structured diagnostic events.
//

import Foundation

/// Produces structured diagnostic events for one subsystem domain and run.
///
/// The recorder preserves subsystem ownership by baking `domain` and
/// `runIdentity` into every event. It does not store events; collectors and the
/// Generation Run own append-only history.
nonisolated struct GenerationEngine3DiagnosticRecorder: Sendable, Hashable {
    /// Owning subsystem domain for events produced by this recorder.
    let domain: GenerationEngine3Domain

    /// Generation Run identity that must own resulting records.
    let runIdentity: GenerationEngine3RunIdentity

    init(domain: GenerationEngine3Domain, runIdentity: GenerationEngine3RunIdentity) {
        self.domain = domain
        self.runIdentity = runIdentity
    }

    /// Creates an immutable diagnostic event with the recorder’s ownership identity.
    func makeEvent(
        detail: String,
        severity: GenerationEngine3DiagnosticSeverity,
        category: GenerationEngine3DiagnosticCategory,
        timestamp: GenerationEngine3DiagnosticTimestamp,
        metadata: GenerationEngine3DiagnosticMetadata = .empty
    ) -> GenerationEngine3DiagnosticEvent {
        GenerationEngine3DiagnosticEvent(
            timestamp: timestamp,
            domain: domain,
            runIdentity: runIdentity,
            severity: severity,
            category: category,
            detail: detail,
            metadata: metadata
        )
    }
}
