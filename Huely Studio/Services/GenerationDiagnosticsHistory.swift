//
//  GenerationDiagnosticsHistory.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// In-memory ring of recent generation diagnostics for side-by-side comparison.
///
/// Not persisted — lives only for the lifetime of the running app.
enum GenerationDiagnosticsHistory {
    /// Maximum completed runs retained.
    static let maxEntries = 10
}

/// One completed generation retained for the Recent Generations list.
struct GenerationDiagnosticsHistoryEntry: Identifiable, Sendable, Equatable {
    let id: UUID
    let timestamp: Date
    let diagnostics: GenerationDiagnostics

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        diagnostics: GenerationDiagnostics
    ) {
        self.id = id
        self.timestamp = timestamp
        self.diagnostics = diagnostics
    }

    // MARK: - Required history fields

    var imageWidth: Int { diagnostics.imageWidth }
    var imageHeight: Int { diagnostics.imageHeight }

    /// Total generation time (sum of Load + every pipeline stage).
    var totalGenerationSeconds: TimeInterval { diagnostics.sumOfStageSeconds }

    var sumOfStageSeconds: TimeInterval { diagnostics.sumOfStageSeconds }
    var wallClockTotalSeconds: TimeInterval { diagnostics.wallClockTotalSeconds }
    var differenceSeconds: TimeInterval { diagnostics.timingDifferenceSeconds }

    var initialRegionCount: Int { diagnostics.initialRegionCount }
    var finalRegionCount: Int { diagnostics.finalRegionCount }
    var candidatesEvaluated: Int { diagnostics.candidatesEvaluated }
    var candidatesMerged: Int { diagnostics.candidatesMerged }
}

extension Array where Element == GenerationDiagnosticsHistoryEntry {
    /// Inserts `entry` at the front and drops the oldest when over the limit.
    mutating func prependCapped(
        _ entry: GenerationDiagnosticsHistoryEntry,
        limit: Int = GenerationDiagnosticsHistory.maxEntries
    ) {
        insert(entry, at: 0)
        if count > limit {
            removeLast(count - limit)
        }
    }
}
