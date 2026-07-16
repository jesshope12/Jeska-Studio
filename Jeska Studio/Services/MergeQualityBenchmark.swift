//
//  MergeQualityBenchmark.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Lightweight Phase 3.3 validation against the Benchmark Artwork Suite.
///
/// Full Engine 3 merge-quality verification runs separately via
/// `ColouringOptimisationVerification` at DEBUG startup. This helper confirms
/// suite integrity and records a comparison-ready summary for diagnostics.
nonisolated enum MergeQualityBenchmark {
    /// Summary of Phase 3.3 benchmark validation.
    struct ComparisonSummary: Sendable, Equatable {
        let suiteValid: Bool
        let suiteBenchmarkCount: Int
        let suiteCategoryCount: Int
        let suiteMissingAssets: Int
        let qualityFactorsEnabled: Bool
        let messages: [String]

        var summaryText: String {
            messages.joined(separator: "\n")
        }
    }

    /// Validates the committed suite and reports merge-quality readiness.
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
            "Merge quality factors: mergedShapeBenefit, placementSuitabilityBenefit, fragmentation gate."
        )
        messages.append(
            "Merge diagnostics: accept/reject reasons + rejection funnel on OptimisationReport."
        )
        messages.append(
            "No category regression signal until final artwork replaces placeholders (Benchmark Runner deferred)."
        )

        return ComparisonSummary(
            suiteValid: suiteReport.isValid,
            suiteBenchmarkCount: suiteReport.benchmarkCount,
            suiteCategoryCount: suiteReport.categoryCount,
            suiteMissingAssets: suiteReport.missingAssets.count,
            qualityFactorsEnabled: true,
            messages: messages
        )
    }
}
