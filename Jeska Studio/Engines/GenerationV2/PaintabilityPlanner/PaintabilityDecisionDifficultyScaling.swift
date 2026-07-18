//
//  PaintabilityDecisionDifficultyScaling.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Deterministic threshold / evidence scaling for difficulty-aware Paintability Decision.
///
/// Reads only numeric intent from `DifficultyProfile` — never branches on
/// `Difficulty`. At Classic-balanced values (`0.5`) every transform is an
/// identity so Classic plans match the pre–G4.3 evaluator.
nonisolated enum PaintabilityDecisionDifficultyScaling {
    /// Classic / balanced reference intent.
    static let balanced: Double = 0.5

    /// Soft-floor + response curve for weak evidence contribution.
    ///
    /// Lower `detailPreservation` suppresses weak protection strengths (Relax).
    /// Higher lifts them so secondary structure survives into the plan (Masterpiece).
    static func interpretEvidence(
        _ value: Float,
        detailPreservation: Double,
        maxFloor: Float = 0.10
    ) -> Float {
        VisualAnalysisDifficultyScaling.interpretSignal(
            value,
            sensitivity: detailPreservation,
            maxFloor: maxFloor
        )
    }

    /// Raises a classic minimum gate when detail preservation is low (Relax),
    /// lowers it when high (Masterpiece). Identity at `0.5`.
    static func evidenceMinimum(
        _ classicMinimum: Float,
        detailPreservation: Double,
        maxShift: Float = 0.18
    ) -> Float {
        let delta = Float(balanced - detailPreservation) * 2 * maxShift
        return clamp01(classicMinimum + delta)
    }

    /// Lowers a classic maximum gate when detail preservation is low (stricter
    /// cuts for Relax), raises it when high. Identity at `0.5`.
    static func evidenceMaximum(
        _ classicMaximum: Float,
        detailPreservation: Double,
        maxShift: Float = 0.18
    ) -> Float {
        let delta = Float(balanced - detailPreservation) * 2 * maxShift
        return clamp01(classicMaximum - delta)
    }

    /// Scales region-budget pressure from `targetComplexity`. Identity at `0.5`.
    static func complexityScale(targetComplexity: Double) -> Float {
        Float(targetComplexity / balanced)
    }

    /// Adjusts a simplification *entry* minimum: lower complexity → easier to
    /// mark simplification zones; higher → harder. Identity at `0.5`.
    static func simplificationMinimum(
        _ classicMinimum: Float,
        targetComplexity: Double,
        maxShift: Float = 0.16
    ) -> Float {
        let delta = Float(targetComplexity - balanced) * 2 * maxShift
        return clamp01(classicMinimum + delta)
    }

    /// Adjusts the saliency ceiling that blocks simplification: lower complexity
    /// → higher ceiling (more areas eligible); higher complexity → lower ceiling.
    /// Identity at `0.5`.
    static func simplificationSaliencyCeiling(
        _ classicMaximum: Float,
        targetComplexity: Double,
        maxShift: Float = 0.14
    ) -> Float {
        let delta = Float(balanced - targetComplexity) * 2 * maxShift
        return clamp01(classicMaximum + delta)
    }

    private static func clamp01(_ value: Float) -> Float {
        min(max(value, 0), 1)
    }
}
