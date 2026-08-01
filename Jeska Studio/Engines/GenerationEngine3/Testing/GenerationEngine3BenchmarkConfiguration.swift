//
//  GenerationEngine3BenchmarkConfiguration.swift
//  Jeska Studio
//
//  Generation Engine 3 — benchmark harness configuration.
//

import Foundation

/// Configuration for an Engine 3 benchmark harness run.
///
/// Configuration is infrastructure only. It does not describe artwork content or
/// generation algorithms.
nonisolated struct GenerationEngine3BenchmarkConfiguration: Sendable, Hashable, Codable {
    /// Stable identity of this benchmark configuration.
    let identity: GenerationEngine3FixtureIdentity

    /// Measured iterations to record.
    let iterationCount: Int

    /// Unrecorded warmup iterations executed before measurement.
    let warmupIterationCount: Int

    /// Creates a benchmark configuration.
    ///
    /// Fails closed when iteration counts are not usable.
    init(
        identity: GenerationEngine3FixtureIdentity,
        iterationCount: Int,
        warmupIterationCount: Int = 0
    ) throws {
        guard iterationCount > 0 else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Benchmark configuration requires iterationCount > 0."
            )
        }
        guard warmupIterationCount >= 0 else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Benchmark configuration requires warmupIterationCount >= 0."
            )
        }
        self.identity = identity
        self.iterationCount = iterationCount
        self.warmupIterationCount = warmupIterationCount
    }
}
