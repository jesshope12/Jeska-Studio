//
//  GenerationEngine3DiagnosticCollector.swift
//  Jeska Studio
//
//  Generation Engine 3 — append-only collector for structured diagnostics.
//

import Foundation

/// Append-only collector of structured diagnostic records for one Generation Run.
///
/// Assigns monotonic timestamps, preserves chronological order, and never mutates
/// historical records. The Generation Run remains the authoritative owner once
/// records are appended to it.
nonisolated struct GenerationEngine3DiagnosticCollector: Sendable, Hashable {
    /// Run identity this collector may accept contributions for.
    let runIdentity: GenerationEngine3RunIdentity

    /// Chronological append-only records collected so far.
    private(set) var records: [GenerationEngine3DiagnosticRecord]

    private var nextSequence: UInt64

    init(runIdentity: GenerationEngine3RunIdentity) {
        self.runIdentity = runIdentity
        self.records = []
        self.nextSequence = 0
    }

    /// Number of collected records.
    var count: Int { records.count }

    /// Records a structured diagnostic via a domain-scoped recorder.
    ///
    /// Rejects recorders bound to a different run identity.
    @discardableResult
    mutating func record(
        using recorder: GenerationEngine3DiagnosticRecorder,
        detail: String,
        severity: GenerationEngine3DiagnosticSeverity,
        category: GenerationEngine3DiagnosticCategory,
        wallClock: Date? = nil,
        metadata: GenerationEngine3DiagnosticMetadata = .empty
    ) throws -> GenerationEngine3DiagnosticRecord {
        guard recorder.runIdentity == runIdentity else {
            throw GenerationEngine3ContractError(
                domain: recorder.domain,
                kind: .ownershipViolation,
                detail: "Diagnostic recorder run identity does not match collector run identity."
            )
        }

        let timestamp = GenerationEngine3DiagnosticTimestamp(
            sequence: nextSequence,
            wallClock: wallClock
        )
        nextSequence += 1

        let event = recorder.makeEvent(
            detail: detail,
            severity: severity,
            category: category,
            timestamp: timestamp,
            metadata: metadata
        )
        let record = GenerationEngine3DiagnosticRecord(event: event)
        records.append(record)
        return record
    }

    /// Appends all collected records into a Generation Run in chronological order.
    ///
    /// Does not clear or mutate collector history.
    func append(to run: inout GenerationEngine3Run) throws {
        guard run.runIdentity == runIdentity else {
            throw GenerationEngine3ContractError(
                domain: records.first?.domain ?? .import,
                kind: .ownershipViolation,
                detail: "Diagnostic collector run identity does not match Generation Run identity."
            )
        }
        for record in records {
            try run.appendDiagnostic(record)
        }
    }
}
