//
//  DifficultyProfile.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic optimisation behaviour for one difficulty mode.
///
/// Produced exclusively by `DifficultyEngine`. Downstream engines consume the
/// embedded parameter packages; they do not interpret `Difficulty` themselves.
nonisolated struct DifficultyProfile: Sendable, Equatable {
    /// Active difficulty mode.
    let difficulty: Difficulty
    /// One-line primary objective for diagnostics.
    let primaryObjective: String
    /// Concise description of the optimisation strategy used this run.
    let strategySummary: String
    /// Engine 3 merge / stopping / quality-weight configuration.
    let optimisationParameters: ColouringOptimisationParameters
    /// Engine 4 placement quality thresholds and scoring weights.
    let placementParameters: NumberPlacementParameters

    var displayName: String { difficulty.displayName }

    /// Compact diagnostics lines explaining how this profile shapes the puzzle.
    var diagnosticsLines: [String] {
        let opt = optimisationParameters
        let place = placementParameters
        return [
            "Mode: \(displayName)",
            "Objective: \(primaryObjective)",
            "Strategy: \(strategySummary)",
            "Merge score ≥ \(format(opt.minimumMergeScore)) · palette Δ ≤ \(opt.maximumPaletteDistance) · tiny < \(opt.minimumPaintablePixels)px",
            "Passes ≤ \(opt.maximumPasses) · merges/pass ≤ \(opt.maximumMergesPerPass) · quality stop \(qualityStopLabel(opt.targetOptimisationQuality))",
            "Weights: size \(format(opt.ruleWeights.sizeBenefit)) · detail \(format(opt.ruleWeights.detailPreservation)) · impact \(format(opt.ruleWeights.visualImpactPenalty)) · importance \(format(opt.ruleWeights.importancePenalty))",
            "Placement: readability \(format(place.readabilityWeight)) · min clearance \(place.minimumPrimaryClearance) · fallback ≤ \(place.smallRegionPixelThreshold)px",
        ]
    }

    private func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func qualityStopLabel(_ target: Double) -> String {
        target <= 1.0 ? String(format: "%.2f", target) : "off"
    }
}
