//
//  ColourCompatibilityStrategy.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic colour-compatibility models used by merge scoring.
///
/// Strategies share the same RGB Euclidean distance. Only the mapping from
/// distance → compatibility (0…1) differs. Selection never alters thresholds,
/// candidate generation, or other scoring weights.
nonisolated enum ColourCompatibilityStrategy: String, Sendable, Equatable, CaseIterable, Identifiable {
    /// Original linear falloff with a hard cutoff at `maximumPaletteDistance`.
    case legacyLinear
    /// Raised-cosine falloff with a soft geometric rejection radius.
    case perceptualCalibrated

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .legacyLinear:
            "Legacy Linear"
        case .perceptualCalibrated:
            "Perceptual Calibrated"
        }
    }

    var shortDescription: String {
        switch self {
        case .legacyLinear:
            "1 − d/D with hard reject at d > D"
        case .perceptualCalibrated:
            "Raised-cosine ease with soft reject at d ≥ D·√2"
        }
    }
}

/// Colour-compatibility evaluation shared by scoring and diagnostics.
///
/// # Legacy Linear
/// - Same palette index → `1`
/// - Missing palette entries or `D ≤ 0` → `0`
/// - `d > D` → `0` (hard gate)
/// - otherwise `1 − d/D`
///
/// # Perceptual Calibrated
/// Uses the same Euclidean RGB distance `d` and authored budget `D`.
///
/// Normalized distance `u = d / D`. Soft rejection radius
/// `R = √2` (unit-square diagonal): distances at or beyond `D·√2` score
/// exactly `0`, rejecting colours that differ strongly along two RGB axes
/// relative to the authored one-axis budget. Between `0` and `R`,
/// compatibility follows a raised cosine (Hann window):
///
/// ```
/// c(u) = ½ · (1 + cos(π · u / R))
/// ```
///
/// Properties (deterministic, no free-tuned constants beyond geometry):
/// - `c(0) = 1` — identical colours
/// - Smooth, monotonic decay — no mid-range cliff
/// - At the legacy cutoff `u = 1`: `c ≈ 0.20` (legacy was a hard `0`)
/// - `c(R) = 0` — genuinely distant colours still reject
///
/// Same palette index → `1`. Missing palette entries → `0`.
nonisolated enum ColourCompatibilityModel {
    /// Soft-limit multiplier on `maximumPaletteDistance` for perceptual mode.
    /// Equal to the diagonal of the unit square (√(1²+1²)).
    static let perceptualSoftLimitMultiplier: Double = 2.0.squareRoot()

    /// Compatibility in 0…1 for the selected strategy.
    static func compatibility(
        strategy: ColourCompatibilityStrategy,
        rgbDistance: Int,
        paletteIndexA: Int,
        paletteIndexB: Int,
        maximumPaletteDistance: Int
    ) -> Double {
        if paletteIndexA == paletteIndexB {
            return 1
        }
        guard maximumPaletteDistance > 0 else { return 0 }

        switch strategy {
        case .legacyLinear:
            return legacyLinear(
                rgbDistance: rgbDistance,
                maximumPaletteDistance: maximumPaletteDistance
            )
        case .perceptualCalibrated:
            return perceptualCalibrated(
                rgbDistance: rgbDistance,
                maximumPaletteDistance: maximumPaletteDistance
            )
        }
    }

    /// Legacy: hard reject beyond `D`, else linear `1 − d/D`.
    static func legacyLinear(
        rgbDistance: Int,
        maximumPaletteDistance: Int
    ) -> Double {
        guard rgbDistance <= maximumPaletteDistance else { return 0 }
        return clamp01(1 - Double(rgbDistance) / Double(maximumPaletteDistance))
    }

    /// Perceptual: raised-cosine ease with soft reject at `D·√2`.
    static func perceptualCalibrated(
        rgbDistance: Int,
        maximumPaletteDistance: Int
    ) -> Double {
        let softLimit = Double(maximumPaletteDistance) * perceptualSoftLimitMultiplier
        guard softLimit > 0 else { return 0 }
        let u = Double(rgbDistance) / Double(maximumPaletteDistance)
        guard u < perceptualSoftLimitMultiplier else { return 0 }
        // Raised cosine: 1 at u=0, 0 at u=R.
        return clamp01(0.5 * (1 + cos(Double.pi * u / perceptualSoftLimitMultiplier)))
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
