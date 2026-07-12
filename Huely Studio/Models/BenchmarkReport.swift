//
//  BenchmarkReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Aggregate validation result for the Benchmark Artwork Suite.
///
/// Analysis-only — never fed into engines or generation. Future phases will
/// extend this report with per-image quality metrics.
nonisolated struct BenchmarkReport: Sendable, Equatable {
    /// Number of entries in the loaded manifest (0 if load failed).
    let benchmarkCount: Int
    /// Distinct categories found in the manifest (0 if load failed).
    let categoryCount: Int
    /// True when the folder structure and all referenced assets are valid.
    let isValid: Bool
    /// Relative paths of missing assets (`Category/filename`), sorted.
    let missingAssets: [String]
    /// Required category folders that are absent, sorted.
    let missingCategories: [String]
    /// Manifest suite version when load succeeded.
    let manifestVersion: String?
    /// Human-readable validation messages, deterministic order.
    let validationMessages: [String]

    /// Convenience status label for diagnostics UI.
    var validationStatusLabel: String {
        if isValid {
            "Valid"
        } else if manifestVersion == nil {
            "Manifest invalid"
        } else {
            "Issues found"
        }
    }

    static let empty = BenchmarkReport(
        benchmarkCount: 0,
        categoryCount: 0,
        isValid: false,
        missingAssets: [],
        missingCategories: [],
        manifestVersion: nil,
        validationMessages: ["Benchmark suite not loaded."]
    )
}
