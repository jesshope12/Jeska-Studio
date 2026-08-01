//
//  GenerationEngine3DiagnosticTimestamp.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic diagnostic ordering timestamp.
//

import Foundation

/// Timestamp for a Generation Engine 3 diagnostic event.
///
/// Ordering is defined by monotonic `sequence` assigned by the collector.
/// Optional wall-clock time may be supplied by the caller for tooling; it is
/// never auto-generated here, preserving deterministic record production.
nonisolated struct GenerationEngine3DiagnosticTimestamp: Sendable, Hashable, Codable, Comparable {
    /// Monotonic sequence within a collector for deterministic chronology.
    let sequence: UInt64

    /// Optional caller-supplied wall-clock instant for future tooling/export.
    let wallClock: Date?

    init(sequence: UInt64, wallClock: Date? = nil) {
        self.sequence = sequence
        self.wallClock = wallClock
    }

    static func < (
        lhs: GenerationEngine3DiagnosticTimestamp,
        rhs: GenerationEngine3DiagnosticTimestamp
    ) -> Bool {
        lhs.sequence < rhs.sequence
    }
}
