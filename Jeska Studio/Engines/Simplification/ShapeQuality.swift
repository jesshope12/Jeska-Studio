//
//  ShapeQuality.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Deterministic geometric measurements for one segmented region.
///
/// Analysis-only — never mutates regions, labels, or adjacency.
nonisolated struct ShapeQuality: Sendable, Equatable {
    /// Region pixel count (area).
    let area: Int
    /// Boundary pixel count (perimeter).
    let perimeter: Int
    /// Isoperimetric quotient `4πA / P²` (1 ≈ circle).
    let compactness: Double
    /// `P / A` — higher means more boundary relative to fill.
    let perimeterAreaRatio: Double
    /// Bounding-box aspect ratio `max(w,h) / min(w,h)`.
    let elongation: Double
    /// Thinness ratio `P² / A` (higher ⇒ more sliver-like).
    let thinness: Double

    /// Builds shape quality from enriched Engine 3-compatible metrics.
    static func from(
        metrics: RegionShapeMetrics,
        pixelCount: Int
    ) -> ShapeQuality {
        let area = max(pixelCount, 0)
        let perimeter = max(metrics.perimeter, 0)
        let perimeterAreaRatio: Double
        if area > 0 {
            perimeterAreaRatio = Double(perimeter) / Double(area)
        } else {
            perimeterAreaRatio = 0
        }

        return ShapeQuality(
            area: area,
            perimeter: perimeter,
            compactness: clamp01(metrics.compactness),
            perimeterAreaRatio: perimeterAreaRatio,
            elongation: max(metrics.boundingBoxAspectRatio, 1),
            thinness: max(metrics.thinnessRatio, 0)
        )
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
