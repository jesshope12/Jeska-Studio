//
//  BenchmarkManifest.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic registry of benchmark artwork entries.
///
/// Loaded from `Benchmark Artwork/manifest.json`. Extensible via additional
/// optional fields on entries without breaking older manifests.
nonisolated struct BenchmarkManifest: Sendable, Equatable, Codable {
    /// Suite schema / content version.
    let version: String
    /// Entries sorted by `identifier` for stable iteration.
    let entries: [BenchmarkEntry]

    /// Categories present in the manifest, sorted alphabetically.
    var categories: [String] {
        Array(Set(entries.map(\.category))).sorted()
    }
}

/// One benchmark image described in the suite manifest.
nonisolated struct BenchmarkEntry: Sendable, Equatable, Codable, Identifiable {
    /// Stable unique key (prefer dotted form, e.g. `landscapes.placeholder`).
    let identifier: String
    let displayName: String
    /// Must match a category folder under `Benchmark Artwork/`.
    let category: String
    /// Image file name inside the category folder.
    let filename: String
    /// Expected final palette size guidance (optional).
    let expectedPaletteSize: Int?
    /// Expected difficulty guidance (optional).
    let expectedDifficulty: Difficulty?
    let notes: String?
    /// ISO-8601 calendar date (`YYYY-MM-DD`).
    let creationDate: String
    /// Per-entry version; bump when expectations change.
    let version: String

    var id: String { identifier }

    /// Relative path from the suite root: `Category/filename`.
    var relativeAssetPath: String {
        "\(category)/\(filename)"
    }
}
