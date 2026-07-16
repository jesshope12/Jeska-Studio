//
//  RegionMergeEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import CoreGraphics
import Foundation

/// Deferred absorb map: `absorbedID → immediate survivingID`.
///
/// Used by `RegionMergeEngine.apply` so merges record remaps in `O(1)` instead of
/// scanning the label map. Transitive chains (`A→B`, then `B→C`) resolve to the
/// final survivor via `resolve(_:)`. Final pixel labels are materialised once
/// during `RegionGraphBuilder.rebuild`'s existing scan.
nonisolated struct RegionLabelRemap: Sendable, Equatable {
    /// Immediate absorb edges only; not necessarily transitively closed.
    private(set) var parent: [UInt32: UInt32]

    init(parent: [UInt32: UInt32] = [:]) {
        self.parent = parent
    }

    var isEmpty: Bool { parent.isEmpty }

    /// Records one absorb. Overwrites any prior mapping for `absorbedID`.
    mutating func recordAbsorb(absorbedID: UInt32, survivingID: UInt32) {
        guard absorbedID != survivingID else { return }
        parent[absorbedID] = survivingID
    }

    /// Returns the final survivor for `regionID` after all recorded absorbs.
    ///
    /// Applies path compression so repeated lookups on the same chain are `O(1)`.
    mutating func resolve(_ regionID: UInt32) -> UInt32 {
        guard !parent.isEmpty, regionID > 0 else { return regionID }

        var current = regionID
        var path: [UInt32] = []
        while let next = parent[current], next != current {
            path.append(current)
            current = next
        }
        for node in path {
            parent[node] = current
        }
        return current
    }
}

/// Applies accepted merge candidates to a label-map copy and rebuilds structure.
///
/// Stage 6 — Region Merge Engine. Consumes the deterministic acceptance pipeline
/// output (scored, ordered candidates) and produces a consistent segmentation:
/// updated labels, rebuilt regions, adjacency, and statistics.
///
/// Guarantees:
/// - Source label map and Engine 2 metadata are never mutated.
/// - Only accepted, non-conflicting candidates are applied.
/// - Survivor rule: larger `pixelCount` wins; equal size → lower ID.
/// - Absorbed IDs are remapped (no renumbering); pixel writes are deferred.
/// - After merges, adjacency and region metadata are rebuilt via `RegionGraphBuilder`,
///   which resolves the deferred remap during its existing pixel scan.
/// - Every surviving region is verified 4-connected; disconnected results are rejected.
nonisolated enum RegionMergeEngine {
    /// Result of applying one merge pass to a label map.
    nonisolated struct Result: Sendable {
        /// Optimised segmentation derived from the updated label map.
        let segmentationResult: SmartSegmentationResult
        /// Audit trail for merges applied in this pass.
        let decisions: [MergeDecision]
    }

    /// Instrumentation only — sequential `apply()` call index for console logs.
    private static let applyCallLock = NSLock()
    private static var applyCallIndexStorage = 0

    /// Applies accepted candidates in the given order, rebuilds the region graph,
    /// and validates connectivity of every surviving region.
    ///
    /// Label updates are deferred: each merge records `absorbedID → survivingID`
    /// in `O(1)`. Final labels are resolved once during
    /// `RegionGraphBuilder.rebuild` (`O(P + M)` total), preserving identical
    /// output to eager per-merge full-map rewrites.
    ///
    /// - Parameters:
    ///   - scoredCandidates: Deterministically ordered scored candidates
    ///     (typically from `MergeExecutor.scoreAndOrder`).
    ///   - labelMap: Source label map; never mutated.
    ///   - regions: Region metadata matching `labelMap` (palette indices preserved
    ///     for surviving IDs).
    ///   - palette: Palette passed through to the rebuilt result.
    ///   - quantisedImage: Quantised image passed through to the rebuilt result.
    ///   - maximumMerges: Cap on merges applied this pass.
    static func apply(
        scoredCandidates: [ScoredMergeCandidate],
        labelMap: RegionLabelMap,
        regions: [PaintableRegion],
        palette: [PaletteColour],
        quantisedImage: CGImage,
        maximumMerges: Int
    ) throws -> Result {
        #if DEBUG
        HangTrace.enter(
            "RegionMergeEngine.apply",
            detail: "candidates=\(scoredCandidates.count) maxMerges=\(maximumMerges) "
                + "\(labelMap.width)×\(labelMap.height) regions=\(regions.count)"
        )
        #endif
        guard labelMap.labels.count == labelMap.width * labelMap.height else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        guard maximumMerges >= 0 else {
            throw ColouringOptimisationError.invalidParameters
        }

        var labelRemap = RegionLabelRemap()
        var absorbed = Set<UInt32>()
        var decisions: [MergeDecision] = []
        decisions.reserveCapacity(min(scoredCandidates.count, maximumMerges))

        #if DEBUG
        HangTrace.progress(
            "RegionMergeEngine.mergeLoop start | candidates=\(scoredCandidates.count)"
        )
        #endif
        var candidateIndex = 0
        for entry in scoredCandidates {
            candidateIndex += 1
            #if DEBUG
            HangTrace.loopTick(
                "RegionMergeEngine.mergeLoop",
                index: candidateIndex,
                total: scoredCandidates.count,
                interval: 500
            )
            #endif
            guard decisions.count < maximumMerges else { break }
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

            // Deferred remap — O(1). Pixel materialisation happens in rebuild.
            labelRemap.recordAbsorb(absorbedID: absorbedID, survivingID: survivingID)

            absorbed.insert(absorbedID)
            decisions.append(
                MergeDecision(
                    absorbedRegionID: absorbedID,
                    survivingRegionID: survivingID,
                    mergeScore: entry.score.totalScore,
                    primaryReason: entry.score.primaryReason
                )
            )
            #if DEBUG
            if decisions.count % 500 == 0 {
                HangTrace.progress(
                    "RegionMergeEngine.apply | merges_applied=\(decisions.count)"
                )
            }
            #endif
        }
        #if DEBUG
        HangTrace.progress(
            "RegionMergeEngine.mergeLoop complete | applied=\(decisions.count) "
                + "deferredRemaps=\(labelRemap.parent.count)"
        )
        #endif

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

        // Performance 1.0 diagnostics — observe remap materialisation only.
        let applyCallIndex = nextApplyCallIndex()
        let uniqueLabelsBeforeRebuild = uniquePositiveLabelCount(in: labelMap.labels)
        let regionsBeforeRebuild = regions.count

        #if DEBUG
        HangTrace.enter("RegionMergeEngine.rebuild+validate")
        #endif
        // Source labels + deferred remap; rebuild resolves labels in its pixel scan.
        let segmentationResult = try RegionGraphBuilder.rebuild(
            from: labelMap,
            sourceResult: sourceResult,
            labelRemap: labelRemap
        )

        let uniqueLabelsAfterRebuild = uniquePositiveLabelCount(
            in: segmentationResult.labelMap.labels
        )
        let rebuiltRegionCount = segmentationResult.regionCount
        let improvementAchieved = regionsBeforeRebuild - rebuiltRegionCount
        let uniqueLabelReduction = uniqueLabelsBeforeRebuild - uniqueLabelsAfterRebuild

        print(
            """
            === RegionMergeEngine.apply [#\(applyCallIndex)] ===
            accepted merge count: \(decisions.count)
            deferred remap entries: \(labelRemap.parent.count)
            unique labels BEFORE rebuild: \(uniqueLabelsBeforeRebuild)
            unique labels AFTER rebuild: \(uniqueLabelsAfterRebuild)
            rebuilt region count: \(rebuiltRegionCount)
            improvementAchieved (regionCount Δ): \(improvementAchieved)
            unique label Δ: \(uniqueLabelReduction)
            reduction failed: \(decisions.count > 0 && improvementAchieved == 0)
            """
        )

        try validateLabelConsistency(segmentationResult)
        #if DEBUG
        HangTrace.enter("RegionMergeEngine.validateConnectivity")
        #endif
        try validateConnectivity(segmentationResult)
        #if DEBUG
        HangTrace.leave("RegionMergeEngine.validateConnectivity")
        #endif
        try validateAdjacencyConsistency(segmentationResult)
        #if DEBUG
        HangTrace.leave("RegionMergeEngine.rebuild+validate")
        HangTrace.leave(
            "RegionMergeEngine.apply",
            detail: "applied=\(decisions.count) regions=\(segmentationResult.regionCount)"
        )
        #endif

        return Result(
            segmentationResult: segmentationResult,
            decisions: decisions
        )
    }

    /// Counts distinct positive region IDs present on a label buffer.
    private static func uniquePositiveLabelCount(in labels: [UInt32]) -> Int {
        var seen = Set<UInt32>()
        for label in labels where label > 0 {
            seen.insert(label)
        }
        return seen.count
    }

    private static func nextApplyCallIndex() -> Int {
        applyCallLock.lock()
        applyCallIndexStorage += 1
        let index = applyCallIndexStorage
        applyCallLock.unlock()
        return index
    }

    /// Eagerly rewrites every pixel labelled `absorbedID` to `survivingID`.
    ///
    /// Retained for Stage 5 fixtures / `MergeExecutor.applyMerge`. The production
    /// merge path uses deferred `RegionLabelRemap` instead.
    static func rewriteLabels(
        absorbing absorbedID: UInt32,
        into survivingID: UInt32,
        labels: inout [UInt32]
    ) {
        guard absorbedID != survivingID else { return }

        for index in labels.indices where labels[index] == absorbedID {
            labels[index] = survivingID
        }
    }

    // MARK: - Survivor selection

    /// Larger region survives; equal size → lower ID survives.
    static func survivingAndAbsorbed(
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

    // MARK: - Validation

    /// Ensures region metadata matches the label-map footprint exactly.
    private static func validateLabelConsistency(
        _ result: SmartSegmentationResult
    ) throws {
        guard result.regionCount == result.regions.count else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        var pixelCounts: [UInt32: Int] = [:]
        for label in result.labelMap.labels where label > 0 {
            pixelCounts[label, default: 0] += 1
        }

        let regionIDs = Set(result.regions.map(\.id))
        guard Set(pixelCounts.keys) == regionIDs else {
            throw ColouringOptimisationError.dimensionMismatch
        }

        for region in result.regions {
            guard pixelCounts[region.id] == region.pixelCount else {
                throw ColouringOptimisationError.dimensionMismatch
            }
        }
    }

    /// Ensures every surviving region is a single 4-connected component.
    ///
    /// One linear scan over the label map: each labelled pixel is visited at most once.
    private static func validateConnectivity(
        _ result: SmartSegmentationResult
    ) throws {
        let labelMap = result.labelMap
        let width = labelMap.width
        let height = labelMap.height
        let labels = labelMap.labels

        var seedByRegion: [UInt32: Int] = [:]
        seedByRegion.reserveCapacity(result.regions.count)
        for index in labels.indices where labels[index] > 0 {
            let label = labels[index]
            if seedByRegion[label] == nil {
                seedByRegion[label] = index
            }
        }

        var visited = [Bool](repeating: false, count: labels.count)

        for region in result.regions {
            guard let seedIndex = seedByRegion[region.id] else {
                throw ColouringOptimisationError.disconnectedRegion(regionID: region.id)
            }

            let reachable = floodFillCount(
                seedIndex: seedIndex,
                regionID: region.id,
                labels: labels,
                width: width,
                height: height,
                visited: &visited
            )

            guard reachable == region.pixelCount else {
                throw ColouringOptimisationError.disconnectedRegion(regionID: region.id)
            }
        }

        // Any labelled pixel left unvisited belongs to a second component of some region.
        for index in labels.indices where labels[index] > 0 {
            guard visited[index] else {
                throw ColouringOptimisationError.disconnectedRegion(regionID: labels[index])
            }
        }
    }

    /// Ensures neighbour lists and adjacency edges refer only to living regions
    /// and agree with each other.
    private static func validateAdjacencyConsistency(
        _ result: SmartSegmentationResult
    ) throws {
        let livingIDs = Set(result.regions.map(\.id))

        for edge in result.adjacencyGraph.edges {
            guard livingIDs.contains(edge.regionA),
                  livingIDs.contains(edge.regionB),
                  edge.regionA < edge.regionB,
                  edge.sharedBoundaryLength > 0
            else {
                throw ColouringOptimisationError.dimensionMismatch
            }
        }

        var edgePairs = Set<UInt64>()
        for edge in result.adjacencyGraph.edges {
            edgePairs.insert(packedPair(edge.regionA, edge.regionB))
        }

        for region in result.regions {
            for neighbourID in region.neighborRegionIDs {
                guard livingIDs.contains(neighbourID),
                      neighbourID != region.id
                else {
                    throw ColouringOptimisationError.dimensionMismatch
                }

                let pair = packedPair(
                    min(region.id, neighbourID),
                    max(region.id, neighbourID)
                )
                guard edgePairs.contains(pair) else {
                    throw ColouringOptimisationError.dimensionMismatch
                }
            }
        }
    }

    /// 4-connected flood fill counting pixels labelled `regionID`.
    private static func floodFillCount(
        seedIndex: Int,
        regionID: UInt32,
        labels: [UInt32],
        width: Int,
        height: Int,
        visited: inout [Bool]
    ) -> Int {
        var stack = [seedIndex]
        visited[seedIndex] = true
        var count = 0

        while let index = stack.popLast() {
            count += 1
            let x = index % width
            let y = index / width

            let neighbours = [
                (x - 1, y),
                (x + 1, y),
                (x, y - 1),
                (x, y + 1),
            ]

            for (nx, ny) in neighbours {
                guard nx >= 0, nx < width, ny >= 0, ny < height else { continue }
                let neighbourIndex = (ny * width) + nx
                guard !visited[neighbourIndex] else { continue }
                guard labels[neighbourIndex] == regionID else { continue }
                visited[neighbourIndex] = true
                stack.append(neighbourIndex)
            }
        }

        return count
    }

    private static func packedPair(_ a: UInt32, _ b: UInt32) -> UInt64 {
        (UInt64(a) << 32) | UInt64(b)
    }
}
