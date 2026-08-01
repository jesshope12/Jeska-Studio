//
//  GenerationEngine3BenchmarkFixture.swift
//  Jeska Studio
//
//  Generation Engine 3 — shared generic benchmark fixture support.
//

import Foundation

/// Shared benchmark fixture binding an identity to a harness configuration.
///
/// Fixtures do not embed artwork datasets or generation behaviour.
nonisolated struct GenerationEngine3BenchmarkFixture: Sendable, Hashable {
    let identity: GenerationEngine3FixtureIdentity
    let configuration: GenerationEngine3BenchmarkConfiguration

    init(identity: GenerationEngine3FixtureIdentity, configuration: GenerationEngine3BenchmarkConfiguration) {
        self.identity = identity
        self.configuration = configuration
    }
}

/// In-memory catalog of shared benchmark fixtures.
nonisolated struct GenerationEngine3BenchmarkFixtureCatalog: Sendable {
    private let storage: [GenerationEngine3FixtureIdentity: GenerationEngine3BenchmarkConfiguration]

    init(_ fixtures: [GenerationEngine3FixtureIdentity: GenerationEngine3BenchmarkConfiguration] = [:]) {
        self.storage = fixtures
    }

    /// Sorted fixture identities for deterministic enumeration.
    var identities: [GenerationEngine3FixtureIdentity] {
        storage.keys.sorted { $0.rawValue < $1.rawValue }
    }

    var count: Int { storage.count }

    /// Loads a benchmark fixture by identity.
    ///
    /// Fails closed when the identity is absent.
    func fixture(
        for identity: GenerationEngine3FixtureIdentity
    ) throws -> GenerationEngine3BenchmarkFixture {
        guard let configuration = storage[identity] else {
            throw GenerationEngine3TestingError.missingFixture(identity)
        }
        return GenerationEngine3BenchmarkFixture(identity: identity, configuration: configuration)
    }
}
