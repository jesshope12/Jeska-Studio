//
//  GenerationEngine3RunTiming.swift
//  Jeska Studio
//
//  Generation Engine 3 — Generation Run timing (diagnostic execution state).
//

import Foundation

/// Wall-clock timing for one Generation Run.
///
/// Timing is diagnostic execution state only. It must never become authorship
/// truth or affect deterministic authored outcomes.
nonisolated struct GenerationEngine3RunTiming: Sendable, Hashable {
    /// Instant the run was marked started, if recorded.
    var startedAt: Date?

    /// Instant the run was marked ended, if recorded.
    var endedAt: Date?

    init(startedAt: Date? = nil, endedAt: Date? = nil) {
        self.startedAt = startedAt
        self.endedAt = endedAt
    }

    /// Elapsed seconds between start and end when both are present.
    var elapsedSeconds: TimeInterval? {
        guard let startedAt, let endedAt else { return nil }
        return endedAt.timeIntervalSince(startedAt)
    }
}
