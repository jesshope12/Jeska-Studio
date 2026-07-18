//
//  VisualAnalysisDifficultyScaling.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Deterministic interpretation helpers for difficulty-aware Visual Analysis.
///
/// Scales map signals from `DifficultyProfile` intent knobs without branching on
/// `Difficulty`. At the balanced sensitivity (`0.5`, Classic) every transform is
/// an identity so Classic maps match the pre–G4.2 algorithms.
nonisolated enum VisualAnalysisDifficultyScaling {
    /// Classic / balanced reference sensitivity.
    static let balancedSensitivity: Double = 0.5

    /// Response-curve exponent for a sensitivity in `0...1`.
    ///
    /// - `0.5` → `1` (identity)
    /// - lower → `>1` (suppress weak signals — Relax)
    /// - higher → `<1` (lift weak signals — Masterpiece)
    static func responseExponent(sensitivity: Double) -> Float {
        Float(pow(2.0, (balancedSensitivity - sensitivity) * 2.0))
    }

    /// Soft floor applied only when sensitivity is below balanced. Zero at Classic.
    ///
    /// Lower sensitivity → higher floor (ignore weaker evidence).
    static func softFloor(sensitivity: Double, maxFloor: Float) -> Float {
        guard sensitivity < balancedSensitivity else { return 0 }
        let t = Float((balancedSensitivity - sensitivity) / balancedSensitivity)
        return t * maxFloor
    }

    /// Gate weak values, then apply the response curve. Identity at sensitivity `0.5`.
    static func interpretSignal(
        _ value: Float,
        sensitivity: Double,
        maxFloor: Float
    ) -> Float {
        let clamped = min(max(value, 0), 1)
        let floor = softFloor(sensitivity: sensitivity, maxFloor: maxFloor)
        let gated: Float
        if floor <= 0 {
            gated = clamped
        } else if clamped <= floor {
            gated = 0
        } else {
            gated = (clamped - floor) / (1 - floor)
        }

        let exponent = responseExponent(sensitivity: sensitivity)
        if abs(exponent - 1) < 1e-6 {
            return gated
        }
        return min(max(pow(gated, exponent), 0), 1)
    }

    /// Collapse or lift small colour distances using `colourSensitivity`.
    static func interpretColourDistance(
        _ distance: Float,
        colourSensitivity: Double,
        maxFloor: Float = 0.12
    ) -> Float {
        interpretSignal(distance, sensitivity: colourSensitivity, maxFloor: maxFloor)
    }

    /// Scales a base weight relative to Classic (`0.5`). Identity at balanced.
    static func weightScale(sensitivity: Double) -> Float {
        Float(sensitivity / balancedSensitivity)
    }
}
