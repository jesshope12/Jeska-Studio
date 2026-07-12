//
//  MergeDecisionAuditor.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Builds immutable merge-decision audit records from already-scored candidates.
///
/// Diagnostics only — never scores, never accepts/rejects, never mutates
/// optimisation behaviour. Reads `MergeScore` outcomes produced by
/// `MergeScoringEngine` and records why each candidate was accepted or rejected.
nonisolated enum MergeDecisionAuditor {
    /// Shared-edge strength at or below this value can surface as
    /// `boundaryTooWeak` when the candidate otherwise fails on score.
    static let weakBoundaryThreshold: Double = 0.12

    /// Records one audit row per scored candidate in input order.
    static func audit(
        scored: [ScoredMergeCandidate],
        passIndex: Int,
        parameters: ColouringOptimisationParameters,
        processingTimesNanoseconds: [UInt64]? = nil
    ) -> [MergeDecisionAudit] {
        let difficulty = difficultyLabel(for: parameters)
        let times = processingTimesNanoseconds

        return scored.enumerated().map { index, entry in
            let regionA = entry.candidate.regionA.id
            let regionB = entry.candidate.regionB.id
            let lo = min(regionA, regionB)
            let hi = max(regionA, regionB)
            let candidateID = "p\(passIndex):\(lo)-\(hi)"
            let score = entry.score
            let rejectionReason = primaryRejectionReason(
                score: score,
                minimumMergeScore: parameters.minimumMergeScore
            )
            let elapsed: UInt64
            if let times, index < times.count {
                elapsed = times[index]
            } else {
                elapsed = 0
            }

            return MergeDecisionAudit(
                candidateID: candidateID,
                passIndex: passIndex,
                regionA: regionA,
                regionB: regionB,
                colourCompatibility: score.colourCompatibility,
                boundaryScore: score.sharedEdgeStrength,
                sizeScore: score.sizeBenefit,
                importancePenalty: score.importancePenalty,
                finalScore: score.totalScore,
                difficulty: difficulty,
                accepted: score.accepted,
                primaryRejectionReason: rejectionReason,
                processingTimeNanoseconds: elapsed
            )
        }
    }

    /// Assigns exactly one primary rejection reason for a rejected score.
    /// Returns `nil` when the candidate was accepted.
    ///
    /// Priority is deterministic and mirrors the existing score gates without
    /// re-running them:
    /// colour → fragmentation (invalid) → importance → weak boundary →
    /// score threshold → other.
    static func primaryRejectionReason(
        score: MergeScore,
        minimumMergeScore: Double
    ) -> MergeDecisionReason? {
        guard !score.accepted else { return nil }

        // Colour gate — zero compatibility (palette distance / lookup miss).
        if score.colourCompatibility <= 0
            || score.primaryReason == .excessiveColourDifference
        {
            return .colourCompatibilityFailed
        }

        // Fragmentation hard gate → candidate treated as invalid for merge.
        if score.primaryReason == .increasedFragmentation {
            return .candidateInvalid
        }

        // Importance tipped an otherwise-acceptable base score below threshold.
        if score.primaryReason == .highImportanceRegionProtected {
            return .importancePenaltyTooHigh
        }

        // Weak shared boundary as the dominant score failure signal.
        if score.sharedEdgeStrength <= weakBoundaryThreshold,
           score.totalScore < minimumMergeScore
        {
            return .boundaryTooWeak
        }

        // Generic score / readability / detail failures.
        switch score.primaryReason {
        case .belowMinimumScore,
             .reducedReadability,
             .detailPreservationConcern:
            return .scoreBelowThreshold
        case .excessiveColourDifference:
            return .colourCompatibilityFailed
        case .increasedFragmentation:
            return .candidateInvalid
        case .highImportanceRegionProtected:
            return .importancePenaltyTooHigh
        case .reducedTinyRegion,
             .improvedCompactness,
             .betterNumberPlacement,
             .strongSharedBoundary,
             .colourMatch,
             .shapeImprovement,
             .balancedQualityGain:
            // Accepted reasons should not appear on rejected scores.
            if score.totalScore < minimumMergeScore {
                return .scoreBelowThreshold
            }
            return .other
        }
    }

    /// Infers a stable difficulty label from optimisation parameters.
    static func difficultyLabel(for parameters: ColouringOptimisationParameters) -> String {
        for difficulty in Difficulty.allCases {
            let preset = ColouringOptimisationParameters.preset(for: difficulty)
            if preset.with(
                colourCompatibilityStrategy: parameters.colourCompatibilityStrategy
            ) == parameters {
                return difficulty.displayName
            }
        }
        return "Custom"
    }
}
