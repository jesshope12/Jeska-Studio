//
//  GenerationEngine3RepeatabilityTestSupport.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic repeatability test support.
//

import Foundation

/// Configuration for a repeatability evaluation.
nonisolated struct GenerationEngine3RepeatabilityConfiguration: Sendable, Hashable, Codable {
    /// Number of times to execute the operation.
    let iterationCount: Int

    /// Creates a repeatability configuration.
    ///
    /// Fails closed when iteration count is not usable.
    init(iterationCount: Int) throws {
        guard iterationCount > 0 else {
            throw GenerationEngine3TestingError.invalidConfiguration(
                "Repeatability configuration requires iterationCount > 0."
            )
        }
        self.iterationCount = iterationCount
    }
}

/// Result of repeating an operation and checking sample equality.
nonisolated struct GenerationEngine3RepeatabilityResult<Value: Equatable & Sendable>: Sendable {
    let samples: [Value]

    /// True when every sample equals the first sample.
    var isDeterministic: Bool {
        guard let first = samples.first else { return true }
        return samples.allSatisfy { $0 == first }
    }

    var representativeValue: Value? {
        samples.first
    }
}

/// Repeatability helpers for Engine 3 determinism regression infrastructure.
nonisolated enum GenerationEngine3RepeatabilityTestSupport {
    /// Executes an operation repeatedly and reports whether all samples match.
    static func evaluate<Value: Equatable & Sendable>(
        configuration: GenerationEngine3RepeatabilityConfiguration,
        operation: () throws -> Value
    ) rethrows -> GenerationEngine3RepeatabilityResult<Value> {
        var samples: [Value] = []
        samples.reserveCapacity(configuration.iterationCount)
        for _ in 0..<configuration.iterationCount {
            samples.append(try operation())
        }
        return GenerationEngine3RepeatabilityResult(samples: samples)
    }
}
