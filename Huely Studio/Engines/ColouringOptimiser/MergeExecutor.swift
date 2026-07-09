//
//  MergeExecutor.swift
//  Huely Studio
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

/// Applies accepted merges to a copy of the label map.
///
/// Never mutates Engine 2 output. Surviving region IDs keep their palette
/// assignment; absorbed IDs are rewritten in place (no renumbering in Stage 5).
/// Structure rebuild is delegated to `RegionGraphBuilder`.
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
    /// rebuilds a new `SmartSegmentationResult` via `RegionGraphBuilder`.
    static func executePass(
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        candidates: [MergeCandidate],
        palette: [PaletteColour],
        quantisedImage: CGImage,
        parameters: ColouringOptimisationParameters
    ) throws -> PassResult {
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        let regionsBefore = regions.count
        let scored = scoreAndOrder(
            candidates: candidates,
            palette: palette,
            parameters: parameters
        )

        var workingLabels = labelMap.labels
        var absorbed = Set<UInt32>()
        var decisions: [MergeDecision] = []
        decisions.reserveCapacity(min(scored.count, parameters.maximumMergesPerPass))

        for entry in scored {
            guard decisions.count < parameters.maximumMergesPerPass else { break }
            guard entry.score.accepted else { continue }

            let regionAID = entry.candidate.regionA.id
            let regionBID = entry.candidate.regionB.id

            guard !absorbed.contains(regionAID),
                  !absorbed.contains(regionBID)
            else {
                continue
            }

            let (survivingID, absorbedID) = survivingAndAbsorbed(
                regionA: entry.candidate.regionA,
                regionB: entry.candidate.regionB
            )

            applyMerge(
                absorbing: absorbedID,
                into: survivingID,
                labels: &workingLabels
            )

            absorbed.insert(absorbedID)
            decisions.append(
                MergeDecision(
                    absorbedRegionID: absorbedID,
                    survivingRegionID: survivingID,
                    mergeScore: entry.score.totalScore
                )
            )
        }

        let updatedLabelMap = RegionLabelMap(
            labels: workingLabels,
            width: labelMap.width,
            height: labelMap.height
        )

        let sourceResult = SmartSegmentationResult(
            labelMap: labelMap,
            regions: regions,
            regionCount: regions.count,
            adjacencyGraph: RegionAdjacencyGraph(edges: []),
            palette: palette,
            quantisedImage: quantisedImage,
            statistics: SegmentationStatistics(
                totalRegions: regions.count,
                regionsPerPaletteIndex: [:],
                smallestRegionPixels: 0,
                largestRegionPixels: 0
            )
        )

        let segmentationResult = try RegionGraphBuilder.rebuild(
            from: updatedLabelMap,
            sourceResult: sourceResult
        )

        let report = OptimisationReport(
            mergesApplied: decisions,
            passesCompleted: 1,
            regionsBefore: regionsBefore,
            regionsAfter: segmentationResult.regionCount
        )

        return PassResult(
            segmentationResult: segmentationResult,
            decisions: decisions,
            optimisationReport: report
        )
    }

    /// Rewrites every pixel labelled `absorbedID` to `survivingID`.
    static func applyMerge(
        absorbing absorbedID: UInt32,
        into survivingID: UInt32,
        labels: inout [UInt32]
    ) {
        guard absorbedID != survivingID else { return }

        for index in labels.indices where labels[index] == absorbedID {
            labels[index] = survivingID
        }
    }

    // MARK: - Ordering

    /// Scores every candidate and returns accepted-first ordering by score.
    static func scoreAndOrder(
        candidates: [MergeCandidate],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> [ScoredMergeCandidate] {
        let scored = candidates.map { candidate in
            ScoredMergeCandidate(
                candidate: candidate,
                score: MergeScoringEngine.score(
                    candidate: candidate,
                    palette: palette,
                    parameters: parameters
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

    /// Larger region survives; equal size → lower ID survives.
    private static func survivingAndAbsorbed(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion
    ) -> (survivingID: UInt32, absorbedID: UInt32) {
        if regionA.region.pixelCount != regionB.region.pixelCount {
            if regionA.region.pixelCount > regionB.region.pixelCount {
                return (regionA.id, regionB.id)
            }
            return (regionB.id, regionA.id)
        }

        if regionA.id < regionB.id {
            return (regionA.id, regionB.id)
        }
        return (regionB.id, regionA.id)
    }
}
