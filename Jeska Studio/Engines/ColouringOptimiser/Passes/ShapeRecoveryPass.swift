//
//  ShapeRecoveryPass.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

/// Phase 4.2 — silhouette-preserving interior reconstruction.
///
/// Identifies fragmented interiors inside coherent objects and merges them into
/// compatible neighbours. Preserves object outlines, major highlights/shadows,
/// and strong edges. Never optimises for region count alone.
nonisolated struct ShapeRecoveryPass: PaintabilityOptimisationPass {
    var displayName: String { "Shape Recovery" }

    /// Protect regions at/above this visual importance.
    static let maxVisualImportance: Double = 0.48
    /// Protect regions with strong outline / edge signal (silhouette).
    static let maxEdgeStrength: Double = 0.55
    /// Protect regions that separate distinct objects.
    static let maxNeighbourConsistency: Double = 0.58
    /// Protect major highlight / shadow contributors.
    static let maxColourContrast: Double = 0.72
    /// Candidate must be mostly enclosed by similar colours.
    static let minEnclosureScore: Double = 0.58
    /// Minimum colour compatibility to accept a merge target.
    static let minMergeCompatibility: Double = 0.42
    /// Candidate size must stay below this fraction of its largest compatible neighbour.
    static let maxRelativeSizeToNeighbour: Double = 0.65
    /// Hard upper bound relative to `minimumPaintablePixels`.
    static let absoluteMaxSizeMultiplier: Int = 12
    /// Soft floor so Shape Recovery focuses above Noise Removal's island ceiling.
    static let preferredMinPixels = NoiseRemovalPass.absoluteMaxNoisePixels + 1

    func process(_ state: PaintabilityPipelineState) throws -> PaintabilityPipelineState {
        #if DEBUG
        HangTrace.begin(.shapeRecovery, detail: "regions=\(state.regionCount)")
        #endif
        let result = try Self.run(state: state)
        var updated = result.state
        let shapeReport = ShapeRecoveryReport.make(
            candidatesAnalysed: result.candidatesAnalysed,
            records: result.records,
            executionSeconds: 0
        )
        let pipeline = updated.report.paintabilityPipeline.replacingShapeRecovery(shapeReport)
        updated.report = updated.report.replacingPaintabilityPipeline(pipeline)
        #if DEBUG
        HangTrace.end(
            .shapeRecovery,
            detail: "analysed=\(result.candidatesAnalysed) applied=\(result.records.count)"
        )
        #endif
        return updated
    }

    // MARK: - Core

    private struct RunResult {
        let state: PaintabilityPipelineState
        let candidatesAnalysed: Int
        let records: [ShapeRecoveryRecord]
    }

    private static func run(state: PaintabilityPipelineState) throws -> RunResult {
        guard !state.regions.isEmpty else {
            return RunResult(state: state, candidatesAnalysed: 0, records: [])
        }

        let enriched = try RegionMetricsEnricher.enrich(
            labelMap: state.labelMap,
            regions: state.regions
        )
        let enrichedByID = Dictionary(uniqueKeysWithValues: enriched.map { ($0.id, $0) })
        let adjacencyByRegion = neighbourIndex(from: state.adjacencyGraph)
        let borderContact = imageBorderContact(labelMap: state.labelMap)

        let candidates = identifyCandidates(
            enriched: enriched,
            enrichedByID: enrichedByID,
            adjacencyByRegion: adjacencyByRegion,
            borderContact: borderContact,
            palette: state.palette,
            parameters: state.parameters,
            importanceCache: state.importanceCache
        )
        let candidatesAnalysed = candidates.count

        guard !candidates.isEmpty else {
            return RunResult(state: state, candidatesAnalysed: 0, records: [])
        }

        var scored: [ScoredMergeCandidate] = []
        var records: [ShapeRecoveryRecord] = []
        scored.reserveCapacity(candidates.count)
        records.reserveCapacity(candidates.count)

        // Smallest interior fragments first so local cleanup consolidates upward.
        let ordered = candidates.sorted { lhs, rhs in
            if lhs.region.region.pixelCount != rhs.region.region.pixelCount {
                return lhs.region.region.pixelCount < rhs.region.region.pixelCount
            }
            if lhs.visualImportance != rhs.visualImportance {
                return lhs.visualImportance < rhs.visualImportance
            }
            return lhs.region.id < rhs.region.id
        }

        for candidate in ordered {
            guard let target = selectMergeTarget(
                fragment: candidate,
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
                    score: makeAcceptedRecoveryScore(
                        colourCompatibility: target.colourCompatibility,
                        importancePenalty: candidate.importancePenalty
                    )
                )
            )
            records.append(
                ShapeRecoveryRecord(
                    removedRegionID: candidate.region.id,
                    mergeTargetID: target.neighbour.id,
                    reason: candidate.reason,
                    colourCompatibility: target.colourCompatibility,
                    visualImportance: candidate.visualImportance,
                    importancePenalty: candidate.importancePenalty,
                    removedRegionSize: candidate.region.region.pixelCount,
                    recoveredRegionSize: candidate.region.region.pixelCount
                        + target.neighbour.region.pixelCount,
                    sharedBoundaryLength: target.sharedBoundaryLength,
                    enclosureScore: candidate.enclosureScore
                )
            )
        }

        guard !scored.isEmpty else {
            return RunResult(state: state, candidatesAnalysed: candidatesAnalysed, records: [])
        }

        let mergeResult = try RegionMergeEngine.apply(
            scoredCandidates: scored,
            labelMap: state.labelMap,
            regions: state.regions,
            palette: state.palette,
            quantisedImage: state.quantisedImage,
            maximumMerges: scored.count
        )

        let appliedAbsorbed = Set(mergeResult.decisions.map(\.absorbedRegionID))
        let appliedRecords = records.filter { appliedAbsorbed.contains($0.removedRegionID) }

        var updated = state
        updated.apply(segmentation: mergeResult.segmentationResult)
        updated.report = updated.report.updatingRegionsAfter(
            mergeResult.segmentationResult.regionCount
        )

        return RunResult(
            state: updated,
            candidatesAnalysed: candidatesAnalysed,
            records: appliedRecords
        )
    }

    // MARK: - Candidate identification

    private struct RecoveryCandidate {
        let region: EnrichedRegion
        let reason: ShapeRecoveryReason
        let visualImportance: Double
        let edgeStrength: Double
        let enclosureScore: Double
        let importancePenalty: Double
    }

    private static func identifyCandidates(
        enriched: [EnrichedRegion],
        enrichedByID: [UInt32: EnrichedRegion],
        adjacencyByRegion: [UInt32: [(id: UInt32, sharedBoundaryLength: Int)]],
        borderContact: [UInt32: Int],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) -> [RecoveryCandidate] {
        let maxPixels = maxRecoveryPixelBudget(parameters: parameters)
        var result: [RecoveryCandidate] = []

        for region in enriched {
            let pixelCount = region.region.pixelCount
            guard pixelCount > 0, pixelCount <= maxPixels else { continue }

            let neighbours = adjacencyByRegion[region.id] ?? []
            guard !neighbours.isEmpty else { continue }

            let signals = regionSignals(
                region: region,
                neighbours: neighbours,
                enrichedByID: enrichedByID,
                palette: palette,
                parameters: parameters,
                importanceCache: importanceCache
            )

            // Protection — never collapse silhouettes / structure.
            guard signals.visualImportance < maxVisualImportance else { continue }
            guard signals.edgeStrength < maxEdgeStrength else { continue }
            guard signals.colourContrast < maxColourContrast else { continue }
            guard signals.neighbourConsistency < maxNeighbourConsistency else { continue }
            guard signals.enclosureScore >= minEnclosureScore else { continue }

            // Silhouette contribution: image-border contact with weak enclosure is protected.
            let borderPixels = borderContact[region.id] ?? 0
            if borderPixels > 0 {
                let perimeter = max(region.shapeMetrics.perimeter, 1)
                let borderFraction = Double(borderPixels) / Double(perimeter)
                if borderFraction >= 0.35, signals.enclosureScore < 0.75 {
                    continue
                }
            }

            // Small / medium relative to surrounding object.
            guard let largestCompatible = largestCompatibleNeighbourPixels(
                region: region,
                neighbours: neighbours,
                enrichedByID: enrichedByID,
                palette: palette,
                parameters: parameters
            ) else {
                continue
            }
            let relative = Double(pixelCount) / Double(max(largestCompatible, 1))
            guard relative <= maxRelativeSizeToNeighbour else { continue }

            // Prefer post-noise medium fragments; still allow leftovers Noise skipped.
            let prefersMedium = pixelCount >= preferredMinPixels
                || signals.enclosureScore >= 0.78

            guard prefersMedium else { continue }

            guard let reason = classifyRecovery(
                region: region,
                signals: signals,
                neighbours: neighbours,
                enrichedByID: enrichedByID
            ) else {
                continue
            }

            result.append(
                RecoveryCandidate(
                    region: region,
                    reason: reason,
                    visualImportance: signals.visualImportance,
                    edgeStrength: signals.edgeStrength,
                    enclosureScore: signals.enclosureScore,
                    importancePenalty: signals.visualImportance
                )
            )
        }

        return result
    }

    private struct RegionSignals {
        let visualImportance: Double
        let edgeStrength: Double
        let colourContrast: Double
        let neighbourConsistency: Double
        let enclosureScore: Double
    }

    private static func regionSignals(
        region: EnrichedRegion,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) -> RegionSignals {
        let importance = importanceCache?.importance(for: region.id)
        let enclosure = enclosureScore(
            region: region,
            neighbours: neighbours,
            enrichedByID: enrichedByID,
            palette: palette,
            parameters: parameters
        )

        if let importance {
            return RegionSignals(
                visualImportance: importance.visualImportance,
                edgeStrength: importance.edgeStrength,
                colourContrast: importance.colourContrast,
                neighbourConsistency: importance.neighbourConsistency,
                enclosureScore: enclosure
            )
        }

        // Geometric fallback when Simplification cache is unavailable.
        let edgeProxy = max(0, 1 - enclosure)
        return RegionSignals(
            visualImportance: edgeProxy * 0.55,
            edgeStrength: edgeProxy,
            colourContrast: edgeProxy,
            neighbourConsistency: edgeProxy * 0.7,
            enclosureScore: enclosure
        )
    }

    /// Boundary-weighted average colour compatibility with neighbours.
    private static func enclosureScore(
        region: EnrichedRegion,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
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
                palette: palette,
                parameters: parameters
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
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters
    ) -> Int? {
        var largest = 0
        for neighbourInfo in neighbours {
            guard let neighbour = enrichedByID[neighbourInfo.id] else { continue }
            let compatibility = colourCompatibility(
                regionA: region,
                regionB: neighbour,
                palette: palette,
                parameters: parameters
            )
            guard compatibility >= minMergeCompatibility else { continue }
            largest = max(largest, neighbour.region.pixelCount)
        }
        return largest > 0 ? largest : nil
    }

    private static func classifyRecovery(
        region: EnrichedRegion,
        signals: RegionSignals,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion]
    ) -> ShapeRecoveryReason? {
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

        if samePaletteFraction >= 0.45 {
            return .repeatedColourIsland
        }
        if signals.enclosureScore >= 0.78, signals.visualImportance < 0.35 {
            return .enclosedInteriorFragment
        }
        if region.shapeMetrics.compactness < 0.35, signals.enclosureScore >= minEnclosureScore {
            return .isolatedInteriorBoundary
        }
        if signals.enclosureScore >= minEnclosureScore, signals.visualImportance < maxVisualImportance {
            return .textureFragmentation
        }
        return nil
    }

    private static func maxRecoveryPixelBudget(
        parameters: ColouringOptimisationParameters
    ) -> Int {
        max(
            preferredMinPixels * 2,
            parameters.minimumPaintablePixels * absoluteMaxSizeMultiplier
        )
    }

    // MARK: - Target selection

    private struct MergeTarget {
        let neighbour: EnrichedRegion
        let sharedBoundaryLength: Int
        let colourCompatibility: Double
        let importancePenalty: Double
    }

    private static func selectMergeTarget(
        fragment: RecoveryCandidate,
        neighbours: [(id: UInt32, sharedBoundaryLength: Int)],
        enrichedByID: [UInt32: EnrichedRegion],
        palette: [PaletteColour],
        parameters: ColouringOptimisationParameters,
        importanceCache: ImportanceCache?
    ) -> MergeTarget? {
        var options: [MergeTarget] = []
        options.reserveCapacity(neighbours.count)

        let fragmentPixels = fragment.region.region.pixelCount

        for neighbourInfo in neighbours {
            guard neighbourInfo.sharedBoundaryLength >= 1,
                  let neighbour = enrichedByID[neighbourInfo.id]
            else {
                continue
            }

            // Absorb into a clearly larger neighbour (preserves silhouette mass).
            let neighbourPixels = neighbour.region.pixelCount
            guard neighbourPixels > fragmentPixels else { continue }

            let compatibility = colourCompatibility(
                regionA: fragment.region,
                regionB: neighbour,
                palette: palette,
                parameters: parameters
            )
            guard compatibility >= minMergeCompatibility else { continue }

            // Never merge across strong object boundaries on the neighbour side.
            let neighbourEdge = importanceCache?.importance(for: neighbour.id)?.edgeStrength
                ?? max(0, 1 - compatibility)
            if neighbourEdge >= maxEdgeStrength, compatibility < 0.88 {
                continue
            }

            let neighbourImportance = importanceCache?.importance(for: neighbour.id)?.visualImportance
                ?? 0
            let importancePenalty = (fragment.visualImportance + neighbourImportance) / 2

            options.append(
                MergeTarget(
                    neighbour: neighbour,
                    sharedBoundaryLength: neighbourInfo.sharedBoundaryLength,
                    colourCompatibility: compatibility,
                    importancePenalty: importancePenalty
                )
            )
        }

        guard !options.isEmpty else { return nil }

        // Prefer: 1 compatibility, 2 shared boundary, 3 lowest importance penalty, 4 largest neighbour.
        return options.sorted { lhs, rhs in
            if lhs.colourCompatibility != rhs.colourCompatibility {
                return lhs.colourCompatibility > rhs.colourCompatibility
            }
            if lhs.sharedBoundaryLength != rhs.sharedBoundaryLength {
                return lhs.sharedBoundaryLength > rhs.sharedBoundaryLength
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

    /// Counts label-map pixels that sit on the image border, per region ID.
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

    private static func makeAcceptedRecoveryScore(
        colourCompatibility: Double,
        importancePenalty: Double
    ) -> MergeScore {
        MergeScore(
            sizeBenefit: 1,
            sharedEdgeStrength: 0,
            colourCompatibility: colourCompatibility,
            shapeImprovement: 0,
            visualImpactPenalty: 0,
            detailPreservation: 0,
            mergedShapeBenefit: 0,
            placementSuitabilityBenefit: 0,
            importancePenalty: importancePenalty,
            baseScore: colourCompatibility,
            totalScore: colourCompatibility,
            accepted: true,
            primaryReason: .shapeImprovement
        )
    }
}
