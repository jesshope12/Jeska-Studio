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
/// Prefer maximum edge clearance, then proximity to the visual centre.
/// This module is intentionally isolated so future scoring algorithms can
/// replace it without changing the rest of the Number Placement engine.
nonisolated enum LabelPositionScorer {
    /// Result of selecting the best candidate for a region.
    nonisolated struct Selection: Sendable, Equatable {
        let candidate: RegionInteriorAnalyzer.Candidate
        let qualityScore: Double
        let method: PlacementMethod
    }

    /// Selects the highest-scoring candidate deterministically.
    ///
    /// Tie-break order: higher clearance → closer to centre → lower `y` → lower `x`.
    static func selectBest(
        candidates: [RegionInteriorAnalyzer.Candidate],
        centre: CGPoint,
        parameters: NumberPlacementParameters
    ) -> Selection? {
        guard let first = candidates.first else { return nil }

        let maxClearance = candidates.reduce(0) { max($0, $1.clearance) }
        let maxCentreDistance = candidates.reduce(0.0) { partial, candidate in
            max(partial, distance(from: candidate, to: centre))
        }

        let useFallback = maxClearance == 0
            || candidates.count <= parameters.smallRegionPixelThreshold

        var best = first
        var bestScore = score(
            candidate: first,
            centre: centre,
            maxClearance: maxClearance,
            maxCentreDistance: maxCentreDistance,
            parameters: parameters
        )

        for candidate in candidates.dropFirst() {
            let candidateScore = score(
                candidate: candidate,
                centre: centre,
                maxClearance: maxClearance,
                maxCentreDistance: maxCentreDistance,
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

        return Selection(
            candidate: best,
            qualityScore: clamp01(bestScore),
            method: useFallback ? .fallback : .primary
        )
    }

    // MARK: - Scoring

    /// Composite score in approximately 0…1 from clearance and centre proximity.
    static func score(
        candidate: RegionInteriorAnalyzer.Candidate,
        centre: CGPoint,
        maxClearance: Int,
        maxCentreDistance: Double,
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

        let weightSum = parameters.clearanceWeight + parameters.centreWeight
        guard weightSum > 0 else { return 0 }

        return (
            (parameters.clearanceWeight * clearanceComponent)
                + (parameters.centreWeight * centreComponent)
        ) / weightSum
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
