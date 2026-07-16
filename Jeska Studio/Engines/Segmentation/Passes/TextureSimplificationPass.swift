//
//  TextureSimplificationPass.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Phase 5.1 — first behavioural segmentation pipeline stage.
///
/// Conservatively absorbs tiny, insignificant photographic texture into
/// compatible neighbours before region-graph generation. Prefer removing
/// too little over too much.
nonisolated struct TextureSimplificationPass: PaintabilitySegmentationPass {
    var displayName: String { "Texture Simplification" }

    /// Absolute ceiling for texture candidates (conservative).
    static let absoluteMaxPixels = 12
    /// Tiny islands always considered when other gates pass.
    static let isolatedIslandMaxPixels = 4
    /// Protect regions at/above this visual importance.
    static let maxVisualImportance: Double = 0.40
    /// Protect strong local edges / contrast.
    static let maxEdgeStrength: Double = 0.50
    /// Protect highlight / shadow / high-contrast contributors.
    static let maxLocalContrast: Double = 0.55
    /// Candidate must be mostly enclosed by compatible colours.
    static let minEnclosureScore: Double = 0.65
    /// Minimum colour compatibility to accept a merge target.
    static let minMergeCompatibility: Double = 0.50
    /// Compactness floor for non-microscopic fragments (isolated islands exempt).
    static let minCompactness: Double = 0.22
    /// Colour distance budget for early texture cleanup (tighter than Classic).
    static let maximumPaletteDistance = 50
    static let colourCompatibilityStrategy: ColourCompatibilityStrategy = .legacyLinear

    func process(_ state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        let result = try Self.run(state: state)
        var updated = result.state
        let textureReport = TextureSimplificationReport.make(
            candidatesFound: result.candidatesFound,
            records: result.records,
            executionSeconds: 0,
            mergesAttempted: result.mergesAttempted
        )
        updated.report = updated.report.replacingTextureSimplification(textureReport)
        return updated
    }

    // MARK: - Core

    private struct RunResult {
        let state: PaintabilitySegmentationState
        let candidatesFound: Int
        let mergesAttempted: Int
        let records: [TextureSimplificationRecord]
    }

    private static func run(state: PaintabilitySegmentationState) throws -> RunResult {
        #if DEBUG
        HangTrace.begin(
            .textureSimplification,
            detail: "regions=\(state.regionCount) \(state.labelMap.width)×\(state.labelMap.height)"
        )
        HangTrace.enter("TextureSimplificationPass.run")
        #endif
        guard !state.regions.isEmpty else {
            #if DEBUG
            HangTrace.leave("TextureSimplificationPass.run", detail: "empty")
            HangTrace.end(.textureSimplification, detail: "empty")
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
            "TextureSimplificationPass.identifyCandidates",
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
            "TextureSimplificationPass.identifyCandidates",
            detail: "candidates=\(candidatesFound)"
        )
        HangTrace.progress("TextureSimplification candidate discovery complete | \(candidatesFound)")
        #endif

        guard !candidates.isEmpty else {
            #if DEBUG
            HangTrace.leave("TextureSimplificationPass.run", detail: "no candidates")
            HangTrace.end(.textureSimplification, detail: "candidates=0")
            #endif
            return RunResult(state: state, candidatesFound: 0, mergesAttempted: 0, records: [])
        }

        var scored: [ScoredMergeCandidate] = []
        var records: [TextureSimplificationRecord] = []
        scored.reserveCapacity(candidates.count)
        records.reserveCapacity(candidates.count)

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
            "TextureSimplification merge loop start | ordered=\(ordered.count)"
        )
        #endif
        var mergePrepIndex = 0
        for candidate in ordered {
            mergePrepIndex += 1
            #if DEBUG
            HangTrace.loopTick(
                "TextureSimplification.selectTargets",
                index: mergePrepIndex,
                total: ordered.count,
                interval: 500
            )
            #endif
            guard let target = selectMergeTarget(
                texture: candidate,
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
                TextureSimplificationRecord(
                    removedRegionID: candidate.region.id,
                    mergeTargetID: target.neighbour.id,
                    reason: candidate.reason,
                    colourCompatibility: target.colourCompatibility,
                    visualImportance: candidate.visualImportance,
                    removedRegionSize: candidate.region.region.pixelCount,
                    sharedBoundaryLength: target.sharedBoundaryLength
                )
            )
        }
        #if DEBUG
        HangTrace.progress(
            "TextureSimplification merge loop complete (target selection) | scored=\(scored.count)"
        )
        #endif

        guard !scored.isEmpty else {
            #if DEBUG
            HangTrace.leave("TextureSimplificationPass.run", detail: "no scored")
            HangTrace.end(.textureSimplification, detail: "scored=0")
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
            "TextureSimplificationPass.run",
            detail: "applied=\(appliedRecords.count) regions=\(updated.regionCount)"
        )
        HangTrace.end(
            .textureSimplification,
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

    private struct TextureCandidate {
        let region: EnrichedRegion
        let reason: TextureSimplificationReason
        let visualImportance: Double
        let enclosureScore: Double
    }

    private static func identifyCandidates(
        enriched: [EnrichedRegion],
        enrichedByID: [UInt32: EnrichedRegion],
        adjacencyByRegion: [UInt32: [(id: UInt32, sharedBoundaryLength: Int)]],
        borderContact: [UInt32: Int],
        palette: [PaletteColour]
    ) -> [TextureCandidate] {
        var result: [TextureCandidate] = []
        #if DEBUG
        var scanned = 0
        #endif

        for region in enriched {
            #if DEBUG
            scanned += 1
            HangTrace.loopTick(
                "TextureSimplification.identifyCandidates",
                index: scanned,
                total: enriched.count,
                interval: 500
            )
            #endif
            let pixelCount = region.region.pixelCount
            guard pixelCount > 0, pixelCount <= absoluteMaxPixels else { continue }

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

            // Compact or tiny isolated texture only.
            let isMicroOrIsland = pixelCount <= isolatedIslandMaxPixels
            if !isMicroOrIsland, region.shapeMetrics.compactness < minCompactness {
                continue
            }

            // Not touching a protected silhouette (high-contrast image-border contact).
            let borderPixels = borderContact[region.id] ?? 0
            if borderPixels > 0 {
                let perimeter = max(region.shapeMetrics.perimeter, 1)
                let borderFraction = Double(borderPixels) / Double(perimeter)
                if borderFraction >= 0.25, signals.enclosureScore < 0.85 {
                    continue
                }
            }

            // Surrounded primarily by compatible colours — already gated by enclosure.
            guard let reason = classify(
                pixelCount: pixelCount,
                signals: signals,
                compactness: region.shapeMetrics.compactness
            ) else {
                continue
            }

            result.append(
                TextureCandidate(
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
        let sizeFactor = min(Double(region.region.pixelCount) / Double(absoluteMaxPixels), 1)
        let importance = min(max(contrastProxy * 0.65 + sizeFactor * 0.20, 0), 1)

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

    private static func classify(
        pixelCount: Int,
        signals: RegionSignals,
        compactness: Double
    ) -> TextureSimplificationReason? {
        if pixelCount <= 2 {
            return .microscopicTexture
        }
        if pixelCount <= isolatedIslandMaxPixels {
            return .isolatedTextureIsland
        }
        if signals.localContrast < 0.30, signals.enclosureScore >= 0.75 {
            return .weakContrastSpeckle
        }
        if signals.enclosureScore >= minEnclosureScore, compactness >= minCompactness {
            return .enclosedTextureFragment
        }
        return nil
    }

    // MARK: - Target selection

    private struct MergeTarget {
        let neighbour: EnrichedRegion
        let sharedBoundaryLength: Int
        let colourCompatibility: Double
        let importancePenalty: Double
    }

    private static func selectMergeTarget(
        texture: TextureCandidate,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour]
    ) -> MergeTarget? {
        var options: [MergeTarget] = []
        options.reserveCapacity(neighbours.count)

        let texturePixels = texture.region.region.pixelCount

        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= 1,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }

            // Absorb into a clearly larger neighbour.
            guard neighbour.region.pixelCount > texturePixels else { continue }

            let compatibility = colourCompatibility(
                regionA: texture.region,
                regionB: neighbour,
                palette: palette
            )
            guard compatibility >= minMergeCompatibility else { continue }

            // Avoid crossing strong object boundaries.
            let neighbourContrast = max(0, 1 - compatibility)
            if neighbourContrast >= maxEdgeStrength, compatibility < 0.88 {
                continue
            }

            options.append(
                MergeTarget(
                    neighbour: neighbour,
                    sharedBoundaryLength: neighbourInfo.sharedBoundaryLength,
                    colourCompatibility: compatibility,
                    importancePenalty: texture.visualImportance
                )
            )
        }

        guard !options.isEmpty else { return nil }

        // 1 compatibility · 2 shared boundary · 3 largest neighbour · 4 lowest importance · 5 ID
        return options.sorted { lhs, rhs in
            if lhs.colourCompatibility != rhs.colourCompatibility {
                return lhs.colourCompatibility > rhs.colourCompatibility
            }
            if lhs.sharedBoundaryLength != rhs.sharedBoundaryLength {
                return lhs.sharedBoundaryLength > rhs.sharedBoundaryLength
            }
            if lhs.neighbour.region.pixelCount != rhs.neighbour.region.pixelCount {
                return lhs.neighbour.region.pixelCount > rhs.neighbour.region.pixelCount
            }
            if lhs.importancePenalty != rhs.importancePenalty {
                return lhs.importancePenalty < rhs.importancePenalty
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
            primaryReason: .reducedTinyRegion
        )
    }
}
