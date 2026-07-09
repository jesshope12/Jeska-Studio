//
//  MergeScoringEngine.swift
//  Huely Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import Foundation

/// Scores adjacent region pairs for merge suitability.
///
/// Evaluates configurable colouring-quality rules only. Does not merge
/// regions, mutate the label map, or alter Engine 2 metadata.
nonisolated enum MergeScoringEngine {
    /// Scores a single merge candidate.
    static func score(
        candidate: MergeCandidate,
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> MergeScore {
        let regionA = candidate.regionA
        let regionB = candidate.regionB

        let sizeBenefit = sizeBenefitScore(
            regionA: regionA,
            regionB: regionB,
            minimumPaintablePixels: parameters.minimumPaintablePixels
        )

        let sharedEdgeStrength = sharedEdgeStrengthScore(
            sharedBoundaryLength: candidate.sharedBoundaryLength,
            regionA: regionA,
            regionB: regionB
        )

        let colourCompatibility = colourCompatibilityScore(
            regionA: regionA,
            regionB: regionB,
            palette: palette,
            maximumPaletteDistance: parameters.maximumPaletteDistance
        )

        let shapeImprovement = shapeImprovementScore(
            regionA: regionA,
            regionB: regionB,
            maximumThinnessRatio: parameters.maximumThinnessRatio,
            minimumCompactness: parameters.minimumCompactness
        )

        let visualImpactPenalty = visualImpactPenaltyScore(
            colourCompatibility: colourCompatibility,
            regionA: regionA,
            regionB: regionB
        )

        let detailPreservation = detailPreservationScore(
            regionA: regionA,
            regionB: regionB,
            minimumPaintablePixels: parameters.minimumPaintablePixels
        )

        let weights = parameters.ruleWeights
        let totalScore = clamp01(
            weights.sizeBenefit * sizeBenefit
                + weights.sharedEdgeStrength * sharedEdgeStrength
                + weights.colourCompatibility * colourCompatibility
                + weights.shapeImprovement * shapeImprovement
                + weights.visualImpactPenalty * (1 - visualImpactPenalty)
                + weights.detailPreservation * detailPreservation
        )

        let accepted = totalScore >= parameters.minimumMergeScore
            && colourCompatibility > 0

        return MergeScore(
            sizeBenefit: sizeBenefit,
            sharedEdgeStrength: sharedEdgeStrength,
            colourCompatibility: colourCompatibility,
            shapeImprovement: shapeImprovement,
            visualImpactPenalty: visualImpactPenalty,
            detailPreservation: detailPreservation,
            totalScore: totalScore,
            accepted: accepted
        )
    }

    /// Scores every candidate in deterministic input order.
    static func scoreAll(
        candidates: [MergeCandidate],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> [MergeScore] {
        candidates.map { score(candidate: $0, palette: palette, parameters: parameters) }
    }

    // MARK: - Rule evaluations

    /// High when the smaller region is below the paintable-size threshold.
    private static func sizeBenefitScore(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        minimumPaintablePixels: Int
    ) -> Double {
        guard minimumPaintablePixels > 0 else { return 0 }

        let smaller = min(regionA.region.pixelCount, regionB.region.pixelCount)
        return clamp01(
            Double(minimumPaintablePixels - smaller) / Double(minimumPaintablePixels)
        )
    }

    /// High when regions share a long border relative to the smaller perimeter.
    private static func sharedEdgeStrengthScore(
        sharedBoundaryLength: Int,
        regionA: EnrichedRegion,
        regionB: EnrichedRegion
    ) -> Double {
        let smallerPerimeter = min(
            regionA.shapeMetrics.perimeter,
            regionB.shapeMetrics.perimeter
        )
        guard smallerPerimeter > 0 else { return 0 }

        return clamp01(Double(sharedBoundaryLength) / Double(smallerPerimeter))
    }

    /// Same palette index scores 1. Distant colours score 0 beyond the threshold.
    private static func colourCompatibilityScore(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        palette: [PaletteColour],
        maximumPaletteDistance: Int
    ) -> Double {
        let indexA = regionA.region.paletteIndex
        let indexB = regionB.region.paletteIndex

        if indexA == indexB {
            return 1
        }

        guard maximumPaletteDistance > 0,
              let colourA = palette.first(where: { $0.index == indexA }),
              let colourB = palette.first(where: { $0.index == indexB })
        else {
            return 0
        }

        let distance = rgbDistance(colourA, colourB)
        guard distance <= maximumPaletteDistance else {
            return 0
        }

        return clamp01(1 - Double(distance) / Double(maximumPaletteDistance))
    }

    /// High when either region is thin or poorly compact.
    private static func shapeImprovementScore(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        maximumThinnessRatio: Double,
        minimumCompactness: Double
    ) -> Double {
        max(
            shapeNeed(
                metrics: regionA.shapeMetrics,
                maximumThinnessRatio: maximumThinnessRatio,
                minimumCompactness: minimumCompactness
            ),
            shapeNeed(
                metrics: regionB.shapeMetrics,
                maximumThinnessRatio: maximumThinnessRatio,
                minimumCompactness: minimumCompactness
            )
        )
    }

    private static func shapeNeed(
        metrics: RegionShapeMetrics,
        maximumThinnessRatio: Double,
        minimumCompactness: Double
    ) -> Double {
        let thinnessNeed: Double
        if maximumThinnessRatio > 0 {
            thinnessNeed = clamp01(metrics.thinnessRatio / maximumThinnessRatio)
        } else {
            thinnessNeed = 0
        }

        let compactnessNeed: Double
        if minimumCompactness > 0, metrics.compactness < minimumCompactness {
            compactnessNeed = clamp01(
                1 - metrics.compactness / minimumCompactness
            )
        } else {
            compactnessNeed = 0
        }

        // Elongated bounding boxes (high aspect ratio) are awkward to colour.
        // A square scores 0; ratios approaching 8:1 score near 1.
        let aspectNeed = clamp01((metrics.boundingBoxAspectRatio - 1) / 7)

        return max(thinnessNeed, compactnessNeed, aspectNeed)
    }

    /// Raw visual impact (0 = safe, 1 = harmful). Same-colour merges are low impact.
    private static func visualImpactPenaltyScore(
        colourCompatibility: Double,
        regionA: EnrichedRegion,
        regionB: EnrichedRegion
    ) -> Double {
        if regionA.region.paletteIndex == regionB.region.paletteIndex {
            return 0
        }

        // Cross-colour merges: impact rises as colour compatibility falls.
        return clamp01(1 - colourCompatibility)
    }

    /// High when neither region is individually large enough to be meaningful detail.
    private static func detailPreservationScore(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        minimumPaintablePixels: Int
    ) -> Double {
        let reference = max(minimumPaintablePixels * 4, 1)
        let significanceA = clamp01(Double(regionA.region.pixelCount) / Double(reference))
        let significanceB = clamp01(Double(regionB.region.pixelCount) / Double(reference))
        return clamp01(1 - max(significanceA, significanceB))
    }

    // MARK: - Helpers

    private static func rgbDistance(_ a: PaletteColour, _ b: PaletteColour) -> Int {
        let dr = Int(a.red) - Int(b.red)
        let dg = Int(a.green) - Int(b.green)
        let db = Int(a.blue) - Int(b.blue)
        return Int((Double(dr * dr + dg * dg + db * db)).squareRoot().rounded())
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
