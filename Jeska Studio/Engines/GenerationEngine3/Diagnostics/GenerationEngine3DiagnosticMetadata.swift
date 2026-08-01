//
//  GenerationEngine3DiagnosticMetadata.swift
//  Jeska Studio
//
//  Generation Engine 3 — structured diagnostic metadata.
//

import Foundation

/// Opaque structured metadata attached to a diagnostic event.
///
/// Metadata supports future tooling and export. Values are deterministic
/// strings only. Metadata is immutable after construction.
nonisolated struct GenerationEngine3DiagnosticMetadata: Sendable, Hashable, Codable {
    /// Key/value pairs preserved exactly as supplied.
    let entries: [String: String]

    static let empty = GenerationEngine3DiagnosticMetadata(entries: [:])

    init(entries: [String: String] = [:]) {
        self.entries = entries
    }

    subscript(key: String) -> String? {
        entries[key]
    }

    /// Keys sorted for deterministic enumeration by future exporters/tooling.
    var sortedKeys: [String] {
        entries.keys.sorted()
    }
}
