//
//  GenerationEngine3BenchmarkHarness.swift
//  Jeska Studio
//
//  Generation Engine 3 — reusable benchmark measurement harness.
//

import Foundation

/// Measures an operation according to a benchmark configuration.
///
/// The harness records timing only. It does not execute generation pipelines or
/// interpret authored artwork. Clock injection supports deterministic tests.
nonisolated struct GenerationEngine3BenchmarkHarness: Sendable {
    let configuration: GenerationEngine3BenchmarkConfiguration

    /// Nanosecond clock used for measurement. Defaults to monotonic uptime.
    private let nowNanoseconds: @Sendable () -> UInt64

    init(
        configuration: GenerationEngine3BenchmarkConfiguration,
        nowNanoseconds: @escaping @Sendable () -> UInt64 = {
            DispatchTime.now().uptimeNanoseconds
        }
    ) {
        self.configuration = configuration
        self.nowNanoseconds = nowNanoseconds
    }

    /// Convenience constructor from a shared benchmark fixture.
    init(
        fixture: GenerationEngine3BenchmarkFixture,
        nowNanoseconds: @escaping @Sendable () -> UInt64 = {
            DispatchTime.now().uptimeNanoseconds
        }
    ) {
        self.init(configuration: fixture.configuration, nowNanoseconds: nowNanoseconds)
    }

    /// Runs warmup iterations, then records elapsed nanoseconds per measured iteration.
    func measure(_ operation: () throws -> Void) rethrows -> GenerationEngine3BenchmarkResult {
        for _ in 0..<configuration.warmupIterationCount {
            try operation()
        }

        var samples: [UInt64] = []
        samples.reserveCapacity(configuration.iterationCount)

        for _ in 0..<configuration.iterationCount {
            let start = nowNanoseconds()
            try operation()
            let end = nowNanoseconds()
            samples.append(end &- start)
        }

        return GenerationEngine3BenchmarkResult(
            configuration: configuration,
            iterationElapsedNanoseconds: samples
        )
    }
}
