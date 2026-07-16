//
//  NoiseRemovalPass.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Phase 4.1 — first behavioural paintability stage.
///
/// Conservatively merges obvious paint-by-number noise into the best
/// neighbouring region. If uncertain, the region is preserved.
nonisolated struct NoiseRemovalPass: PaintabilityOptimisationPass {
    var displayName: String { "Noise Removal" }

    /// Absolute pixel-island ceiling from the Phase 4.1 brief.
    static let isolatedIslandMaxPixels = 5
    /// Hard upper bound on any noise candidate (conservative).
    static let absoluteMaxNoisePixels = 16
    /// Protect regions at/above this visual importance.
    static let maxVisualImportance: Double = 0.55
    /// Protect regions with strong outline / edge signal.
    static let maxEdgeStrength: Double = 0.70
    /// Require clear noise likelihood when relying on analysis cache.
    static let minNoiseProbability: Double = 0.80
    /// Extreme-sliver thinness relative to difficulty thinness budget.
    static let extremeSliverThinnessMultiplier: Double = 1.5
    static let extremeSliverMaxCompactness: Double = 0.20

    func process(_ state: PaintabilityPipelineState) throws -> PaintabilityPipelineState {
        #if DEBUG
        HangTrace.begin(.noiseRemoval, detail: "regions=\(state.regionCount)")
        #endif
        let result = try Self.run(state: state)
        var updated = result.state
        let noiseReport = NoiseRemovalReport.make(
            candidatesFound: result.candidatesFound,
            records: result.records,
            executionSeconds: 0
        )
        let pipeline = updated.report.paintabilityPipeline.replacingNoiseRemoval(noiseReport)
        updated.report = updated.report.replacingPaintabilityPipeline(pipeline)
        #if DEBUG
        HangTrace.end(
            .noiseRemoval,
            detail: "candidates=\(result.candidatesFound) applied=\(result.records.count)"
        )
        #endif
        return updated
    }

    // MARK: - Core

    private struct RunResult {
        let state: PaintabilityPipelineState
        let candidatesFound: Int
        let records: [NoiseRemovalRecord]
    }

    private static func run(state: PaintabilityPipelineState) throws -> RunResult {
        guard !state.regions.isEmpty else {
            return RunResult(state: state, candidatesFound: 0, records: [])
        }

        let enriched = try RegionMetricsEnricher.enrich(
            labelMap: state.labelMap,
            regions: state.regions
        )
        let enrichedByID = Dictionary(uniqueKeysWithValues: enriched.map { ($0.id, $0) })
        let adjacencyByRegion = neighbourIndex(from: state.adjacencyGraph)

        let candidates = identifyCandidates(
            enriched: enriched,
            parameters: state.parameters,
            importanceCache: state.importanceCache
        )
        let candidatesFound = candidates.count

        guard !candidates.isEmpty else {
            return RunResult(state: state, candidatesFound: 0, records: [])
        }

        var scored: [ScoredMergeCandidate] = []
        var records: [NoiseRemovalRecord] = []
        scored.reserveCapacity(candidates.count)
        records.reserveCapacity(candidates.count)

        // Smallest first so tiny islands resolve before larger speckles.
        let ordered = candidates.sorted { lhs, rhs in
            if lhs.region.region.pixelCount != rhs.region.region.pixelCount {
                return lhs.region.region.pixelCount < rhs.region.region.pixelCount
            }
            return lhs.region.id < rhs.region.id
        }

        for candidate in ordered {
            guard let target = selectMergeTarget(
                noise: candidate,
                neighbours: adjacencyByRegion[candidate.region.id] ?? [],
                enrichedByID: enrichedByID,
                palette: state.palette,
                parameters: state.parameters,
                importanceCache: state.importanceCache
            ) else {
                continue
            }

            let mergeCandidate = MergeCandidate(
                regionA: candidate.region,
                regionB: target.neighbour,
                sharedBoundaryLength: target.sharedBoundaryLength
            )
            scored.append(
                ScoredMergeCandidate(
                    candidate: mergeCandidate,
                    score: makeAcceptedNoiseScore(
                        colourCompatibility: target.colourCompatibility
                    )
                )
            )
            records.append(
                NoiseRemovalRecord(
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

        guard !scored.isEmpty else {
            return RunResult(state: state, candidatesFound: candidatesFound, records: [])
        }

        // Deterministic conflict order: already sorted by noise size / ID.
        let mergeResult = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: state.labelMap,
            regions: state.regions,
            palette: state.palette,
            quantisedImage: state.quantisedImage,
            maximumMerges: scored.count
        )

        // Keep only records whose absorb actually executed.
        let appliedAbsorbed = Set(mergeResult.decisions.map(\.absorbedRegionID))
        let appliedRecords = records.filter { appliedAbsorbed.contains($0.removedRegionID) }

        var updated = state
        updated.apply(segmentation: mergeResult.segmentationResult)
        // Noise merges are recorded only on the paintability noise report —
        // Engine 3 `mergesApplied` / stop-reason semantics stay unchanged.
        updated.report = updated.report.updatingRegionsAfter(
            mergeResult.segmentationResult.regionCount
        )

        return RunResult(
            state: updated,
            candidatesFound: candidatesFound,
            records: appliedRecords
        )
    }

    // MARK: - Candidate identification

    private struct NoiseCandidate {
        let region: EnrichedRegion
        let reason: NoiseRemovalReason
        let visualImportance: Double
        let edgeStrength: Double
        let noiseProbability: Double
    }

    private static func identifyCandidates(
        enriched: [EnrichedRegion],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) -> [NoiseCandidate] {
        let maxPixels = maxNoisePixelBudget(parameters: parameters)
        var result: [NoiseCandidate] = []

        for region in enriched {
            let pixelCount = region.region.pixelCount
            guard pixelCount > 0, pixelCount <= maxPixels else { continue }

            let importance = importanceCache?.importance(for: region.id)
            let visualImportance = importance?.visualImportance ?? 0
            let edgeStrength = importance?.edgeStrength ?? 0
            let noiseProbability = importance?.noiseProbability ?? fallbackNoiseProbability(
                region: region,
                parameters: parameters
            )

            // Safety: never remove large / important / strong-edge regions.
            guard visualImportance < maxVisualImportance else { continue }
            guard edgeStrength < maxEdgeStrength else { continue }
            guard pixelCount < parameters.minimumPaintablePixels else { continue }

            guard let reason = classifyNoise(
                region: region,
                noiseProbability: noiseProbability,
                parameters: parameters,
                maxPixels: maxPixels
            ) else {
                continue
            }

            result.append(
                NoiseCandidate(
                    region: region,
                    reason: reason,
                    visualImportance: visualImportance,
                    edgeStrength: edgeStrength,
                    noiseProbability: noiseProbability
                )
            )
        }

        return result
    }

    private static func classifyNoise(
        region: EnrichedRegion,
        noiseProbability: Double,
        parameters: ColouringOptimisationParameters,
        maxPixels: Int
    ) -> NoiseRemovalReason? {
        let pixels = region.region.pixelCount
        let metrics = region.shapeMetrics

        if pixels <= 2 {
            return .microscopicFragment
        }
        if pixels <= isolatedIslandMaxPixels {
            return .isolatedIsland
        }

        let extremeThinness = max(
            parameters.maximumThinnessRatio * extremeSliverThinnessMultiplier,
            60
        )
        if pixels <= maxPixels,
           metrics.thinnessRatio >= extremeThinness,
           metrics.compactness < extremeSliverMaxCompactness
        {
            return .extremeSliver
        }

        if pixels <= maxPixels, noiseProbability >= minNoiseProbability {
            return .tinySpeckle
        }

        return nil
    }

    private static func maxNoisePixelBudget(
        parameters: ColouringOptimisationParameters
    ) -> Int {
        min(
            absoluteMaxNoisePixels,
            max(isolatedIslandMaxPixels, parameters.minimumPaintablePixels / 10)
        )
    }

    /// Geometric fallback when Simplification cache is unavailable.
    private static func fallbackNoiseProbability(
        region: EnrichedRegion,
        parameters: ColouringOptimisationParameters
    ) -> Double {
        let pixels = region.region.pixelCount
        let sizeFactor: Double
        if pixels <= isolatedIslandMaxPixels {
            sizeFactor = 1
        } else if pixels >= absoluteMaxNoisePixels {
            sizeFactor = 0
        } else {
            sizeFactor = 1 - Double(pixels - isolatedIslandMaxPixels)
                / Double(absoluteMaxNoisePixels - isolatedIslandMaxPixels)
        }

        let thinnessNeed = min(region.shapeMetrics.thinnessRatio / max(parameters.maximumThinnessRatio, 1), 1)
        let compactnessNeed = max(0, 1 - region.shapeMetrics.compactness)
        return min(max((sizeFactor * 0.55) + (thinnessNeed * 0.25) + (compactnessNeed * 0.20), 0), 1)
    }

    // MARK: - Target selection

    private struct MergeTarget {
        let neighbour: EnrichedRegion
        let sharedBoundaryLength: Int
        let colourCompatibility: Double
    }

    private static func selectMergeTarget(
        noise: NoiseCandidate,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) -> MergeTarget? {
        var options: [MergeTarget] = []
        options.reserveCapacity(neighbours.count)

        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= 1,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }

            // Ensure the noise region is absorbed into a clearly larger neighbour.
            // Equal-sized chains are not "obvious noise" — preserve them.
            let noisePixels = noise.region.region.pixelCount
            let neighbourPixels = neighbour.region.pixelCount
            let minimumDominantNeighbour = max(noisePixels * 3, isolatedIslandMaxPixels + 1)
            guard neighbourPixels >= minimumDominantNeighbour else { continue }

            let compatibility = colourCompatibility(
                regionA: noise.region,
                regionB: neighbour,
                palette: palette,
                parameters: parameters
            )
            guard compatibility > 0 else { continue }

            // Avoid merging across strong object boundaries on the neighbour side.
            let neighbourEdge = importanceCache?.importance(for: neighbour.id)?.edgeStrength ?? 0
            if neighbourEdge >= maxEdgeStrength, compatibility < 0.85 {
                continue
            }

            options.append(
                MergeTarget(
                    neighbour: neighbour,
                    sharedBoundaryLength: neighbourInfo.sharedBoundaryLength,
                    colourCompatibility: compatibility
                )
            )
        }

        guard !options.isEmpty else { return nil }

        return options.sorted { lhs, rhs in
            // 1. Highest colour compatibility
            if lhs.colourCompatibility != rhs.colourCompatibility {
                return lhs.colourCompatibility > rhs.colourCompatibility
            }
            // 2. Largest neighbouring region
            if lhs.neighbour.region.pixelCount != rhs.neighbour.region.pixelCount {
                return lhs.neighbour.region.pixelCount > rhs.neighbour.region.pixelCount
            }
            // 3. Highest shared boundary
            if lhs.sharedBoundaryLength != rhs.sharedBoundaryLength {
                return lhs.sharedBoundaryLength > rhs.sharedBoundaryLength
            }
            // 4. Lowest visual importance (lower penalty)
            let lhsImportance = importanceCache?.importance(for: lhs.neighbour.id)?.visualImportance ?? 0
            let rhsImportance = importanceCache?.importance(for: rhs.neighbour.id)?.visualImportance ?? 0
            if lhsImportance != rhsImportance {
                return lhsImportance < rhsImportance
            }
            // Deterministic tie-break
            return lhs.neighbour.id < rhs.neighbour.id
        }.first
    }

    private static func colourCompatibility(
        regionA: EnrichedRegion,
        regionB: EnrichedRegion,
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> Double {
        let indexA = regionA.region.paletteIndex
        let indexB = regionB.region.paletteIndex
        if indexA == indexB { return 1 }

        guard parameters.maximumPaletteDistance > 0,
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
            strategy: parameters.colourCompatibilityStrategy,
            rgbDistance: distance,
            paletteIndexA: indexA,
            paletteIndexB: indexB,
            maximumPaletteDistance: parameters.maximumPaletteDistance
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

    private static func makeAcceptedNoiseScore(colourCompatibility: Double) -> MergeScore {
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
