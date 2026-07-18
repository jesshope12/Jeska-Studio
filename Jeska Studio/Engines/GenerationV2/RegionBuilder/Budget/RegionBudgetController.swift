//
//  RegionBudgetController.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Enforces the plan’s `RegionBudget` during Region Builder.
///
/// # Responsibility
///
/// Decide which grown regions deserve to remain independent paint regions.
/// Classify every `BuiltRegion`, discover deterministic neighbours, and rank
/// preferred merge targets. Optionally absorb extremely small speckles when
/// over budget. Does **not** run refinement, geometry optimisation, or coverage.
///
/// # Architectural rule
///
/// Reads budget and related plan fields from `RegionBuilderContext` only
/// (includes `DifficultyProfile`; unread in G4.1). Must not read Visual Analysis maps.
nonisolated protocol RegionBudgetControlling: Sendable {
    func enforceBudget(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> RegionBudgetResult
}

/// Output of Region Budget enforcement.
nonisolated struct RegionBudgetResult: Sendable {
    /// Regions after classification, neighbour discovery, and optional absorption.
    let regions: [BuiltRegion]
    /// Progress toward the plan budget and classification tallies.
    let diagnostics: RegionBudgetDiagnostics
}

/// Snapshot of budget enforcement progress (Sprint G4.3).
nonisolated struct RegionBudgetDiagnostics: Sendable, Equatable {
    let currentRegionCount: Int
    let targetRegionCount: Int?
    let minimumRegionCount: Int?
    let maximumRegionCount: Int?
    let preservedCount: Int
    let preferMergeCount: Int
    let stronglyPreferMergeCount: Int
    /// Regions classified PreferMerge or StronglyPreferMerge.
    let regionsMarkedForMerging: Int
    /// Extremely small regions absorbed into a preferred neighbour this stage.
    let absorbedCount: Int

    static func make(
        regions: [BuiltRegion],
        budget: RegionBudget,
        absorbedCount: Int
    ) -> RegionBudgetDiagnostics {
        var preserved = 0
        var prefer = 0
        var strongly = 0
        for region in regions {
            switch region.budgetClassification {
            case .preserve: preserved += 1
            case .preferMerge: prefer += 1
            case .stronglyPreferMerge: strongly += 1
            }
        }
        return RegionBudgetDiagnostics(
            currentRegionCount: regions.count,
            targetRegionCount: budget.targetRegionCount,
            minimumRegionCount: budget.minimumRegionCount,
            maximumRegionCount: budget.maximumRegionCount,
            preservedCount: preserved,
            preferMergeCount: prefer,
            stronglyPreferMergeCount: strongly,
            regionsMarkedForMerging: prefer + strongly,
            absorbedCount: absorbedCount
        )
    }
}

/// Deterministic region-budget enforcement (Sprint G4.3).
///
/// # Philosophy
///
/// A region is not kept merely because growth produced it. Each `BuiltRegion`
/// must justify remaining independent against the PaintabilityPlan and
/// `RegionBudget`.
///
/// # Algorithm
///
/// 1. Evaluate plan-derived means per region (structure, gradient, simplification).
/// 2. Classify each region: Preserve / PreferMerge / StronglyPreferMerge.
/// 3. Build a deterministic 4-neighbour adjacency graph (right/below scan).
/// 4. For merge-classified regions, rank neighbour merge targets.
/// 5. When over maximum (or over target for tiny speckles), absorb extremely
///    small StronglyPreferMerge regions into their best neighbour — never below
///    `minimumRegionCount`. No optimiser, no geometry redesign.
/// 6. Rebuild neighbours and merge preferences after absorption.
///
/// Identical regions + plan ⇒ identical classifications and merge order.
nonisolated struct DeterministicRegionBudgetController: RegionBudgetControlling {
    /// Pixel count at/below which a low-importance region is a strong merge candidate.
    private static let tinyPixelLimit = 8
    /// Pixel count at/below which simplification pressure can force strong merge.
    private static let smallPixelLimit = 24
    /// Maximum pixel count eligible for simple absorption this stage.
    private static let absorbablePixelLimit = 12
    /// Protected-structure mean that forces Preserve.
    private static let structurePreserveThreshold: Float = 0.55
    /// Seed local-importance that forces Preserve.
    private static let seedImportancePreserveThreshold: Float = 0.60
    /// Importance score at/above which a region is preserved.
    private static let importancePreserveThreshold: Float = 0.45
    /// Importance score below which a region strongly prefers merge.
    private static let importanceStrongMergeThreshold: Float = 0.28

    enum BudgetError: Error {
        case dimensionMismatch
    }

    func enforceBudget(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> RegionBudgetResult {
        let plan = context.plan
        let image = context.quantisation.quantisedImage
        let width = image.width
        let height = image.height

        #if DEBUG
        HangTrace.begin(
            .regionBudget,
            detail: "\(width)×\(height) regions=\(regions.count)"
        )
        print(
            "[GenerationV2] Region Budget BEGIN | \(width)×\(height) regions=\(regions.count)"
        )
        #endif

        guard !regions.isEmpty, width > 0, height > 0 else {
            let diagnostics = RegionBudgetDiagnostics.make(
                regions: regions,
                budget: plan.regionBudget,
                absorbedCount: 0
            )
            #if DEBUG
            HangTrace.end(.regionBudget, detail: "passthrough regions=\(regions.count)")
            print("[GenerationV2] Region Budget END | regions=\(regions.count)")
            #endif
            return RegionBudgetResult(regions: regions, diagnostics: diagnostics)
        }

        if plan.width != 0 || plan.height != 0 {
            guard plan.width == width, plan.height == height else {
                throw BudgetError.dimensionMismatch
            }
        }

        #if DEBUG
        HangTrace.enter("RegionBudget.classify", detail: "regions=\(regions.count)")
        #endif
        var classifyIndex = 0
        var working = regions.map { region -> BuiltRegion in
            classifyIndex += 1
            #if DEBUG
            HangTrace.loopTick(
                "RegionBudget.classify",
                index: classifyIndex,
                total: regions.count,
                interval: max(regions.count / 20, 1)
            )
            #endif
            let evaluation = evaluate(region, plan: plan)
            return annotated(
                region,
                classification: classify(evaluation),
                neighbours: [],
                mergeTargets: []
            )
        }
        #if DEBUG
        HangTrace.leave("RegionBudget.classify", detail: "regions=\(working.count)")
        HangTrace.enter("RegionBudget.absorbTinyRegions")
        #endif

        let absorbed = absorbTinyRegions(
            regions: &working,
            width: width,
            height: height,
            plan: plan
        )
        #if DEBUG
        HangTrace.leave(
            "RegionBudget.absorbTinyRegions",
            detail: "absorbed=\(absorbed) remaining=\(working.count)"
        )
        HangTrace.enter("RegionBudget.finalise", detail: "regions=\(working.count)")
        #endif

        // Final classification + neighbours + merge preferences after absorption.
        let finalEvaluations = Dictionary(
            uniqueKeysWithValues: working.map { ($0.id, evaluate($0, plan: plan)) }
        )
        working = working.map { region in
            let evaluation = finalEvaluations[region.id] ?? evaluate(region, plan: plan)
            return annotated(
                region,
                classification: classify(evaluation),
                neighbours: [],
                mergeTargets: []
            )
        }
        #if DEBUG
        HangTrace.progress("RegionBudget building final adjacency")
        #endif
        let finalAdjacency = buildAdjacency(
            regions: working,
            width: width,
            height: height,
            plan: plan
        )
        working = applyNeighboursAndMergeTargets(
            regions: working,
            evaluations: finalEvaluations,
            adjacency: finalAdjacency
        )
        working.sort { $0.id < $1.id }

        let diagnostics = RegionBudgetDiagnostics.make(
            regions: working,
            budget: plan.regionBudget,
            absorbedCount: absorbed
        )
        #if DEBUG
        HangTrace.leave("RegionBudget.finalise", detail: "regions=\(working.count)")
        HangTrace.end(
            .regionBudget,
            detail: "regions=\(working.count) absorbed=\(absorbed) "
                + "preserve=\(diagnostics.preservedCount) "
                + "merge=\(diagnostics.regionsMarkedForMerging)"
        )
        print(
            "[GenerationV2] Region Budget END | regions=\(working.count) "
                + "absorbed=\(absorbed)"
        )
        #endif
        return RegionBudgetResult(regions: working, diagnostics: diagnostics)
    }

    // MARK: - Evaluation / classification

    private struct RegionEvaluation {
        let id: UInt32
        let pixelCount: Int
        let meanStructure: Float
        let meanGradient: Float
        let meanSimplification: Float
        let meanPreferredGrowth: Float
        let meanBoundaryStrength: Float
        let seedLocalImportance: Float
        let seedConfidence: Float
        let importanceScore: Float
    }

    private func evaluate(_ region: BuiltRegion, plan: PaintabilityPlan) -> RegionEvaluation {
        var sumStructure: Float = 0
        var sumGradient: Float = 0
        var sumSimplification: Float = 0
        let count = max(region.pixelCount, 1)

        for index in region.pixelIndices {
            sumStructure += planValue(plan.protectedStructures, at: index)
            sumGradient += planValue(plan.protectedGradients, at: index)
            sumSimplification += planValue(plan.simplificationZones, at: index)
        }

        let meanStructure = sumStructure / Float(count)
        let meanGradient = sumGradient / Float(count)
        let meanSimplification = sumSimplification / Float(count)
        let meanGrowth = region.meanPreferredGrowth
        let meanBoundary = region.meanBoundaryStrength

        let importance =
            (0.35 * meanStructure)
            + (0.20 * region.seed.localImportance)
            + (0.15 * meanGrowth)
            + (0.15 * meanGradient)
            + (0.15 * (1 - meanSimplification))

        return RegionEvaluation(
            id: region.id,
            pixelCount: region.pixelCount,
            meanStructure: meanStructure,
            meanGradient: meanGradient,
            meanSimplification: meanSimplification,
            meanPreferredGrowth: meanGrowth,
            meanBoundaryStrength: meanBoundary,
            seedLocalImportance: region.seed.localImportance,
            seedConfidence: region.seed.confidence,
            importanceScore: min(max(importance, 0), 1)
        )
    }

    private func classify(_ evaluation: RegionEvaluation) -> RegionBudgetClassification {
        // Important structures always justify an independent region.
        if evaluation.meanStructure >= Self.structurePreserveThreshold
            || evaluation.seedLocalImportance >= Self.seedImportancePreserveThreshold
        {
            return .preserve
        }

        // Tiny / noisy fragments do not deserve independence.
        if evaluation.pixelCount <= Self.tinyPixelLimit, evaluation.meanStructure < 0.35 {
            return .stronglyPreferMerge
        }

        if evaluation.pixelCount <= Self.smallPixelLimit,
           evaluation.meanSimplification >= 0.50,
           evaluation.importanceScore < 0.40
        {
            return .stronglyPreferMerge
        }

        if evaluation.importanceScore >= Self.importancePreserveThreshold {
            return .preserve
        }

        // Silhouette / boundary detail of reasonable size — keep.
        if evaluation.pixelCount > Self.smallPixelLimit,
           evaluation.meanBoundaryStrength >= 0.35,
           evaluation.importanceScore >= 0.32
        {
            return .preserve
        }

        if evaluation.importanceScore < Self.importanceStrongMergeThreshold
            || (evaluation.meanSimplification >= 0.55 && evaluation.importanceScore < 0.40)
        {
            return .stronglyPreferMerge
        }

        return .preferMerge
    }

    // MARK: - Neighbours

    private struct AdjacencyEdge {
        let regionA: UInt32
        let regionB: UInt32
        let sharedBoundaryLength: Int
        let meanBoundaryStrength: Float
    }

    private struct AdjacencyGraph {
        let neighboursByRegion: [UInt32: [UInt32]]
        let edgesByPair: [EdgeKey: AdjacencyEdge]
    }

    private struct EdgeKey: Hashable {
        let low: UInt32
        let high: UInt32

        init(_ a: UInt32, _ b: UInt32) {
            if a < b {
                self.low = a
                self.high = b
            } else {
                self.low = b
                self.high = a
            }
        }
    }

    private func buildAdjacency(
        regions: [BuiltRegion],
        width: Int,
        height: Int,
        plan: PaintabilityPlan
    ) -> AdjacencyGraph {
        var ownership = [UInt32](repeating: 0, count: width * height)
        for region in regions {
            for index in region.pixelIndices where index >= 0 && index < ownership.count {
                ownership[index] = region.id
            }
        }

        var lengthByPair: [EdgeKey: Int] = [:]
        var boundarySumByPair: [EdgeKey: Float] = [:]

        let totalPixels = width * height
        var scanned = 0
        for y in 0..<height {
            for x in 0..<width {
                scanned += 1
                #if DEBUG
                HangTrace.loopTick(
                    "RegionBudget.adjacencyScan",
                    index: scanned,
                    total: totalPixels,
                    interval: max(totalPixels / 10, 50_000)
                )
                #endif
                let index = (y * width) + x
                let label = ownership[index]
                guard label > 0 else { continue }

                if x + 1 < width {
                    let right = ownership[index + 1]
                    if right > 0, right != label {
                        let key = EdgeKey(label, right)
                        lengthByPair[key, default: 0] += 1
                        let edgeBoundary = max(
                            planValue(plan.protectedBoundaries, at: index),
                            planValue(plan.protectedBoundaries, at: index + 1)
                        )
                        boundarySumByPair[key, default: 0] += edgeBoundary
                    }
                }

                if y + 1 < height {
                    let belowIndex = index + width
                    let below = ownership[belowIndex]
                    if below > 0, below != label {
                        let key = EdgeKey(label, below)
                        lengthByPair[key, default: 0] += 1
                        let edgeBoundary = max(
                            planValue(plan.protectedBoundaries, at: index),
                            planValue(plan.protectedBoundaries, at: belowIndex)
                        )
                        boundarySumByPair[key, default: 0] += edgeBoundary
                    }
                }
            }
        }

        var neighboursByRegion: [UInt32: Set<UInt32>] = [:]
        var edgesByPair: [EdgeKey: AdjacencyEdge] = [:]

        for (key, length) in lengthByPair {
            let meanBoundary = boundarySumByPair[key, default: 0] / Float(max(length, 1))
            let edge = AdjacencyEdge(
                regionA: key.low,
                regionB: key.high,
                sharedBoundaryLength: length,
                meanBoundaryStrength: meanBoundary
            )
            edgesByPair[key] = edge
            neighboursByRegion[key.low, default: []].insert(key.high)
            neighboursByRegion[key.high, default: []].insert(key.low)
        }

        let sortedNeighbours = neighboursByRegion.mapValues { Array($0).sorted() }
        return AdjacencyGraph(neighboursByRegion: sortedNeighbours, edgesByPair: edgesByPair)
    }

    private func applyNeighboursAndMergeTargets(
        regions: [BuiltRegion],
        evaluations: [UInt32: RegionEvaluation],
        adjacency: AdjacencyGraph
    ) -> [BuiltRegion] {
        let byID = Dictionary(uniqueKeysWithValues: regions.map { ($0.id, $0) })

        return regions.map { region in
            let neighbours = adjacency.neighboursByRegion[region.id] ?? []
            let mergeTargets: [UInt32]
            if region.budgetClassification == .preserve || neighbours.isEmpty {
                mergeTargets = []
            } else {
                mergeTargets = rankMergeTargets(
                    region: region,
                    neighbours: neighbours,
                    evaluations: evaluations,
                    regionsByID: byID,
                    adjacency: adjacency
                )
            }
            return annotated(
                region,
                classification: region.budgetClassification,
                neighbours: neighbours,
                mergeTargets: mergeTargets
            )
        }
    }

    private func rankMergeTargets(
        region: BuiltRegion,
        neighbours: [UInt32],
        evaluations: [UInt32: RegionEvaluation],
        regionsByID: [UInt32: BuiltRegion],
        adjacency: AdjacencyGraph
    ) -> [UInt32] {
        let selfEval = evaluations[region.id]
        let maxShared = neighbours
            .compactMap { adjacency.edgesByPair[EdgeKey(region.id, $0)]?.sharedBoundaryLength }
            .max() ?? 1

        struct ScoredTarget {
            let id: UInt32
            let score: Float
        }

        var scored: [ScoredTarget] = []
        scored.reserveCapacity(neighbours.count)

        for neighbourID in neighbours {
            guard let neighbour = regionsByID[neighbourID] else { continue }
            let neighbourEval = evaluations[neighbourID]
            let edge = adjacency.edgesByPair[EdgeKey(region.id, neighbourID)]
            let sharedLength = edge?.sharedBoundaryLength ?? 0
            let edgeBoundary = edge?.meanBoundaryStrength ?? region.meanBoundaryStrength

            let colourScore = colourCompatibility(
                region.quantisedColourKey,
                neighbour.quantisedColourKey
            )
            let sharedScore = Float(sharedLength) / Float(max(maxShared, 1))
            let boundaryOpen = 1 - edgeBoundary
            let growthScore = max(
                selfEval?.meanPreferredGrowth ?? region.meanPreferredGrowth,
                neighbourEval?.meanPreferredGrowth ?? neighbour.meanPreferredGrowth
            )
            let gradientScore = max(
                selfEval?.meanGradient ?? 0,
                neighbourEval?.meanGradient ?? 0
            )
            let simplificationScore = selfEval?.meanSimplification ?? 0
            let absorbIntoImportance = neighbourEval?.meanStructure
                ?? neighbour.seed.localImportance

            let score =
                (0.28 * colourScore)
                + (0.18 * sharedScore)
                + (0.16 * boundaryOpen)
                + (0.14 * growthScore)
                + (0.10 * gradientScore)
                + (0.08 * simplificationScore)
                + (0.06 * absorbIntoImportance)

            scored.append(ScoredTarget(id: neighbourID, score: score))
        }

        scored.sort {
            if $0.score != $1.score { return $0.score > $1.score }
            return $0.id < $1.id
        }
        return scored.map(\.id)
    }

    private func colourCompatibility(_ a: UInt32, _ b: UInt32) -> Float {
        if a == b { return 1 }
        let ar = Float((a >> 16) & 0xFF)
        let ag = Float((a >> 8) & 0xFF)
        let ab = Float(a & 0xFF)
        let br = Float((b >> 16) & 0xFF)
        let bg = Float((b >> 8) & 0xFF)
        let bb = Float(b & 0xFF)
        let distance = sqrt((ar - br) * (ar - br) + (ag - bg) * (ag - bg) + (ab - bb) * (ab - bb))
        let normalised = distance / (255 * sqrt(3) as Float)
        return max(0, 1 - normalised)
    }

    // MARK: - Simple absorption

    private func absorbTinyRegions(
        regions: inout [BuiltRegion],
        width: Int,
        height: Int,
        plan: PaintabilityPlan
    ) -> Int {
        let budget = plan.regionBudget
        let minimum = budget.minimumRegionCount ?? 0
        let target = budget.targetRegionCount
        let maximum = budget.maximumRegionCount

        var absorbedCount = 0
        var changed = true
        #if DEBUG
        var absorbPasses = 0
        let absorbPassCap = max((regions.count) * 2, 100)
        #endif

        while changed {
            changed = false
            let count = regions.count
            guard count > minimum else { break }

            let overMaximum = maximum.map { count > $0 } ?? false
            let overTarget = target.map { count > $0 } ?? false
            guard overMaximum || overTarget else { break }

            #if DEBUG
            absorbPasses += 1
            HangTrace.loopTick(
                "RegionBudget.absorbPass",
                index: absorbPasses,
                interval: 1
            )
            HangTrace.progress(
                "RegionBudget absorb pass | #\(absorbPasses) regions=\(count) "
                    + "overMax=\(overMaximum) overTarget=\(overTarget) absorbed=\(absorbedCount)"
            )
            if absorbPasses > absorbPassCap {
                HangTrace.progress(
                    "STUCK RegionBudget absorb loop | passes=\(absorbPasses) "
                        + "regions=\(count) absorbed=\(absorbedCount) cap=\(absorbPassCap)"
                )
                assertionFailure("RegionBudget absorbTinyRegions exceeded diagnostic pass cap")
            }
            #endif

            // Rebuild adjacency each pass so merge targets stay valid.
            #if DEBUG
            HangTrace.enter("RegionBudget.buildAdjacency", detail: "pass=\(absorbPasses)")
            #endif
            let adjacency = buildAdjacency(
                regions: regions,
                width: width,
                height: height,
                plan: plan
            )
            #if DEBUG
            HangTrace.leave("RegionBudget.buildAdjacency", detail: "pass=\(absorbPasses)")
            #endif
            let evals = Dictionary(
                uniqueKeysWithValues: regions.map { ($0.id, evaluate($0, plan: plan)) }
            )
            regions = applyNeighboursAndMergeTargets(
                regions: regions.map { region in
                    let evaluation = evals[region.id] ?? evaluate(region, plan: plan)
                    return annotated(
                        region,
                        classification: classify(evaluation),
                        neighbours: [],
                        mergeTargets: []
                    )
                },
                evaluations: evals,
                adjacency: adjacency
            )

            // Prefer absorbing the least important tiny StronglyPreferMerge region.
            let candidates = regions
                .filter { region in
                    region.budgetClassification == .stronglyPreferMerge
                        && region.pixelCount <= Self.absorbablePixelLimit
                        && !region.preferredMergeTargetIDs.isEmpty
                }
                .sorted(by: absorbOrder(evals))

            guard let victim = candidates.first,
                  let targetID = victim.preferredMergeTargetIDs.first,
                  let survivorIndex = regions.firstIndex(where: { $0.id == targetID }),
                  let victimIndex = regions.firstIndex(where: { $0.id == victim.id }),
                  regions.count - 1 >= minimum
            else {
                break
            }

            // When only over target (not max), absorb only the smallest speckles.
            if !overMaximum, overTarget, victim.pixelCount > Self.tinyPixelLimit {
                break
            }

            let survivor = regions[survivorIndex]
            let absorbedRegion = absorb(
                victim,
                into: survivor,
                width: width,
                plan: plan
            )

            var next = regions
            // Remove victim first when its index is higher so survivorIndex stays valid.
            if victimIndex > survivorIndex {
                next.remove(at: victimIndex)
                next[survivorIndex] = absorbedRegion
            } else {
                next.remove(at: victimIndex)
                guard let updatedSurvivorIndex = next.firstIndex(where: { $0.id == targetID }) else {
                    break
                }
                next[updatedSurvivorIndex] = absorbedRegion
            }
            regions = next

            absorbedCount += 1
            changed = true
        }

        return absorbedCount
    }

    private func absorbOrder(
        _ evaluations: [UInt32: RegionEvaluation]
    ) -> (BuiltRegion, BuiltRegion) -> Bool {
        { lhs, rhs in
            if lhs.pixelCount != rhs.pixelCount {
                return lhs.pixelCount < rhs.pixelCount
            }
            let leftImportance = evaluations[lhs.id]?.importanceScore ?? 0
            let rightImportance = evaluations[rhs.id]?.importanceScore ?? 0
            if leftImportance != rightImportance {
                return leftImportance < rightImportance
            }
            return lhs.id < rhs.id
        }
    }

    private func absorb(
        _ victim: BuiltRegion,
        into survivor: BuiltRegion,
        width: Int,
        plan: PaintabilityPlan
    ) -> BuiltRegion {
        var pixels = survivor.pixelIndices + victim.pixelIndices
        pixels.sort()
        pixels = uniqueSorted(pixels)

        var minX = Int.max
        var maxX = Int.min
        var minY = Int.max
        var maxY = Int.min
        var sumGrowth: Float = 0
        var sumBoundary: Float = 0

        for index in pixels {
            let px = index % width
            let py = index / width
            minX = min(minX, px)
            maxX = max(maxX, px)
            minY = min(minY, py)
            maxY = max(maxY, py)
            sumGrowth += planValue(plan.preferredRegionGrowth, at: index)
            sumBoundary += planValue(plan.protectedBoundaries, at: index)
        }

        let count = Float(pixels.count)
        return BuiltRegion(
            id: survivor.id,
            seed: survivor.seed,
            pixelIndices: pixels,
            quantisedColourKey: survivor.quantisedColourKey,
            minX: minX,
            maxX: maxX,
            minY: minY,
            maxY: maxY,
            meanPreferredGrowth: sumGrowth / count,
            meanBoundaryStrength: sumBoundary / count,
            budgetClassification: survivor.budgetClassification,
            neighbourRegionIDs: [],
            preferredMergeTargetIDs: []
        )
    }

    private func uniqueSorted(_ values: [Int]) -> [Int] {
        guard !values.isEmpty else { return [] }
        var result: [Int] = []
        result.reserveCapacity(values.count)
        var previous: Int?
        for value in values {
            if value != previous {
                result.append(value)
                previous = value
            }
        }
        return result
    }

    private func annotated(
        _ region: BuiltRegion,
        classification: RegionBudgetClassification,
        neighbours: [UInt32],
        mergeTargets: [UInt32]
    ) -> BuiltRegion {
        BuiltRegion(
            id: region.id,
            seed: region.seed,
            pixelIndices: region.pixelIndices,
            quantisedColourKey: region.quantisedColourKey,
            minX: region.minX,
            maxX: region.maxX,
            minY: region.minY,
            maxY: region.maxY,
            meanPreferredGrowth: region.meanPreferredGrowth,
            meanBoundaryStrength: region.meanBoundaryStrength,
            budgetClassification: classification,
            neighbourRegionIDs: neighbours,
            preferredMergeTargetIDs: mergeTargets
        )
    }

    // MARK: - Plan access

    private func planValue(_ field: ProtectedStructurePlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: ProtectedGradientPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: SimplificationZonePlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: PreferredRegionGrowthPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0.55 }
        return field.strengths[index]
    }

    private func planValue(_ field: ProtectedBoundaryPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }
}

/// Placeholder budget controller — no classification, neighbours, or absorption.
nonisolated struct PlaceholderRegionBudgetController: RegionBudgetControlling {
    func enforceBudget(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> RegionBudgetResult {
        let diagnostics = RegionBudgetDiagnostics.make(
            regions: regions,
            budget: context.plan.regionBudget,
            absorbedCount: 0
        )
        return RegionBudgetResult(regions: regions, diagnostics: diagnostics)
    }
}
