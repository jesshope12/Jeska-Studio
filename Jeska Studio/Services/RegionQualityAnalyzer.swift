//
//  RegionQualityAnalyzer.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Read-only region quality analysis for Studio diagnostics.
///
/// Uses the same shape-metric definitions as Engine 3’s enricher but never
/// mutates Engine 3 state, merge scoring, or generation output.
nonisolated enum RegionQualityAnalyzer {
    enum AnalysisError: Error, LocalizedError {
        case enrichFailed(underlying: Error)

        var errorDescription: String? {
            switch self {
            case .enrichFailed(let underlying):
                "Region quality analysis failed: \(underlying.localizedDescription)"
            }
        }
    }

    /// Evaluates every final region after Engine 3.
    ///
    /// Classification is deterministic for identical `labelMap` + `regions`.
    static func analyze(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion]
    ) throws -> RegionQualityReport {
        let enriched: [EnrichedRegion]
        do {
            enriched = try RegionMetricsEnricher.enrich(
                labelMap: labelMap,
                regions: regions
            )
        } catch {
            throw AnalysisError.enrichFailed(underlying: error)
        }

        let qualities = enriched.map { entry in
            makeQuality(from: entry)
        }

        return RegionQualityReport.make(from: qualities)
    }

    // MARK: - Per-region

    private static func makeQuality(from enriched: EnrichedRegion) -> RegionQuality {
        let region = enriched.region
        let metrics = enriched.shapeMetrics
        let box = region.boundingBox
        let width = max(1, Int(box.width.rounded(.towardZero)))
        let height = max(1, Int(box.height.rounded(.towardZero)))
        // Prefer metrics aspect (max/min) for consistency with Engine 3.
        let aspectRatio = metrics.boundingBoxAspectRatio
        let suitability = numberPlacementSuitability(
            pixelArea: region.pixelCount,
            compactness: metrics.compactness,
            aspectRatio: aspectRatio
        )
        let classification = classify(
            pixelArea: region.pixelCount,
            compactness: metrics.compactness,
            aspectRatio: aspectRatio,
            thinnessRatio: metrics.thinnessRatio,
            numberPlacementSuitability: suitability
        )

        return RegionQuality(
            regionID: region.id,
            pixelArea: region.pixelCount,
            perimeter: metrics.perimeter,
            compactness: metrics.compactness,
            aspectRatio: aspectRatio,
            boundingBoxWidth: width,
            boundingBoxHeight: height,
            numberPlacementSuitability: suitability,
            classification: classification
        )
    }

    /// Exactly one classification; evaluation order is fixed.
    static func classify(
        pixelArea: Int,
        compactness: Double,
        aspectRatio: Double,
        thinnessRatio: Double,
        numberPlacementSuitability: Double
    ) -> RegionQualityClassification {
        if pixelArea <= RegionQualityThresholds.tinyMaxPixels {
            return .tiny
        }

        if aspectRatio >= RegionQualityThresholds.thinAspectRatio
            || thinnessRatio >= RegionQualityThresholds.thinThinnessRatio
            || compactness <= RegionQualityThresholds.thinMaxCompactness
        {
            return .thinSliver
        }

        if numberPlacementSuitability <= RegionQualityThresholds.difficultPlacementMaxSuitability {
            return .difficultNumberPlacement
        }

        if pixelArea <= RegionQualityThresholds.smallMaxPixels {
            return .small
        }

        return .healthy
    }

    /// Heuristic 0…1 score estimating how easy a digit is to place.
    static func numberPlacementSuitability(
        pixelArea: Int,
        compactness: Double,
        aspectRatio: Double
    ) -> Double {
        let areaScore = clamp01(sqrt(Double(max(pixelArea, 0))) / 20.0)
        let compactScore = clamp01(compactness / 0.7)
        let aspectScore = clamp01(2.0 / max(aspectRatio, 0.001))
        return (areaScore * 0.45) + (compactScore * 0.35) + (aspectScore * 0.20)
    }

    private static func clamp01(_ value: Double) -> Double {
        min(1, max(0, value))
    }
}
