//
//  ColourCompatibilityCalibrationReport.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Developer-facing calibration observations for colour compatibility.
///
/// Contains observations only — never modifies thresholds or scoring.
nonisolated struct ColourCompatibilityCalibrationReport: Sendable, Equatable {
    let averageAcceptedCompatibility: Double
    let averageRejectedCompatibility: Double
    /// Suggested lower bound for future threshold exploration (observation only).
    let suggestedThresholdRangeLower: Double
    /// Suggested upper bound for future threshold exploration (observation only).
    let suggestedThresholdRangeUpper: Double
    /// True when a large share of candidates sit at or near zero compatibility.
    let clusteredNearZero: Bool
    /// True when scored compatibility matches the RGB-distance normalisation formula.
    let normalisationAppearsCorrect: Bool
    /// Human-readable observation bullets for the diagnostics panel / console.
    let observations: [String]
    /// Share of candidates with compatibility == 0 (0…1).
    let zeroCompatibilityShare: Double
    /// Current `maximumPaletteDistance` used during the run.
    let maximumPaletteDistance: Int

    static let empty = ColourCompatibilityCalibrationReport(
        averageAcceptedCompatibility: 0,
        averageRejectedCompatibility: 0,
        suggestedThresholdRangeLower: 0,
        suggestedThresholdRangeUpper: 0,
        clusteredNearZero: false,
        normalisationAppearsCorrect: true,
        observations: ["No colour-compatibility samples were recorded."],
        zeroCompatibilityShare: 0,
        maximumPaletteDistance: 0
    )

    /// Builds an observation-only calibration summary from analysed samples.
    static func generating(
        samples: [ColourCompatibilitySample],
        statistics: ColourCompatibilityStatistics,
        maximumPaletteDistance: Int
    ) -> ColourCompatibilityCalibrationReport {
        guard !samples.isEmpty else {
            return ColourCompatibilityCalibrationReport(
                averageAcceptedCompatibility: 0,
                averageRejectedCompatibility: 0,
                suggestedThresholdRangeLower: 0,
                suggestedThresholdRangeUpper: 0,
                clusteredNearZero: false,
                normalisationAppearsCorrect: true,
                observations: ["No colour-compatibility samples were recorded."],
                zeroCompatibilityShare: 0,
                maximumPaletteDistance: maximumPaletteDistance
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

        // Observation-only suggested exploration window: between mean rejected
        // (floor) and mean accepted (ceiling), clamped to a sensible band.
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
        observations.append(
            String(
                format: "Average accepted compatibility: %.3f · average rejected: %.3f",
                acceptedCompat,
                rejectedCompat
            )
        )
        observations.append(
            String(
                format: "RGB distance — average %.1f · median %.1f (threshold ≤ %d)",
                statistics.averageRGBDistance,
                statistics.medianRGBDistance,
                maximumPaletteDistance
            )
        )

        if clusteredNearZero {
            observations.append(
                String(
                    format: "Compatibility is clustered near zero (%.0f%% of candidates at 0.00) — RGB distance gate may be overly strict relative to perception.",
                    zeroShare * 100
                )
            )
        } else {
            observations.append(
                String(
                    format: "Compatibility is not heavily clustered at zero (%.0f%% at 0.00).",
                    zeroShare * 100
                )
            )
        }

        if normalisationAppearsCorrect {
            observations.append(
                "Score normalisation matches the RGB-distance formula for every sample."
            )
        } else {
            observations.append(
                "Normalisation mismatch detected — scored compatibility diverges from RGB-distance formula on one or more samples."
            )
        }

        let veryPoor = statistics.categoryCounts.first { $0.category == .veryPoor }?.percentage ?? 0
        let excellent = statistics.categoryCounts.first { $0.category == .excellent }?.percentage ?? 0
        observations.append(
            String(
                format: "Category mix — Excellent %.0f%% · Very Poor %.0f%%",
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

        if acceptedCompat > 0, rejectedCompat > 0, acceptedCompat - rejectedCompat < 0.15 {
            observations.append(
                "Accepted and rejected compatibility means are close — colour gate may not be the primary separator among near-threshold candidates."
            )
        }

        return ColourCompatibilityCalibrationReport(
            averageAcceptedCompatibility: acceptedCompat,
            averageRejectedCompatibility: rejectedCompat,
            suggestedThresholdRangeLower: suggestedLower,
            suggestedThresholdRangeUpper: suggestedUpper,
            clusteredNearZero: clusteredNearZero,
            normalisationAppearsCorrect: normalisationAppearsCorrect,
            observations: observations,
            zeroCompatibilityShare: zeroShare,
            maximumPaletteDistance: maximumPaletteDistance
        )
    }
}
