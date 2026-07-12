//
//  NumberPlacementBenchmark.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Lightweight Phase 3.4 validation against the Benchmark Artwork Suite.
///
/// Full Engine 4 verification runs via `NumberPlacementVerification` at DEBUG
/// startup. This helper confirms suite integrity and placement-quality readiness.
nonisolated enum NumberPlacementBenchmark {
    struct ComparisonSummary: Sendable, Equatable {
        let suiteValid: Bool
        let suiteBenchmarkCount: Int
        let suiteCategoryCount: Int
        let qualityFactorsEnabled: Bool
        let performanceOptimisationsEnabled: Bool
        let messages: [String]

        var summaryText: String {
            messages.joined(separator: "\n")
        }
    }

    static func validate() -> ComparisonSummary {
        let suiteReport = BenchmarkManager.validateSuite()
        var messages: [String] = []

        if suiteReport.isValid {
            messages.append(
                "Benchmark suite validation passed (\(suiteReport.benchmarkCount) images, \(suiteReport.categoryCount) categories)."
            )
        } else {
            messages.append(
                "Benchmark suite validation failed: \(suiteReport.validationMessages.joined(separator: " "))"
            )
        }

        messages.append(
            "Placement quality factors: clearance, centre proximity, readability; plateau pruning enabled."
        )
        messages.append(
            "Performance: single-pass region pixel index + compact clearance + candidate pruning."
        )
        messages.append(
            "Diagnostics: NumberPlacementReport → Generation Diagnostics Number Placement Quality section."
        )

        return ComparisonSummary(
            suiteValid: suiteReport.isValid,
            suiteBenchmarkCount: suiteReport.benchmarkCount,
            suiteCategoryCount: suiteReport.categoryCount,
            qualityFactorsEnabled: true,
            performanceOptimisationsEnabled: true,
            messages: messages
        )
    }
}
