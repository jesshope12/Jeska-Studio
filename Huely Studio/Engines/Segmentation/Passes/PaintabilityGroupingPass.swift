//
//  PaintabilityGroupingPass.swift
//  Huely Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Phase 5.2 — groups compatible adjacent fragments into larger paintable shapes
/// before region-graph generation.
///
/// Conservatively consolidates weak tonal variation on the same perceived surface
/// (skin shading, soft gradients, leaf/grass fragments) while protecting
/// silhouettes, strong edges, and high-importance detail. Prefer grouping too
/// little over destroying recognisable structure.
nonisolated struct PaintabilityGroupingPass: PaintabilitySegmentationPass {
    var displayName: String { "Paintability Grouping" }

    /// Floor just above Texture Simplification — grouping targets larger fragments.
    static let minPixels = TextureSimplificationPass.absoluteMaxPixels + 1
    /// Conservative absolute ceiling for Version 1 candidates.
    static let absoluteMaxPixels = 64
    /// Protect regions at/above this visual-importance proxy.
    static let maxVisualImportance: Double = 0.42
    /// Protect strong local edges / object boundaries.
    static let maxEdgeStrength: Double = 0.45
    /// Protect strong shadows / high-contrast features (eyes, lips proxies).
    static let maxLocalContrast: Double = 0.50
    /// Candidate must sit mostly among compatible colours.
    static let minEnclosureScore: Double = 0.65
    /// Minimum colour compatibility to accept a merge target (stricter than texture).
    static let minMergeCompatibility: Double = 0.62
    /// Cross-palette merges require stronger compatibility than same-surface ones.
    static let minCrossPaletteCompatibility: Double = 0.78
    /// Candidate must stay below this fraction of its largest compatible neighbour.
    static let maxRelativeSizeToNeighbour: Double = 0.75
    /// Require a meaningful shared boundary (not a one-pixel touch).
    static let minSharedBoundaryLength = 2
    /// Colour distance budget — tighter than Texture Simplification.
    static let maximumPaletteDistance = 42
    static let colourCompatibilityStrategy: ColourCompatibilityStrategy = .legacyLinear

    func process(_ state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        let result = try Self.run(state: state)
        var updated = result.state
        let groupingReport = PaintabilityGroupingReport.make(
            candidatesFound: result.candidatesFound,
            records: result.records,
            executionSeconds: 0,
            mergesAttempted: result.mergesAttempted
        )
        updated.report = updated.report.replacingPaintabilityGrouping(groupingReport)
        return updated
    }

    // MARK: - Core

    private struct RunResult {
        let state: PaintabilitySegmentationState
        let candidatesFound: Int
        let mergesAttempted: Int
        let records: [PaintabilityGroupingRecord]
    }

    private static func run(state: PaintabilitySegmentationState) throws -> RunResult {
        #if DEBUG
        HangTrace.begin(
            .paintabilityGrouping,
            detail: "regions=\(state.regionCount) \(state.labelMap.width)×\(state.labelMap.height)"
        )
        HangTrace.enter("PaintabilityGroupingPass.run")
        #endif
        guard !state.regions.isEmpty else {
            #if DEBUG
            HangTrace.leave("PaintabilityGroupingPass.run", detail: "empty")
            HangTrace.end(.paintabilityGrouping, detail: "empty")
            #endif
            return RunResult(state: state, candidatesFound: 0, mergesAttempted: 0, records: [])
        }

        let (adjacencyGraph, regionsWithNeighbours) = RegionAdjacencyGraphBuilder.build(
            labelMap: state.labelMap,
            regions: state.regions
        )
        let enriched = try RegionMetricsEnricher.enrich(
            labelMap: state.labelMap,
            regions: regionsWithNeighbours
        )
        let enrichedByID = Dictionary(uniqueKeysWithValues: enriched.map { ($0.id, $0) })
        let adjacencyByRegion = neighbourIndex(from: adjacencyGraph)
        let borderContact = imageBorderContact(labelMap: state.labelMap)

        #if DEBUG
        HangTrace.enter(
            "PaintabilityGroupingPass.identifyCandidates",
            detail: "regions=\(enriched.count)"
        )
        #endif
        let candidates = identifyCandidates(
            enriched: enriched,
            enrichedByID: enrichedByID,
            adjacencyByRegion: adjacencyByRegion,
            borderContact: borderContact,
            palette: state.palette
        )
        let candidatesFound = candidates.count
        #if DEBUG
        HangTrace.leave(
            "PaintabilityGroupingPass.identifyCandidates",
            detail: "candidates=\(candidatesFound)"
        )
        HangTrace.progress("PaintabilityGrouping candidate discovery complete | \(candidatesFound)")
        #endif

        guard !candidates.isEmpty else {
            #if DEBUG
            HangTrace.leave("PaintabilityGroupingPass.run", detail: "no candidates")
            HangTrace.end(.paintabilityGrouping, detail: "candidates=0")
            #endif
            return RunResult(state: state, candidatesFound: 0, mergesAttempted: 0, records: [])
        }

        var scored: [ScoredMergeCandidate] = []
        var records: [PaintabilityGroupingRecord] = []
        scored.reserveCapacity(candidates.count)
        records.reserveCapacity(candidates.count)

        // Smallest compatible fragments first so local surfaces consolidate upward.
        let ordered = candidates.sorted { lhs, rhs in
            if lhs.region.region.pixelCount != rhs.region.region.pixelCount {
                return lhs.region.region.pixelCount < rhs.region.region.pixelCount
            }
            if lhs.visualImportance != rhs.visualImportance {
                return lhs.visualImportance < rhs.visualImportance
            }
            return lhs.region.id < rhs.region.id
        }

        #if DEBUG
        HangTrace.progress(
            "PaintabilityGrouping merge loop start | ordered=\(ordered.count)"
        )
        #endif
        var mergePrepIndex = 0
        for candidate in ordered {
            mergePrepIndex += 1
            #if DEBUG
            HangTrace.loopTick(
                "PaintabilityGrouping.selectTargets",
                index: mergePrepIndex,
                total: ordered.count,
                interval: 500
            )
            #endif
            guard let target = selectMergeTarget(
                fragment: candidate,
                neighbours: adjacencyByRegion[candidate.region.id] ?? [],
                enrichedByID: enrichedByID,
                palette: state.palette
            ) else {
                continue
            }

            scored.append(
                ScoredMergeCandidate(
                    candidate: MergeCandidate(
                        regionA: candidate.region,
                        regionB: target.neighbour,
                        sharedBoundaryLength: target.sharedBoundaryLength
                    ),
                    score: makeAcceptedScore(colourCompatibility: target.colourCompatibility)
                )
            )
            records.append(
                PaintabilityGroupingRecord(
                    removedRegionID: candidate.region.id,
                    mergeTargetID: target.neighbour.id,
                    reason: candidate.reason,
                    colourCompatibility: target.colourCompatibility,
                    visualImportance: candidate.visualImportance,
                    groupedRegionSize: candidate.region.region.pixelCount
                        + target.neighbour.region.pixelCount,
                    sharedBoundaryLength: target.sharedBoundaryLength,
                    samePerceivedSurface: target.samePerceivedSurface
                )
            )
        }
        #if DEBUG
        HangTrace.progress(
            "PaintabilityGrouping merge loop complete (target selection) | scored=\(scored.count)"
        )
        #endif

        guard !scored.isEmpty else {
            #if DEBUG
            HangTrace.leave("PaintabilityGroupingPass.run", detail: "no scored")
            HangTrace.end(.paintabilityGrouping, detail: "scored=0")
            #endif
            return RunResult(
                state: state,
                candidatesFound: candidatesFound,
                mergesAttempted: 0,
                records: []
            )
        }

        let mergeResult = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: state.labelMap,
            regions: regionsWithNeighbours,
            palette: state.palette,
            quantisedImage: state.quantisedImage,
            maximumMerges: scored.count
        )

        let appliedAbsorbed = Set(mergeResult.decisions.map(\.absorbedRegionID))
        let appliedRecords = records.filter { appliedAbsorbed.contains($0.removedRegionID) }

        var updated = state
        updated.labelMap = mergeResult.segmentationResult.labelMap
        // Drop neighbour lists — region graph is rebuilt after the pipeline.
        updated.regions = mergeResult.segmentationResult.regions.map { region in
            PaintableRegion(
                id: region.id,
                paletteIndex: region.paletteIndex,
                pixelCount: region.pixelCount,
                boundingBox: region.boundingBox,
                centroid: region.centroid,
                neighborRegionIDs: []
            )
        }
        updated.regionCount = mergeResult.segmentationResult.regionCount

        #if DEBUG
        HangTrace.leave(
            "PaintabilityGroupingPass.run",
            detail: "applied=\(appliedRecords.count) regions=\(updated.regionCount)"
        )
        HangTrace.end(
            .paintabilityGrouping,
            detail: "candidates=\(candidatesFound) attempted=\(scored.count) applied=\(appliedRecords.count)"
        )
        #endif
        return RunResult(
            state: updated,
            candidatesFound: candidatesFound,
            mergesAttempted: scored.count,
            records: appliedRecords
        )
    }

    // MARK: - Candidate identification

    private struct GroupingCandidate {
        let region: EnrichedRegion
        let reason: PaintabilityGroupingReason
        let visualImportance: Double
        let enclosureScore: Double
    }

    private static func identifyCandidates(
        enriched: [EnrichedRegion],
        enrichedByID: [UInt32: EnrichedRegion],
        adjacencyByRegion: [UInt32: [(id: UInt32, sharedBoundaryLength: Int)]],
        borderContact: [UInt32: Int],
        palette: [PaletteColour]
    ) -> [GroupingCandidate] {
        var result: [GroupingCandidate] = []
        #if DEBUG
        var scanned = 0
        #endif

        for region in enriched {
            #if DEBUG
            scanned += 1
            HangTrace.loopTick(
                "PaintabilityGrouping.identifyCandidates",
                index: scanned,
                total: enriched.count,
                interval: 500
            )
            #endif
            let pixelCount = region.region.pixelCount
            guard pixelCount >= minPixels, pixelCount <= absoluteMaxPixels else { continue }

            let neighbours = adjacencyByRegion[region.id] ?? []
            guard !neighbours.isEmpty else { continue }

            let signals = regionSignals(
                region: region,
                neighbours: neighbours,
                enrichedByID: enrichedByID,
                palette: palette
            )

            guard signals.visualImportance < maxVisualImportance else { continue }
            guard signals.edgeStrength < maxEdgeStrength else { continue }
            guard signals.localContrast < maxLocalContrast else { continue }
            guard signals.enclosureScore >= minEnclosureScore else { continue }

            // Silhouette contribution: image-border contact with weak enclosure is protected.
            let borderPixels = borderContact[region.id] ?? 0
            if borderPixels > 0 {
                let perimeter = max(region.shapeMetrics.perimeter, 1)
                let borderFraction = Double(borderPixels) / Double(perimeter)
                if borderFraction >= 0.25, signals.enclosureScore < 0.85 {
                    continue
                }
            }

            guard let largestCompatible = largestCompatibleNeighbourPixels(
                region: region,
                neighbours: neighbours,
                enrichedByID: enrichedByID,
                palette: palette
            ) else {
                continue
            }
            let relative = Double(pixelCount) / Double(max(largestCompatible, 1))
            guard relative <= maxRelativeSizeToNeighbour else { continue }

            guard let reason = classify(
                region: region,
                signals: signals,
                neighbours: neighbours,
                enrichedByID: enrichedByID
            ) else {
                continue
            }

            result.append(
                GroupingCandidate(
                    region: region,
                    reason: reason,
                    visualImportance: signals.visualImportance,
                    enclosureScore: signals.enclosureScore
                )
            )
        }

        return result
    }

    private struct RegionSignals {
        let visualImportance: Double
        let edgeStrength: Double
        let localContrast: Double
        let enclosureScore: Double
    }

    private static func regionSignals(
        region: EnrichedRegion,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour]
    ) -> RegionSignals {
        let enclosure = enclosureScore(
            region: region,
            neighbours: neighbours,
            enrichedByID: enrichedByID,
            palette: palette
        )
        // Geometric proxy — Simplification importance is unavailable this early.
        let contrastProxy = max(0, 1 - enclosure)
        let sizeFactor = min(
            Double(region.region.pixelCount) / Double(absoluteMaxPixels),
            1
        )
        let importance = min(max(contrastProxy * 0.60 + sizeFactor * 0.25, 0), 1)

        return RegionSignals(
            visualImportance: importance,
            edgeStrength: contrastProxy,
            localContrast: contrastProxy,
            enclosureScore: enclosure
        )
    }

    private static func enclosureScore(
        region: EnrichedRegion,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour]
    ) -> Double {
        var weighted = 0.0
        var totalLength = 0

        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= 1,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }
            let compatibility = colourCompatibility(
                regionA: region,
                regionB: neighbour,
                palette: palette
            )
            weighted += Double(neighbourInfo.sharedBoundaryLength) * compatibility
            totalLength += neighbourInfo.sharedBoundaryLength
        }

        guard totalLength > 0 else { return 0 }
        return weighted / Double(totalLength)
    }

    private static func largestCompatibleNeighbourPixels(
        region: EnrichedRegion,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour]
    ) -> Int? {
        var largest = 0
        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= minSharedBoundaryLength,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }
            let compatibility = colourCompatibility(
                regionA: region,
                regionB: neighbour,
                palette: palette
            )
            guard compatibility >= minMergeCompatibility else { continue }
            largest = max(largest, neighbour.region.pixelCount)
        }
        return largest > 0 ? largest : nil
    }

    private static func classify(
        region: EnrichedRegion,
        signals: RegionSignals,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion]
    ) -> PaintabilityGroupingReason? {
        let samePaletteBoundary = neighbours.reduce(0) { partial, neighbourInfo in
            guard let neighbour = enrichedByID[neighbourInfo.id],
                  neighbour.region.paletteIndex == region.region.paletteIndex
            else {
                return partial
            }
            return partial + neighbourInfo.sharedBoundaryLength
        }
        let totalBoundary = neighbours.reduce(0) { $0 + $1.sharedBoundaryLength }
        let samePaletteFraction = totalBoundary > 0
            ? Double(samePaletteBoundary) / Double(totalBoundary)
            : 0

        if samePaletteFraction >= 0.40 {
            return .sameSurfaceShading
        }
        if signals.enclosureScore >= 0.80, signals.visualImportance < 0.30 {
            return .weakTonalVariation
        }
        if signals.enclosureScore >= 0.72, neighbours.count >= 2 {
            return .softGradientFragment
        }
        if signals.enclosureScore >= minEnclosureScore, signals.visualImportance < maxVisualImportance {
            return .enclosedInteriorGroup
        }
        return nil
    }

    // MARK: - Target selection

    private struct MergeTarget {
        let neighbour: EnrichedRegion
        let sharedBoundaryLength: Int
        let colourCompatibility: Double
        let samePerceivedSurface: Bool
        let importancePenalty: Double
    }

    private static func selectMergeTarget(
        fragment: GroupingCandidate,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour]
    ) -> MergeTarget? {
        var options: [MergeTarget] = []
        options.reserveCapacity(neighbours.count)

        let fragmentPixels = fragment.region.region.pixelCount
        let fragmentPalette = fragment.region.region.paletteIndex

        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= minSharedBoundaryLength,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }

            let neighbourPixels = neighbour.region.pixelCount
            // Survivor rule aligned with RegionMergeEngine: larger wins; equal → lower ID.
            let neighbourSurvives = neighbourPixels > fragmentPixels
                || (neighbourPixels == fragmentPixels && neighbour.id < fragment.region.id)
            guard neighbourSurvives else { continue }

            let compatibility = colourCompatibility(
                regionA: fragment.region,
                regionB: neighbour,
                palette: palette
            )
            guard compatibility >= minMergeCompatibility else { continue }

            let sameSurface = neighbour.region.paletteIndex == fragmentPalette
            if !sameSurface, compatibility < minCrossPaletteCompatibility {
                continue
            }

            // Avoid crossing strong object boundaries.
            let neighbourContrast = max(0, 1 - compatibility)
            if neighbourContrast >= maxEdgeStrength, compatibility < 0.90 {
                continue
            }

            options.append(
                MergeTarget(
                    neighbour: neighbour,
                    sharedBoundaryLength: neighbourInfo.sharedBoundaryLength,
                    colourCompatibility: compatibility,
                    samePerceivedSurface: sameSurface,
                    importancePenalty: fragment.visualImportance
                )
            )
        }

        guard !options.isEmpty else { return nil }

        // 1 colour · 2 shared boundary · 3 same surface · 4 lowest importance · 5 largest · 6 ID
        return options.sorted { lhs, rhs in
            if lhs.colourCompatibility != rhs.colourCompatibility {
                return lhs.colourCompatibility > rhs.colourCompatibility
            }
            if lhs.sharedBoundaryLength != rhs.sharedBoundaryLength {
                return lhs.sharedBoundaryLength > rhs.sharedBoundaryLength
            }
            if lhs.samePerceivedSurface != rhs.samePerceivedSurface {
                return lhs.samePerceivedSurface && !rhs.samePerceivedSurface
            }
            if lhs.importancePenalty != rhs.importancePenalty {
                return lhs.importancePenalty < rhs.importancePenalty
            }
            if lhs.neighbour.region.pixelCount != rhs.neighbour.region.pixelCount {
                return lhs.neighbour.region.pixelCount > rhs.neighbour.region.pixelCount
            }
            return lhs.neighbour.id < rhs.neighbour.id
        }.first
    }

    private static func colourCompatibility(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        palette: [PaletteColour]
    ) -> Double {
        let indexA = regionA.region.paletteIndex
        let indexB = regionB.region.paletteIndex
        if indexA == indexB { return 1 }

        guard maximumPaletteDistance > 0,
              let colourA = palette.first(where: { $0.index == indexA }),
              let colourB = palette.first(where: { $0.index == indexB })
        else {
            return 0
        }

        let distance = ColourCompatibilityAnalyzer.rgbDistance(
            redA: colourA.red,
            greenA: colourA.green,
            blueA: colourA.blue,
            redB: colourB.red,
            greenB: colourB.green,
            blueB: colourB.blue
        )
        return ColourCompatibilityModel.compatibility(
            strategy: colourCompatibilityStrategy,
            rgbDistance: distance,
            paletteIndexA: indexA,
            paletteIndexB: indexB,
            maximumPaletteDistance: maximumPaletteDistance
        )
    }

    private static func neighbourIndex(
        from graph: RegionAdjacencyGraph
    ) -> [UInt32: [(id: UInt32, sharedBoundaryLength: Int)]] {
        var index: [UInt32: [(id: UInt32, sharedBoundaryLength: Int)]] = [:]
        for edge in graph.edges {
            index[edge.regionA, default: []].append(
                (id: edge.regionB, sharedBoundaryLength: edge.sharedBoundaryLength)
            )
            index[edge.regionB, default: []].append(
                (id: edge.regionA, sharedBoundaryLength: edge.sharedBoundaryLength)
            )
        }
        for key in index.keys {
            index[key]?.sort { lhs, rhs in
                if lhs.id != rhs.id { return lhs.id < rhs.id }
                return lhs.sharedBoundaryLength > rhs.sharedBoundaryLength
            }
        }
        return index
    }

    private static func imageBorderContact(labelMap: RegionLabelMap) -> [UInt32: Int] {
        var contact: [UInt32: Int] = [:]
        let width = labelMap.width
        let height = labelMap.height
        guard width > 0, height > 0 else { return contact }

        for x in 0..<width {
            let top = labelMap.label(atX: x, y: 0)
            if top > 0 { contact[top, default: 0] += 1 }
            if height > 1 {
                let bottom = labelMap.label(atX: x, y: height - 1)
                if bottom > 0 { contact[bottom, default: 0] += 1 }
            }
        }
        if height > 2 {
            for y in 1..<(height - 1) {
                let left = labelMap.label(atX: 0, y: y)
                if left > 0 { contact[left, default: 0] += 1 }
                if width > 1 {
                    let right = labelMap.label(atX: width - 1, y: y)
                    if right > 0 { contact[right, default: 0] += 1 }
                }
            }
        }
        return contact
    }

    private static func makeAcceptedScore(colourCompatibility: Double) -> MergeScore {
        MergeScore(
            sizeBenefit: 1,
            sharedEdgeStrength: 0,
            colourCompatibility: colourCompatibility,
            shapeImprovement: 0,
            visualImpactPenalty: 0,
            detailPreservation: 0,
            mergedShapeBenefit: 0,
            placementSuitabilityBenefit: 0,
            importancePenalty: 0,
            baseScore: colourCompatibility,
            totalScore: colourCompatibility,
            accepted: true,
            primaryReason: .colourMatch
        )
    }
}
