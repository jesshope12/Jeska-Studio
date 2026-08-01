//
//  GenerationEngine3BenchmarkResult.swift
//  Jeska Studio
//
//  Generation Engine 3 — recorded benchmark harness result.
//

import Foundation

/// Result of measuring an operation with `GenerationEngine3BenchmarkHarness`.
///
/// Timing values are diagnostic infrastructure only. They are not authorship truth.
nonisolated struct GenerationEngine3BenchmarkResult: Sendable, Hashable, Codable {
    /// Configuration that produced this result.
    let configuration: GenerationEngine3BenchmarkConfiguration

    /// Elapsed nanoseconds for each recorded iteration, in chronological order.
    let iterationElapsedNanoseconds: [UInt64]

    var iterationCount: Int {
        iterationElapsedNanoseconds.count
    }

    var totalElapsedNanoseconds: UInt64 {
        iterationElapsedNanoseconds.reduce(into: 0, +=)
    }

    var meanElapsedNanoseconds: Double {
        guard iterationCount > 0 else { return 0 }
        return Double(totalElapsedNanoseconds) / Double(iterationCount)
    }
}
