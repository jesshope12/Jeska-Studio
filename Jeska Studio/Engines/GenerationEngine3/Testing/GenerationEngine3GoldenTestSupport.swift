//
//  GenerationEngine3GoldenTestSupport.swift
//  Jeska Studio
//
//  Generation Engine 3 — generic golden comparison and deterministic encoding support.
//

import Foundation

/// Expected golden reference for a future regression/golden test.
///
/// Generic over any equatable payload. No artwork-specific structure is assumed.
nonisolated struct GenerationEngine3GoldenReference<Value: Equatable & Sendable>: Sendable {
    let identity: GenerationEngine3FixtureIdentity
    let expected: Value

    init(identity: GenerationEngine3FixtureIdentity, expected: Value) {
        self.identity = identity
        self.expected = expected
    }
}

/// Outcome of comparing an actual value against a golden reference.
nonisolated struct GenerationEngine3GoldenComparison<Value: Equatable & Sendable>: Sendable {
    let identity: GenerationEngine3FixtureIdentity
    let expected: Value
    let actual: Value

    var matches: Bool {
        actual == expected
    }
}

/// Golden-test helpers for Engine 3 regression infrastructure.
nonisolated enum GenerationEngine3GoldenTestSupport {
    /// Compares an actual value against a golden reference.
    static func compare<Value: Equatable & Sendable>(
        actual: Value,
        against reference: GenerationEngine3GoldenReference<Value>
    ) -> GenerationEngine3GoldenComparison<Value> {
        GenerationEngine3GoldenComparison(
            identity: reference.identity,
            expected: reference.expected,
            actual: actual
        )
    }

    /// Encodes a value with sorted keys for deterministic golden snapshots.
    ///
    /// This is encoding infrastructure only — it does not write files or datasets.
    static func encodeDeterministic<Value: Encodable>(_ value: Value) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(value)
    }

    /// Decodes a previously encoded golden payload.
    static func decode<Value: Decodable>(
        _ type: Value.Type,
        from data: Data
    ) throws -> Value {
        try JSONDecoder().decode(type, from: data)
    }
}
