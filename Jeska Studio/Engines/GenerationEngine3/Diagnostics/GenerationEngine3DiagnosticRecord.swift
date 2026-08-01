//
//  GenerationEngine3DiagnosticRecord.swift
//  Jeska Studio
//
//  Generation Engine 3 — immutable diagnostic contribution owned by the Generation Run.
//

import Foundation

/// One immutable diagnostic contribution stored by a Generation Run.
///
/// Wraps a structured `GenerationEngine3DiagnosticEvent`. Historical records are
/// never mutated after creation. The run owns the collection and does not
/// interpret diagnostic meaning.
nonisolated struct GenerationEngine3DiagnosticRecord: GenerationEngine3Diagnostics, Sendable, Hashable, Codable {
    /// Structured diagnostic event preserved exactly as recorded.
    let event: GenerationEngine3DiagnosticEvent

    var timestamp: GenerationEngine3DiagnosticTimestamp { event.timestamp }
    var domain: GenerationEngine3Domain { event.domain }
    var runIdentity: GenerationEngine3RunIdentity { event.runIdentity }
    var severity: GenerationEngine3DiagnosticSeverity { event.severity }
    var category: GenerationEngine3DiagnosticCategory { event.category }
    var detail: String { event.detail }
    var metadata: GenerationEngine3DiagnosticMetadata { event.metadata }

    init(event: GenerationEngine3DiagnosticEvent) {
        self.event = event
    }

    /// Convenience constructor for simple contributions without a collector.
    ///
    /// Prefer `GenerationEngine3DiagnosticCollector` when monotonic ordering
    /// across multiple events is required.
    init(
        domain: GenerationEngine3Domain,
        runIdentity: GenerationEngine3RunIdentity,
        detail: String,
        severity: GenerationEngine3DiagnosticSeverity = .info,
        category: GenerationEngine3DiagnosticCategory = .general,
        sequence: UInt64 = 0,
        wallClock: Date? = nil,
        metadata: GenerationEngine3DiagnosticMetadata = .empty
    ) {
        self.event = GenerationEngine3DiagnosticEvent(
            timestamp: GenerationEngine3DiagnosticTimestamp(sequence: sequence, wallClock: wallClock),
            domain: domain,
            runIdentity: runIdentity,
            severity: severity,
            category: category,
            detail: detail,
            metadata: metadata
        )
    }
}
