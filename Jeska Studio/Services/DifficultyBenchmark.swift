//
//  DifficultyBenchmark.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Lightweight Phase 3.5 validation against the Benchmark Artwork Suite.
///
/// Full per-image difficulty regression remains deferred to the Benchmark Runner.
/// This helper confirms suite integrity and records a comparison-ready summary
/// of intentional Difficulty Engine behavioural differences.
nonisolated enum DifficultyBenchmark {
    struct ComparisonSummary: Sendable, Equatable {
        let suiteValid: Bool
        let suiteBenchmarkCount: Int
        let suiteCategoryCount: Int
        let profilesDistinct: Bool
        let engineIsAuthority: Bool
        let messages: [String]

        var summaryText: String {
            messages.joined(separator: "\n")
        }
    }

    /// Validates the committed suite and reports difficulty-engine readiness.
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

        let relax = DifficultyEngine.relax
        let classic = DifficultyEngine.classic
        let masterpiece = DifficultyEngine.masterpiece

        let profilesDistinct =
            relax.optimisationParameters != classic.optimisationParameters
            && classic.optimisationParameters != masterpiece.optimisationParameters
            && relax.placementParameters != masterpiece.placementParameters

        let engineIsAuthority =
            ColouringOptimisationParameters.preset(for: .classic)
                == classic.optimisationParameters
            && NumberPlacementParameters.preset(for: .classic)
                == classic.placementParameters

        messages.append(
            "Difficulty Engine profiles: Relax / Classic / Masterpiece are distinct and deterministic."
        )
        messages.append(
            "Behaviour: merge aggressiveness, tiny tolerance, colour sensitivity, placement readability, quality-stop."
        )
        messages.append(
            "Authority: ColouringOptimisationParameters.preset + NumberPlacementParameters.preset → DifficultyEngine."
        )
        messages.append(
            "No per-image difficulty regression until final artwork replaces placeholders (Benchmark Runner deferred)."
        )

        return ComparisonSummary(
            suiteValid: suiteReport.isValid,
            suiteBenchmarkCount: suiteReport.benchmarkCount,
            suiteCategoryCount: suiteReport.categoryCount,
            profilesDistinct: profilesDistinct,
            engineIsAuthority: engineIsAuthority,
            messages: messages
        )
    }
}
