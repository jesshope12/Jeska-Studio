//
//  MergeExecutor.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 09/07/2026.
//

import CoreGraphics
import Foundation

/// A merge candidate paired with its deterministic score.
nonisolated struct ScoredMergeCandidate: Sendable, Equatable {
    let candidate: MergeCandidate
    let score: MergeScore
}

/// Scores candidates and applies accepted merges for one optimisation pass.
///
/// Never mutates Engine 2 output. Scoring and ordering remain here; deferred
/// label remapping, graph rebuild, and connectivity validation are delegated
/// to `RegionMergeEngine` (Stage 6).
nonisolated enum MergeExecutor {
    /// Result of a single optimisation pass.
    nonisolated struct PassResult: Sendable {
        /// Optimised segmentation derived from the updated label map.
        let segmentationResult: SmartSegmentationResult
        /// Audit trail for merges applied in this pass.
        let decisions: [MergeDecision]
        /// Pass-level optimisation summary.
        let optimisationReport: OptimisationReport
    }

    /// Scores candidates, applies accepted merges in deterministic order, and
    /// rebuilds a new `SmartSegmentationResult` via `RegionMergeEngine`.
    static func executePass(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        candidates: [MergeCandidate],
        palette: [PaletteColour],
        quantisedImage: CGImage,
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache? = nil
    ) throws -> PassResult {
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        let regionsBefore = regions.count
        let scored = scoreAndOrder(
            candidates: candidates,
            palette: palette,
            parameters: parameters,
            importanceCache: importanceCache
        )

        let mergeResult = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: labelMap,
            regions: regions,
            palette: palette,
            quantisedImage: quantisedImage,
            maximumMerges: parameters.maximumMergesPerPass
        )

        let report = OptimisationReport(
            mergesApplied: mergeResult.decisions,
            passesCompleted: 1,
            regionsBefore: regionsBefore,
            regionsAfter: mergeResult.segmentationResult.regionCount
        )

        return PassResult(
            segmentationResult: mergeResult.segmentationResult,
            decisions: mergeResult.decisions,
            optimisationReport: report
        )
    }

    /// Eagerly rewrites every pixel labelled `absorbedID` to `survivingID`.
    ///
    /// Fixture / Stage 5 helper only. Production merges use deferred
    /// `RegionLabelRemap` inside `RegionMergeEngine.apply`.
    static func applyMerge(
        absorbing absorbedID: UInt32,
        into survivingID: UInt32,
        labels: inout [UInt32]
    ) {
        RegionMergeEngine.rewriteLabels(
            absorbing: absorbedID,
            into: survivingID,
            labels: &labels
        )
    }

    // MARK: - Ordering

    /// Scores every candidate and returns accepted-first ordering by score.
    static func scoreAndOrder(
        candidates: [MergeCandidate],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache? = nil
    ) -> [ScoredMergeCandidate] {
        let scored = candidates.map { candidate in
            ScoredMergeCandidate(
                candidate: candidate,
                score: MergeScoringEngine.score(
                    candidate: candidate,
                    palette: palette,
                    parameters: parameters,
                    importanceCache: importanceCache
                )
            )
        }

        // Inline comparator avoids MainActor isolation warnings on method references.
        return scored.sorted { lhs, rhs in
            if lhs.score.totalScore != rhs.score.totalScore {
                return lhs.score.totalScore > rhs.score.totalScore
            }

            let lhsMin = min(lhs.candidate.regionA.id, lhs.candidate.regionB.id)
            let rhsMin = min(rhs.candidate.regionA.id, rhs.candidate.regionB.id)
            if lhsMin != rhsMin {
                return lhsMin < rhsMin
            }

            let lhsMax = max(lhs.candidate.regionA.id, lhs.candidate.regionB.id)
            let rhsMax = max(rhs.candidate.regionA.id, rhs.candidate.regionB.id)
            return lhsMax < rhsMax
        }
    }
}
