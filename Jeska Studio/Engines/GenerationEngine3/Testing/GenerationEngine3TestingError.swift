//
//  GenerationEngine3TestingError.swift
//  Jeska Studio
//
//  Generation Engine 3 — fail-closed errors for test/benchmark infrastructure.
//

import Foundation

/// Fail-closed errors for Engine 3 testing and benchmarking infrastructure.
///
/// These errors are infrastructure-only. They are not authorship diagnostics and
/// do not write Canonical Artwork Model meaning.
nonisolated enum GenerationEngine3TestingError: Error, Sendable, Equatable {
    /// A requested fixture identity was not present in a catalog.
    case missingFixture(GenerationEngine3FixtureIdentity)

    /// A configuration value was not usable for testing/benchmarking.
    case invalidConfiguration(String)

    /// Repeated measurement iterations produced inconsistent authoritative results.
    case nonDeterministicResult(String)
}
