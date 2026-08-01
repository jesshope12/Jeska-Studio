//
//  GenerationEngine3TestFixture.swift
//  Jeska Studio
//
//  Generation Engine 3 — shared generic test fixture support.
//

import Foundation

/// One shared test fixture carrying an opaque identity and payload.
///
/// Fixtures are intentionally generic. They make no artwork-specific assumptions.
nonisolated struct GenerationEngine3TestFixture<Value: Sendable>: Sendable {
    let identity: GenerationEngine3FixtureIdentity
    let payload: Value

    init(identity: GenerationEngine3FixtureIdentity, payload: Value) {
        self.identity = identity
        self.payload = payload
    }
}

extension GenerationEngine3TestFixture: Equatable where Value: Equatable {}
extension GenerationEngine3TestFixture: Hashable where Value: Hashable {}

/// In-memory catalog of shared test fixtures for deterministic loading.
///
/// Future disk/golden corpora can feed this catalog. This type does not load
/// artwork datasets or perform generation.
nonisolated struct GenerationEngine3TestFixtureCatalog<Value: Sendable>: Sendable {
    private let storage: [GenerationEngine3FixtureIdentity: Value]

    init(_ fixtures: [GenerationEngine3FixtureIdentity: Value] = [:]) {
        self.storage = fixtures
    }

    /// Sorted fixture identities for deterministic enumeration.
    var identities: [GenerationEngine3FixtureIdentity] {
        storage.keys.sorted { $0.rawValue < $1.rawValue }
    }

    var count: Int { storage.count }

    /// Loads a fixture by identity.
    ///
    /// Fails closed when the identity is absent.
    func fixture(
        for identity: GenerationEngine3FixtureIdentity
    ) throws -> GenerationEngine3TestFixture<Value> {
        guard let payload = storage[identity] else {
            throw GenerationEngine3TestingError.missingFixture(identity)
        }
        return GenerationEngine3TestFixture(identity: identity, payload: payload)
    }
}
