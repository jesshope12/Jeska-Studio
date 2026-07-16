//
//  ColourCompatibilityCalibrationReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Side-by-side snapshot of one compatibility strategy for A/B diagnostics.
nonisolated struct ColourCompatibilityStrategySnapshot: Sendable, Equatable {
    let strategy: ColourCompatibilityStrategy
    let averageCompatibility: Double
    let averageAcceptedCompatibility: Double
    let averageRejectedCompatibility: Double
    let lowestCompatibility: Double
    let highestCompatibility: Double
    let zeroCompatibilityShare: Double
    let histogram: [ColourCompatibilityHistogramBand]
    let categoryCounts: [ColourCompatibilityCategoryCount]

    static func from(
        strategy: ColourCompatibilityStrategy,
        statistics: ColourCompatibilityStatistics
    ) -> ColourCompatibilityStrategySnapshot {
        let zeroBand = statistics.histogram.last { abs($0.lowerBound) < .ulpOfOne }
        let zeroShare: Double
        if statistics.totalCandidates > 0, let zeroBand {
            // Approximate near-zero share from the 0.00–0.10 band plus exact zeros
            // is handled by callers; here use lowest-band share as a proxy when needed.
            zeroShare = Double(zeroBand.totalCount) / Double(statistics.totalCandidates)
        } else {
            zeroShare = 0
        }
        return ColourCompatibilityStrategySnapshot(
            strategy: strategy,
            averageCompatibility: statistics.averageCompatibility,
            averageAcceptedCompatibility: statistics.averageAcceptedCompatibility,
            averageRejectedCompatibility: statistics.averageRejectedCompatibility,
            lowestCompatibility: statistics.lowestCompatibility,
            highestCompatibility: statistics.highestCompatibility,
            zeroCompatibilityShare: zeroShare,
            histogram: statistics.histogram,
            categoryCounts: statistics.categoryCounts
        )
    }
}

/// Developer-facing calibration observations for colour compatibility.
///
/// Contains observations only — never modifies thresholds or scoring.
nonisolated struct ColourCompatibilityCalibrationReport: Sendable, Equatable {
    let activeStrategy: ColourCompatibilityStrategy
    let averageAcceptedCompatibility: Double
    let averageRejectedCompatibility: Double
    /// Suggested lower bound for future threshold exploration (observation only).
    let suggestedThresholdRangeLower: Double
    /// Suggested upper bound for future threshold exploration (observation only).
    let suggestedThresholdRangeUpper: Double
    /// True when a large share of candidates sit at or near zero compatibility.
    let clusteredNearZero: Bool
    /// True when scored compatibility matches the active strategy formula.
    let normalisationAppearsCorrect: Bool
    /// Human-readable observation bullets for the diagnostics panel / console.
    let observations: [String]
    /// Share of candidates with compatibility == 0 (0…1) under the active strategy.
    let zeroCompatibilityShare: Double
    /// Current `maximumPaletteDistance` used during the run.
    let maximumPaletteDistance: Int
    /// Legacy linear A/B snapshot (compatibility values only; accept/reject from active run).
    let legacySnapshot: ColourCompatibilityStrategySnapshot
    /// Perceptual calibrated A/B snapshot.
    let perceptualSnapshot: ColourCompatibilityStrategySnapshot

    static let empty = ColourCompatibilityCalibrationReport(
        activeStrategy: .legacyLinear,
        averageAcceptedCompatibility: 0,
        averageRejectedCompatibility: 0,
        suggestedThresholdRangeLower: 0,
        suggestedThresholdRangeUpper: 0,
        clusteredNearZero: false,
        normalisationAppearsCorrect: true,
        observations: ["No colour-compatibility samples were recorded."],
        zeroCompatibilityShare: 0,
        maximumPaletteDistance: 0,
        legacySnapshot: .from(strategy: .legacyLinear, statistics: .empty),
        perceptualSnapshot: .from(strategy: .perceptualCalibrated, statistics: .empty)
    )

    /// Builds an observation-only calibration summary from analysed samples.
    static func generating(
        samples: [ColourCompatibilitySample],
        statistics: ColourCompatibilityStatistics,
        maximumPaletteDistance: Int,
        activeStrategy: ColourCompatibilityStrategy = .legacyLinear
    ) -> ColourCompatibilityCalibrationReport {
        let legacyStats = ColourCompatibilityStatistics.aggregating(
            samples,
            compatibility: \.legacyCompatibility
        )
        let perceptualStats = ColourCompatibilityStatistics.aggregating(
            samples,
            compatibility: \.perceptualCompatibility
        )
        let legacySnapshot = snapshot(
            strategy: .legacyLinear,
            statistics: legacyStats,
            samples: samples,
            keyPath: \.legacyCompatibility
        )
        let perceptualSnapshot = snapshot(
            strategy: .perceptualCalibrated,
            statistics: perceptualStats,
            samples: samples,
            keyPath: \.perceptualCompatibility
        )

        guard !samples.isEmpty else {
            return ColourCompatibilityCalibrationReport(
                activeStrategy: activeStrategy,
                averageAcceptedCompatibility: 0,
                averageRejectedCompatibility: 0,
                suggestedThresholdRangeLower: 0,
                suggestedThresholdRangeUpper: 0,
                clusteredNearZero: false,
                normalisationAppearsCorrect: true,
                observations: ["No colour-compatibility samples were recorded."],
                zeroCompatibilityShare: 0,
                maximumPaletteDistance: maximumPaletteDistance,
                legacySnapshot: legacySnapshot,
                perceptualSnapshot: perceptualSnapshot
            )
        }

        let zeroCount = samples.filter { $0.normalisedCompatibility == 0 }.count
        let zeroShare = Double(zeroCount) / Double(samples.count)
        let clusteredNearZero = zeroShare >= 0.40

        let normalisationAppearsCorrect = samples.allSatisfy { sample in
            ColourCompatibilityAnalyzer.normalisationMatchesScore(sample)
        }

        let acceptedCompat = statistics.averageAcceptedCompatibility
        let rejectedCompat = statistics.averageRejectedCompatibility

        let suggestedLower: Double
        let suggestedUpper: Double
        if acceptedCompat > 0, rejectedCompat >= 0 {
            suggestedLower = min(acceptedCompat, max(rejectedCompat, 0.05))
            suggestedUpper = max(acceptedCompat, min(acceptedCompat + 0.15, 1.0))
        } else if acceptedCompat > 0 {
            suggestedLower = max(acceptedCompat - 0.15, 0.05)
            suggestedUpper = acceptedCompat
        } else {
            suggestedLower = 0.05
            suggestedUpper = 0.35
        }

        var observations: [String] = []
        observations.append("Active strategy: \(activeStrategy.displayName)")
        observations.append(
            String(
                format: "Active — avg %.3f · accepted %.3f · rejected %.3f",
                statistics.averageCompatibility,
                acceptedCompat,
                rejectedCompat
            )
        )
        observations.append(
            String(
                format: "Legacy Linear — avg %.3f · accepted %.3f · rejected %.3f · zero-band %.0f%%",
                legacySnapshot.averageCompatibility,
                legacySnapshot.averageAcceptedCompatibility,
                legacySnapshot.averageRejectedCompatibility,
                legacySnapshot.zeroCompatibilityShare * 100
            )
        )
        observations.append(
            String(
                format: "Perceptual Calibrated — avg %.3f · accepted %.3f · rejected %.3f · zero-band %.0f%%",
                perceptualSnapshot.averageCompatibility,
                perceptualSnapshot.averageAcceptedCompatibility,
                perceptualSnapshot.averageRejectedCompatibility,
                perceptualSnapshot.zeroCompatibilityShare * 100
            )
        )
        observations.append(
            String(
                format: "RGB distance — average %.1f · median %.1f (budget D ≤ %d)",
                statistics.averageRGBDistance,
                statistics.medianRGBDistance,
                maximumPaletteDistance
            )
        )

        if clusteredNearZero {
            observations.append(
                String(
                    format: "Active compatibility is clustered near zero (%.0f%% at 0.00).",
                    zeroShare * 100
                )
            )
        } else {
            observations.append(
                String(
                    format: "Active compatibility is not heavily clustered at zero (%.0f%% at 0.00).",
                    zeroShare * 100
                )
            )
        }

        let lift = perceptualSnapshot.averageCompatibility - legacySnapshot.averageCompatibility
        observations.append(
            String(
                format: "Perceptual vs Legacy average compatibility delta: %+.3f (observation only — regenerate with each strategy to compare merge outcomes).",
                lift
            )
        )

        if normalisationAppearsCorrect {
            observations.append(
                "Score normalisation matches the active strategy formula for every sample."
            )
        } else {
            observations.append(
                "Normalisation mismatch detected — scored compatibility diverges from the active strategy formula."
            )
        }

        let veryPoor = statistics.categoryCounts.first { $0.category == .veryPoor }?.percentage ?? 0
        let excellent = statistics.categoryCounts.first { $0.category == .excellent }?.percentage ?? 0
        observations.append(
            String(
                format: "Active category mix — Excellent %.0f%% · Very Poor %.0f%%",
                excellent,
                veryPoor
            )
        )

        observations.append(
            String(
                format: "Suggested threshold exploration range (observation only): %.2f–%.2f — do not apply automatically.",
                suggestedLower,
                suggestedUpper
            )
        )
        observations.append(
            "No automatic strategy recommendation — regenerate the same image under each strategy to judge puzzle quality."
        )

        return ColourCompatibilityCalibrationReport(
            activeStrategy: activeStrategy,
            averageAcceptedCompatibility: acceptedCompat,
            averageRejectedCompatibility: rejectedCompat,
            suggestedThresholdRangeLower: suggestedLower,
            suggestedThresholdRangeUpper: suggestedUpper,
            clusteredNearZero: clusteredNearZero,
            normalisationAppearsCorrect: normalisationAppearsCorrect,
            observations: observations,
            zeroCompatibilityShare: zeroShare,
            maximumPaletteDistance: maximumPaletteDistance,
            legacySnapshot: legacySnapshot,
            perceptualSnapshot: perceptualSnapshot
        )
    }

    private static func snapshot(
        strategy: ColourCompatibilityStrategy,
        statistics: ColourCompatibilityStatistics,
        samples: [ColourCompatibilitySample],
        keyPath: KeyPath<ColourCompatibilitySample, Double>
    ) -> ColourCompatibilityStrategySnapshot {
        let zeroCount = samples.filter { $0[keyPath: keyPath] == 0 }.count
        let zeroShare = samples.isEmpty ? 0 : Double(zeroCount) / Double(samples.count)
        return ColourCompatibilityStrategySnapshot(
            strategy: strategy,
            averageCompatibility: statistics.averageCompatibility,
            averageAcceptedCompatibility: statistics.averageAcceptedCompatibility,
            averageRejectedCompatibility: statistics.averageRejectedCompatibility,
            lowestCompatibility: statistics.lowestCompatibility,
            highestCompatibility: statistics.highestCompatibility,
            zeroCompatibilityShare: zeroShare,
            histogram: statistics.histogram,
            categoryCounts: statistics.categoryCounts
        )
    }
}
