//
//  GenerationEngine3FixtureIdentity.swift
//  Jeska Studio
//
//  Generation Engine 3 — opaque identity for shared test/benchmark fixtures.
//

import Foundation

/// Stable identity of a shared Engine 3 test or benchmark fixture.
///
/// Identities are opaque. They do not encode artwork meaning or generation behaviour.
nonisolated struct GenerationEngine3FixtureIdentity: Hashable, Sendable, Codable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
