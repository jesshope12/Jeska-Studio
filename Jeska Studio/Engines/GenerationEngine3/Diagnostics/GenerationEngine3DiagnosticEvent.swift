//
//  GenerationEngine3DiagnosticEvent.swift
//  Jeska Studio
//
//  Generation Engine 3 — structured diagnostic event produced by subsystems.
//

import Foundation

/// Structured diagnostic event for Generation Engine 3.
///
/// Events are immutable execution records. They are independent of presentation
/// (console, UI, telemetry) and must never become authorship truth.
nonisolated struct GenerationEngine3DiagnosticEvent: GenerationEngine3Diagnostics, Sendable, Hashable, Codable {
    let timestamp: GenerationEngine3DiagnosticTimestamp
    let domain: GenerationEngine3Domain
    let runIdentity: GenerationEngine3RunIdentity
    let severity: GenerationEngine3DiagnosticSeverity
    let category: GenerationEngine3DiagnosticCategory
    let detail: String
    let metadata: GenerationEngine3DiagnosticMetadata

    init(
        timestamp: GenerationEngine3DiagnosticTimestamp,
        domain: GenerationEngine3Domain,
        runIdentity: GenerationEngine3RunIdentity,
        severity: GenerationEngine3DiagnosticSeverity,
        category: GenerationEngine3DiagnosticCategory,
        detail: String,
        metadata: GenerationEngine3DiagnosticMetadata = .empty
    ) {
        self.timestamp = timestamp
        self.domain = domain
        self.runIdentity = runIdentity
        self.severity = severity
        self.category = category
        self.detail = detail
        self.metadata = metadata
    }
}
