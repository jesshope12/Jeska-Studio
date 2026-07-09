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

    #if DEBUG
    /// Stage 5.1 diagnostic only — prints colour-compatibility and RGB-distance
    /// histograms without changing scoring or merge behaviour.
    static func logColourCompatibilityAnalysis(
        passIndex: Int,
        scored: [ScoredMergeCandidate],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) {
        var lines: [String] = [
            "=== Stage 5.1 Colour Compatibility Analysis (pass \(passIndex)) ===",
            "maximumPaletteDistance: \(parameters.maximumPaletteDistance)",
            "minimumMergeScore: \(String(format: "%.4f", parameters.minimumMergeScore))",
            "total candidates: \(scored.count)",
        ]

        guard !scored.isEmpty else {
            lines.append("No candidates to analyse.")
            print(lines.joined(separator: "\n"))
            return
        }

        var distances: [Int] = []
        distances.reserveCapacity(scored.count)
        var lookupMisses = 0
        var samePaletteCount = 0

        var compatZero = 0
        var compat01to25 = 0
        var compat25to50 = 0
        var compat50to75 = 0
        var compat75to99 = 0
        var compatOne = 0

        var distance0to20 = 0
        var distance21to40 = 0
        var distance41to60 = 0
        var distance61to80 = 0
        var distance81to100 = 0
        var distance101to150 = 0
        var distance151Plus = 0

        for entry in scored {
            let indexA = entry.candidate.regionA.region.paletteIndex
            let indexB = entry.candidate.regionB.region.paletteIndex
            let compatibility = entry.score.colourCompatibility

            if indexA == indexB {
                samePaletteCount += 1
                distances.append(0)
                distance0to20 += 1
            } else if let colourA = palette.first(where: { $0.index == indexA }),
                      let colourB = palette.first(where: { $0.index == indexB })
            {
                let distance = rgbDistance(colourA, colourB)
                distances.append(distance)
                switch distance {
                case ...20: distance0to20 += 1
                case 21...40: distance21to40 += 1
                case 41...60: distance41to60 += 1
                case 61...80: distance61to80 += 1
                case 81...100: distance81to100 += 1
                case 101...150: distance101to150 += 1
                default: distance151Plus += 1
                }
            } else {
                lookupMisses += 1
            }

            if compatibility == 0 {
                compatZero += 1
            } else if compatibility < 0.25 {
                compat01to25 += 1
            } else if compatibility < 0.50 {
                compat25to50 += 1
            } else if compatibility < 0.75 {
                compat50to75 += 1
            } else if compatibility < 1.0 {
                compat75to99 += 1
            } else {
                compatOne += 1
            }
        }

        let total = Double(scored.count)
        func percent(_ count: Int) -> String {
            String(format: "%.1f%%", Double(count) / total * 100.0)
        }

        lines.append("")
        lines.append("=== Colour Compatibility Histogram ===")
        lines.append("0.00              : \(compatZero) (\(percent(compatZero)))")
        lines.append("0.01 - 0.25       : \(compat01to25) (\(percent(compat01to25)))")
        lines.append("0.25 - 0.50       : \(compat25to50) (\(percent(compat25to50)))")
        lines.append("0.50 - 0.75       : \(compat50to75) (\(percent(compat50to75)))")
        lines.append("0.75 - 0.99       : \(compat75to99) (\(percent(compat75to99)))")
        lines.append("1.00              : \(compatOne) (\(percent(compatOne)))")

        lines.append("")
        lines.append("=== RGB Distance Histogram ===")
        lines.append("0 - 20            : \(distance0to20) (\(percent(distance0to20)))")
        lines.append("21 - 40           : \(distance21to40) (\(percent(distance21to40)))")
        lines.append("41 - 60           : \(distance41to60) (\(percent(distance41to60)))")
        lines.append("61 - 80           : \(distance61to80) (\(percent(distance61to80)))")
        lines.append("81 - 100          : \(distance81to100) (\(percent(distance81to100)))")
        lines.append("101 - 150         : \(distance101to150) (\(percent(distance101to150)))")
        lines.append("151+              : \(distance151Plus) (\(percent(distance151Plus)))")
        if lookupMisses > 0 {
            lines.append("palette lookup miss: \(lookupMisses) (\(percent(lookupMisses)))")
        }

        if !distances.isEmpty {
            let sortedDistances = distances.sorted()
            let minDistance = sortedDistances.first ?? 0
            let maxDistance = sortedDistances.last ?? 0
            let averageDistance = Double(distances.reduce(0, +)) / Double(distances.count)
            let medianDistance: Double
            let mid = sortedDistances.count / 2
            if sortedDistances.count % 2 == 0 {
                medianDistance = Double(sortedDistances[mid - 1] + sortedDistances[mid]) / 2.0
            } else {
                medianDistance = Double(sortedDistances[mid])
            }

            lines.append("")
            lines.append("=== RGB Distance Summary ===")
            lines.append("minimum RGB distance: \(minDistance)")
            lines.append("maximum RGB distance: \(maxDistance)")
            lines.append("average RGB distance: \(String(format: "%.2f", averageDistance))")
            lines.append("median RGB distance: \(String(format: "%.2f", medianDistance))")
            lines.append("same palette index pairs: \(samePaletteCount) (\(percent(samePaletteCount)))")
        }

        let accepted = scored.filter(\.score.accepted)
        let acceptedSamePalette = accepted.filter {
            $0.candidate.regionA.region.paletteIndex == $0.candidate.regionB.region.paletteIndex
        }.count
        let acceptedWithinDistance = accepted.filter { entry in
            let indexA = entry.candidate.regionA.region.paletteIndex
            let indexB = entry.candidate.regionB.region.paletteIndex
            if indexA == indexB { return true }
            guard let colourA = palette.first(where: { $0.index == indexA }),
                  let colourB = palette.first(where: { $0.index == indexB })
            else {
                return false
            }
            return rgbDistance(colourA, colourB) <= parameters.maximumPaletteDistance
        }.count

        lines.append("")
        lines.append("=== Acceptance Gate Check ===")
        lines.append("accepted candidates: \(accepted.count)")
        lines.append("accepted with same palette index: \(acceptedSamePalette)")
        lines.append("accepted with RGB distance ≤ maximumPaletteDistance: \(acceptedWithinDistance)")
        lines.append(
            "candidates with colourCompatibility == 0: \(compatZero) (\(percent(compatZero)))"
        )
        lines.append(
            "candidates with colourCompatibility > 0: \(scored.count - compatZero) (\(percent(scored.count - compatZero)))"
        )

        let aboveScore = scored.filter {
            $0.score.totalScore >= parameters.minimumMergeScore
        }
        func countAboveScoreWithinDistance(_ limit: Int) -> Int {
            aboveScore.filter { entry in
                let indexA = entry.candidate.regionA.region.paletteIndex
                let indexB = entry.candidate.regionB.region.paletteIndex
                if indexA == indexB { return true }
                guard let colourA = palette.first(where: { $0.index == indexA }),
                      let colourB = palette.first(where: { $0.index == indexB })
                else {
                    return false
                }
                return rgbDistance(colourA, colourB) <= limit
            }.count
        }
        let wouldPassAt20 = countAboveScoreWithinDistance(20)
        let wouldPassAt40 = countAboveScoreWithinDistance(40)
        let wouldPassAt60 = countAboveScoreWithinDistance(60)

        lines.append("")
        lines.append("=== Hypothetical Distance Threshold Impact ===")
        lines.append("candidates with totalScore ≥ minimumMergeScore: \(aboveScore.count)")
        lines.append("of those, RGB distance ≤ 20 (current Classic): \(wouldPassAt20)")
        lines.append("of those, RGB distance ≤ 40: \(wouldPassAt40)")
        lines.append("of those, RGB distance ≤ 60: \(wouldPassAt60)")

        lines.append("")
        lines.append("=== Top 20 Highest-Scoring Candidates ===")
        for (index, entry) in scored.prefix(20).enumerated() {
            let regionA = entry.candidate.regionA
            let regionB = entry.candidate.regionB
            let indexA = regionA.region.paletteIndex
            let indexB = regionB.region.paletteIndex

            let distanceText: String
            if indexA == indexB {
                distanceText = "0"
            } else if let colourA = palette.first(where: { $0.index == indexA }),
                      let colourB = palette.first(where: { $0.index == indexB })
            {
                distanceText = "\(rgbDistance(colourA, colourB))"
            } else {
                distanceText = "lookup-miss"
            }

            lines.append("\(index + 1). regions \(regionA.id)-\(regionB.id)")
            lines.append("   palette: \(indexA) -> \(indexB)")
            lines.append("   rgb distance: \(distanceText)")
            lines.append(
                "   colourCompatibility: \(String(format: "%.4f", entry.score.colourCompatibility))"
            )
            lines.append("   totalScore: \(String(format: "%.6f", entry.score.totalScore))")
            lines.append("   accepted: \(entry.score.accepted)")
        }

        print(lines.joined(separator: "\n"))
    }
    #endif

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
