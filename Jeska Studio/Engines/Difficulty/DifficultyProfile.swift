//
//  DifficultyProfile.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic difficulty behaviour for one mode (Relax / Classic / Masterpiece).
///
/// Produced exclusively by `DifficultyEngine`. Downstream stages consume profile
/// values; they must not branch on `Difficulty` themselves.
///
/// # Generation v1
///
/// `optimisationParameters` and `placementParameters` drive Colouring Optimiser
/// merge behaviour and Number Placement scoring.
///
/// # Generation v2 (Sprint G4.1)
///
/// Intent knobs (`edgeSensitivity`, `seedDensity`, …) are first-class inputs for
/// the paintability-first pipeline. They are threaded through every V2 stage via
/// `GenerationContext` / stage inputs. **No stage reads these values yet** —
/// plumbing only; algorithms and outputs remain unchanged.
nonisolated struct DifficultyProfile: Sendable, Equatable {
    /// Active difficulty mode.
    let difficulty: Difficulty
    /// One-line primary objective for diagnostics.
    let primaryObjective: String
    /// Concise description of the optimisation strategy used this run.
    let strategySummary: String
    /// Engine 3 merge / stopping / quality-weight configuration (Generation v1).
    let optimisationParameters: ColouringOptimisationParameters
    /// Engine 4 placement quality thresholds and scoring weights (shared tail).
    let placementParameters: NumberPlacementParameters

    // MARK: Generation v2 intent

    /// How strongly edges constrain region boundaries.
    let edgeSensitivity: Double
    /// How strongly texture variation resists growth / simplification.
    let textureSensitivity: Double
    /// How strongly colour differences resist region growth.
    let colourSensitivity: Double
    /// Relative density of seed points (higher → more / smaller regions).
    let seedDensity: Double
    /// How aggressively regions expand from seeds.
    let growthAggressiveness: Double
    /// Desired overall puzzle complexity / region richness.
    let targetComplexity: Double
    /// Strength of simplification pressure on flat / low-importance areas.
    let simplificationStrength: Double
    /// Strength of detail preservation in salient / structured areas.
    let detailPreservation: Double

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
            "V2 intent: edge \(format(edgeSensitivity)) · texture \(format(textureSensitivity)) · colour \(format(colourSensitivity)) · seeds \(format(seedDensity))",
            "V2 intent: growth \(format(growthAggressiveness)) · complexity \(format(targetComplexity)) · simplify \(format(simplificationStrength)) · detail \(format(detailPreservation))",
        ]
    }

    private func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func qualityStopLabel(_ target: Double) -> String {
        target <= 1.0 ? String(format: "%.2f", target) : "off"
    }
}

extension DifficultyProfile {
    /// Neutral Generation v2 intent values shared by all modes for Sprint G4.1
    /// plumbing. Behaviour sprints may diverge these later; algorithms must not
    /// read them until then.
    static let v2PlumbingIntent = V2Intent(
        edgeSensitivity: 0.5,
        textureSensitivity: 0.5,
        colourSensitivity: 0.5,
        seedDensity: 0.5,
        growthAggressiveness: 0.5,
        targetComplexity: 0.5,
        simplificationStrength: 0.5,
        detailPreservation: 0.5
    )

    /// Grouped Generation v2 intent knobs (construction helper).
    struct V2Intent: Sendable, Equatable {
        let edgeSensitivity: Double
        let textureSensitivity: Double
        let colourSensitivity: Double
        let seedDensity: Double
        let growthAggressiveness: Double
        let targetComplexity: Double
        let simplificationStrength: Double
        let detailPreservation: Double
    }
}
