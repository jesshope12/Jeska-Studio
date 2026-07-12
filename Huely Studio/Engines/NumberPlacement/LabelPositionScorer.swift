//
//  LabelPositionScorer.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Scores candidate interior positions for number placement.
///
/// Prefer maximum edge clearance, then proximity to the visual centre, then
/// local readability. This module is intentionally isolated so future scoring
/// algorithms can replace it without changing the rest of the engine.
nonisolated enum LabelPositionScorer {
    /// Result of selecting the best candidate for a region.
    nonisolated struct Selection: Sendable, Equatable {
        let candidate: RegionInteriorAnalyzer.Candidate
        let qualityScore: Double
        let readabilityScore: Double
        let centreDistance: Double
        let method: PlacementMethod
        let candidatesEvaluated: Int
        let candidatesPruned: Int
    }

    /// Selects the highest-scoring candidate deterministically.
    ///
    /// Tie-break order: higher clearance → closer to centre → lower `y` → lower `x`.
    static func selectBest(
        candidates: [RegionInteriorAnalyzer.Candidate],
        centre: CGPoint,
        regionPixelCount: Int,
        parameters: NumberPlacementParameters
    ) -> Selection? {
        guard !candidates.isEmpty else { return nil }

        let maxClearance = candidates.reduce(0) { max($0, $1.clearance) }
        let useFallback = maxClearance == 0
            || candidates.count <= parameters.smallRegionPixelThreshold

        let (evaluationSet, prunedCount) = prunedCandidates(
            candidates: candidates,
            maxClearance: maxClearance,
            useFallback: useFallback,
            parameters: parameters
        )

        guard let first = evaluationSet.first else { return nil }

        let maxCentreDistance = evaluationSet.reduce(0.0) { partial, candidate in
            max(partial, distance(from: candidate, to: centre))
        }
        let regionSpan = sqrt(Double(max(regionPixelCount, 1)))

        var best = first
        var bestScore = score(
            candidate: first,
            centre: centre,
            maxClearance: maxClearance,
            maxCentreDistance: maxCentreDistance,
            regionSpan: regionSpan,
            parameters: parameters
        )

        for candidate in evaluationSet.dropFirst() {
            let candidateScore = score(
                candidate: candidate,
                centre: centre,
                maxClearance: maxClearance,
                maxCentreDistance: maxCentreDistance,
                regionSpan: regionSpan,
                parameters: parameters
            )

            if isBetter(
                candidate: candidate,
                candidateScore: candidateScore,
                than: best,
                bestScore: bestScore,
                centre: centre
            ) {
                best = candidate
                bestScore = candidateScore
            }
        }

        let centreDistance = distance(from: best, to: centre)
        let readability = readabilityComponent(
            candidate: best,
            maxClearance: maxClearance,
            regionSpan: regionSpan
        )

        return Selection(
            candidate: best,
            qualityScore: clamp01(bestScore),
            readabilityScore: readability,
            centreDistance: centreDistance,
            method: useFallback ? .fallback : .primary,
            candidatesEvaluated: evaluationSet.count,
            candidatesPruned: prunedCount
        )
    }

    // MARK: - Pruning

    /// Deterministic candidate pruning for performance and quality.
    ///
    /// Tiny / fallback regions keep the full set. Larger regions may drop
    /// low-clearance pixels and non-plateau interiors.
    static func prunedCandidates(
        candidates: [RegionInteriorAnalyzer.Candidate],
        maxClearance: Int,
        useFallback: Bool,
        parameters: NumberPlacementParameters
    ) -> (evaluated: [RegionInteriorAnalyzer.Candidate], pruned: Int) {
        guard !useFallback else {
            return (candidates, 0)
        }

        var working = candidates
        if maxClearance >= parameters.minimumPrimaryClearance {
            let filtered = working.filter { $0.clearance >= parameters.minimumPrimaryClearance }
            if !filtered.isEmpty {
                working = filtered
            }
        }

        if parameters.enablePlateauPruning, working.count > 1 {
            let clearanceLookup = Dictionary(
                uniqueKeysWithValues: candidates.map {
                    (coordinateKey(x: $0.x, y: $0.y), $0.clearance)
                }
            )
            let plateaus = working.filter { candidate in
                isClearancePlateau(candidate, clearanceLookup: clearanceLookup)
            }
            if !plateaus.isEmpty {
                working = plateaus
            }
        }

        // Preserve row-major order after filtering.
        working.sort { lhs, rhs in
            if lhs.y != rhs.y { return lhs.y < rhs.y }
            return lhs.x < rhs.x
        }

        let pruned = max(candidates.count - working.count, 0)
        return (working, pruned)
    }

    /// True when every 4-neighbour in-region clearance is ≤ this candidate.
    private static func isClearancePlateau(
        _ candidate: RegionInteriorAnalyzer.Candidate,
        clearanceLookup: [Int64: Int]
    ) -> Bool {
        let neighbors = [
            (candidate.x - 1, candidate.y),
            (candidate.x + 1, candidate.y),
            (candidate.x, candidate.y - 1),
            (candidate.x, candidate.y + 1),
        ]

        for neighbor in neighbors {
            let key = Self.coordinateKey(x: neighbor.0, y: neighbor.1)
            guard let neighborClearance = clearanceLookup[key] else { continue }
            if neighborClearance > candidate.clearance {
                return false
            }
        }
        return true
    }

    private static func coordinateKey(x: Int, y: Int) -> Int64 {
        (Int64(y) << 32) | Int64(UInt32(bitPattern: Int32(truncatingIfNeeded: x)))
    }

    // MARK: - Scoring

    /// Composite score in approximately 0…1 from clearance, centre, and readability.
    static func score(
        candidate: RegionInteriorAnalyzer.Candidate,
        centre: CGPoint,
        maxClearance: Int,
        maxCentreDistance: Double,
        regionSpan: Double,
        parameters: NumberPlacementParameters
    ) -> Double {
        let clearanceComponent: Double
        if maxClearance > 0 {
            clearanceComponent = Double(candidate.clearance) / Double(maxClearance)
        } else {
            clearanceComponent = 0
        }

        let centreComponent: Double
        if maxCentreDistance > 0 {
            let distanceToCentre = distance(from: candidate, to: centre)
            centreComponent = 1.0 - (distanceToCentre / maxCentreDistance)
        } else {
            centreComponent = 1.0
        }

        let readability = readabilityComponent(
            candidate: candidate,
            maxClearance: maxClearance,
            regionSpan: regionSpan
        )

        let weightSum = parameters.weightSum
        guard weightSum > 0 else { return 0 }

        return (
            (parameters.clearanceWeight * clearanceComponent)
                + (parameters.centreWeight * centreComponent)
                + (parameters.readabilityWeight * readability)
        ) / weightSum
    }

    /// Rewards clearance proportional to region size — avoids narrow necks.
    static func readabilityComponent(
        candidate: RegionInteriorAnalyzer.Candidate,
        maxClearance: Int,
        regionSpan: Double
    ) -> Double {
        let localSpanComponent: Double
        if regionSpan > 0 {
            localSpanComponent = clamp01((2.0 * Double(candidate.clearance)) / regionSpan)
        } else {
            localSpanComponent = 0
        }

        let sizeComponent = clamp01(min(1.0, regionSpan / 12.0))
        let relativeClearance: Double
        if maxClearance > 0 {
            relativeClearance = Double(candidate.clearance) / Double(maxClearance)
        } else {
            relativeClearance = 0
        }

        return clamp01(sizeComponent * max(localSpanComponent, relativeClearance * 0.5))
    }

    // MARK: - Ordering

    private static func isBetter(
        candidate: RegionInteriorAnalyzer.Candidate,
        candidateScore: Double,
        than best: RegionInteriorAnalyzer.Candidate,
        bestScore: Double,
        centre: CGPoint
    ) -> Bool {
        if abs(candidateScore - bestScore) > 1e-12 {
            return candidateScore > bestScore
        }

        // Deterministic tie-breakers when scores match.
        if candidate.clearance != best.clearance {
            return candidate.clearance > best.clearance
        }

        let candidateCentreDistance = distance(from: candidate, to: centre)
        let bestCentreDistance = distance(from: best, to: centre)
        if abs(candidateCentreDistance - bestCentreDistance) > 1e-12 {
            return candidateCentreDistance < bestCentreDistance
        }

        if candidate.y != best.y {
            return candidate.y < best.y
        }

        return candidate.x < best.x
    }

    private static func distance(
        from candidate: RegionInteriorAnalyzer.Candidate,
        to centre: CGPoint
    ) -> Double {
        let dx = Double(candidate.x) - centre.x
        let dy = Double(candidate.y) - centre.y
        return (dx * dx + dy * dy).squareRoot()
    }

    private static func clamp01(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
