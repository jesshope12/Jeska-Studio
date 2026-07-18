//
//  RegionGrowthEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Grows regions from seeds across the quantised image.
///
/// # Responsibility
///
/// Expand each `RegionSeed` into a `BuiltRegion` by asking, for every candidate
/// neighbour: “Should this pixel belong to this paint region?” Decisions use
/// the quantised image and `PaintabilityPlan` only — not Visual Analysis maps.
///
/// # Architectural rule
///
/// Receives only `RegionBuilderContext` plus seeds (includes `DifficultyProfile`).
/// Must not read Visual Analysis maps — plan fields already encode those decisions.
/// Sprint G4.1: profile intent is unread.
nonisolated protocol RegionGrowthEngine: Sendable {
    func growRegions(
        context: RegionBuilderContext,
        seeds: [RegionSeed]
    ) throws -> [BuiltRegion]
}

/// Deterministic plan-guided region growth (Sprint G4.2).
///
/// # Philosophy
///
/// Not Connected Components, not flood fill, not “same colour ⇒ same region”.
/// Colour compatibility is required but never sufficient; the PaintabilityPlan
/// must also allow expansion.
///
/// # Algorithm
///
/// 1. Read quantised RGB keys from the image.
/// 2. Sort seeds by `confidence` descending, then `id` ascending (stable competition order).
/// 3. Maintain a global ownership map (`0` = free). Each pixel belongs to at most one region.
/// 4. For each seed in order, if its pixel is free, claim it and grow with a
///    best-first frontier (highest expansion confidence first; ties by `y`, `x`).
/// 5. A 4-neighbour may be claimed when:
///    - it is unowned,
///    - colour is compatible (same key, or soft ramp: preferred growth + gradient
///      protection with low boundary),
///    - protected boundary is not significant,
///    - simplification does not block the step,
///    - expansion confidence ≥ threshold.
/// 6. Earlier / higher-confidence seeds win contested pixels by growing first.
///
/// Unassigned pixels are left for Coverage (later). No merging or hole filling.
nonisolated struct DeterministicRegionGrowthEngine: RegionGrowthEngine {
    /// Boundary strength at/above which expansion stops.
    private static let significantBoundary: Float = 0.50
    /// Minimum expansion confidence to claim a neighbour.
    private static let minimumExpansionConfidence: Float = 0.22
    /// Soft-ramp: minimum preferred growth to cross a colour step.
    private static let softRampGrowthMinimum: Float = 0.40
    /// Soft-ramp: minimum gradient protection to cross a colour step.
    private static let softRampGradientMinimum: Float = 0.12
    /// Soft-ramp: maximum boundary allowed when crossing a colour step.
    private static let softRampBoundaryMaximum: Float = 0.40
    /// Simplification strength that blocks cross-colour expansion.
    private static let simplificationColourBlock: Float = 0.75

    enum GrowthError: Error {
        case dimensionMismatch
    }

    func growRegions(
        context: RegionBuilderContext,
        seeds: [RegionSeed]
    ) throws -> [BuiltRegion] {
        let plan = context.plan
        let image = context.quantisation.quantisedImage
        let width = image.width
        let height = image.height
        #if DEBUG
        HangTrace.begin(.regionGrowth, detail: "\(width)×\(height) seeds=\(seeds.count)")
        print("[GenerationV2] Region Growth BEGIN | \(width)×\(height) seeds=\(seeds.count)")
        #endif
        guard width > 0, height > 0 else {
            #if DEBUG
            HangTrace.end(.regionGrowth, detail: "empty image")
            print("[GenerationV2] Region Growth END | regions=0")
            #endif
            return []
        }

        if plan.width != 0 || plan.height != 0 {
            guard plan.width == width, plan.height == height else {
                throw GrowthError.dimensionMismatch
            }
        }

        #if DEBUG
        HangTrace.enter("RegionGrowth.extractRGB")
        #endif
        let (pixels, extractedWidth, extractedHeight) = try PixelBuffer.extractRGB(from: image)
        guard extractedWidth == width, extractedHeight == height, pixels.count == width * height else {
            throw GrowthError.dimensionMismatch
        }
        #if DEBUG
        HangTrace.leave("RegionGrowth.extractRGB", detail: "pixels=\(pixels.count)")
        HangTrace.enter("RegionGrowth.buildColourKeys")
        #endif

        var colourKeys = [UInt32](repeating: 0, count: pixels.count)
        for index in pixels.indices {
            colourKeys[index] = rgbKey(pixels[index])
            #if DEBUG
            HangTrace.loopTick(
                "RegionGrowth.colourKeys",
                index: index + 1,
                total: pixels.count,
                interval: max(pixels.count / 10, 50_000)
            )
            #endif
        }
        #if DEBUG
        HangTrace.leave("RegionGrowth.buildColourKeys")
        HangTrace.enter("RegionGrowth.growAllSeeds", detail: "seeds=\(seeds.count)")
        #endif

        var ownership = [UInt32](repeating: 0, count: pixels.count)
        let orderedSeeds = seeds.sorted(by: Self.seedOrder)
        var regions: [BuiltRegion] = []
        regions.reserveCapacity(orderedSeeds.count)

        var seedOrdinal = 0
        for seed in orderedSeeds {
            seedOrdinal += 1
            #if DEBUG
            HangTrace.loopTick(
                "RegionGrowth.seedLoop",
                index: seedOrdinal,
                total: orderedSeeds.count,
                interval: max(1, orderedSeeds.count / 20)
            )
            #endif
            guard seed.x >= 0, seed.y >= 0, seed.x < width, seed.y < height else { continue }
            let seedIndex = (seed.y * width) + seed.x
            guard ownership[seedIndex] == 0 else { continue }

            #if DEBUG
            HangTrace.enter(
                "RegionGrowth.growOneRegion",
                detail: "seed=\(seed.id) (\(seed.x),\(seed.y)) ordinal=\(seedOrdinal)/\(orderedSeeds.count)"
            )
            #endif
            let region = growOneRegion(
                seed: seed,
                width: width,
                height: height,
                colourKeys: colourKeys,
                plan: plan,
                ownership: &ownership
            )
            #if DEBUG
            HangTrace.leave(
                "RegionGrowth.growOneRegion",
                detail: "seed=\(seed.id) pixels=\(region.pixelCount)"
            )
            #endif
            if region.pixelCount > 0 {
                regions.append(region)
            }
        }

        // Stable output order by region id (seed id).
        let sorted = regions.sorted { $0.id < $1.id }
        #if DEBUG
        let ownedPixels = ownership.reduce(0) { $0 + ($1 == 0 ? 0 : 1) }
        HangTrace.leave(
            "RegionGrowth.growAllSeeds",
            detail: "regions=\(sorted.count) ownedPixels=\(ownedPixels)/\(pixels.count)"
        )
        HangTrace.end(
            .regionGrowth,
            detail: "regions=\(sorted.count) ownedPixels=\(ownedPixels)/\(pixels.count)"
        )
        print(
            "[GenerationV2] Region Growth END | regions=\(sorted.count) "
                + "owned=\(ownedPixels)/\(pixels.count)"
        )
        #endif
        return sorted
    }

    // MARK: - Per-seed growth

    private func growOneRegion(
        seed: RegionSeed,
        width: Int,
        height: Int,
        colourKeys: [UInt32],
        plan: PaintabilityPlan,
        ownership: inout [UInt32]
    ) -> BuiltRegion {
        let regionID = seed.id
        let regionColour = seed.quantisedColourKey
        let seedIndex = (seed.y * width) + seed.x

        var ownedIndices: [Int] = [seedIndex]
        ownership[seedIndex] = regionID

        var sumGrowth = planValue(plan.preferredRegionGrowth, at: seedIndex)
        var sumBoundary = planValue(plan.protectedBoundaries, at: seedIndex)
        var minX = seed.x
        var maxX = seed.x
        var minY = seed.y
        var maxY = seed.y

        // Best-first frontier: (confidence, y, x, index)
        var frontier: [FrontierItem] = []
        enqueueNeighbours(
            ofX: seed.x,
            y: seed.y,
            width: width,
            height: height,
            regionColour: regionColour,
            colourKeys: colourKeys,
            plan: plan,
            ownership: ownership,
            frontier: &frontier
        )

        #if DEBUG
        var frontierIterations = 0
        var assignedThisRegion = 1
        var skippedOwned = 0
        var skippedConfidence = 0
        var lastFrontierCount = frontier.count
        var stagnantNoAssign = 0
        var dequeueCounts: [Int: Int] = [:]
        let pixelBudget = width * height
        let diagnosticCap = max(pixelBudget * 8, 10_000)
        #endif

        while !frontier.isEmpty {
            #if DEBUG
            frontierIterations += 1
            let frontierBefore = frontier.count
            HangTrace.loopTick(
                "RegionGrowth.frontier",
                index: frontierIterations,
                interval: 2_000
            )
            if frontierIterations % 2_000 == 0 {
                HangTrace.progress(
                    "RegionGrowth frontier | seed=\(regionID) iter=\(frontierIterations) "
                        + "frontier=\(frontierBefore) owned=\(ownedIndices.count) "
                        + "assigned=\(assignedThisRegion) skipOwned=\(skippedOwned) "
                        + "skipConf=\(skippedConfidence) stagnant=\(stagnantNoAssign)"
                )
            }
            if frontierIterations > diagnosticCap {
                HangTrace.progress(
                    "STUCK RegionGrowth non-terminating frontier | seed=\(regionID) "
                        + "iter=\(frontierIterations) frontier=\(frontierBefore) "
                        + "owned=\(ownedIndices.count) cap=\(diagnosticCap)"
                )
                assertionFailure(
                    "RegionGrowth frontier exceeded diagnostic cap for seed \(regionID)"
                )
            }
            #endif

            frontier.sort(by: Self.frontierOrder)
            let next = frontier.removeFirst()

            #if DEBUG
            let priorVisits = dequeueCounts[next.index, default: 0] + 1
            dequeueCounts[next.index] = priorVisits
            if priorVisits > 64 {
                HangTrace.progress(
                    "STUCK RegionGrowth repeated pixel | seed=\(regionID) "
                        + "index=\(next.index) visits=\(priorVisits) "
                        + "frontier=\(frontier.count) owned=\(ownership[next.index])"
                )
                assertionFailure(
                    "RegionGrowth repeatedly dequeued pixel \(next.index) (\(priorVisits) times)"
                )
            }
            #endif

            if ownership[next.index] != 0 {
                #if DEBUG
                skippedOwned += 1
                stagnantNoAssign += 1
                #endif
                continue
            }

            guard let confidence = expansionConfidence(
                regionColour: regionColour,
                pixelKey: colourKeys[next.index],
                boundary: planValue(plan.protectedBoundaries, at: next.index),
                growth: planValue(plan.preferredRegionGrowth, at: next.index),
                gradient: planValue(plan.protectedGradients, at: next.index),
                simplification: planValue(plan.simplificationZones, at: next.index)
            ) else {
                #if DEBUG
                skippedConfidence += 1
                stagnantNoAssign += 1
                #endif
                continue
            }

            // Re-check confidence matches what was queued (plan is static; OK).
            _ = confidence

            ownership[next.index] = regionID
            ownedIndices.append(next.index)
            sumGrowth += planValue(plan.preferredRegionGrowth, at: next.index)
            sumBoundary += planValue(plan.protectedBoundaries, at: next.index)
            minX = min(minX, next.x)
            maxX = max(maxX, next.x)
            minY = min(minY, next.y)
            maxY = max(maxY, next.y)

            #if DEBUG
            assignedThisRegion += 1
            stagnantNoAssign = 0
            #endif

            enqueueNeighbours(
                ofX: next.x,
                y: next.y,
                width: width,
                height: height,
                regionColour: regionColour,
                colourKeys: colourKeys,
                plan: plan,
                ownership: ownership,
                frontier: &frontier
            )

            #if DEBUG
            let frontierAfter = frontier.count
            if frontierAfter >= frontierBefore, assignedThisRegion > 1 {
                // Popped one item but frontier did not shrink — possible re-enqueue storm.
                if frontierIterations % 500 == 0 {
                    HangTrace.progress(
                        "RegionGrowth frontier not shrinking | seed=\(regionID) "
                            + "before=\(frontierBefore) after=\(frontierAfter) "
                            + "iter=\(frontierIterations)"
                    )
                }
            }
            if frontierAfter == lastFrontierCount {
                // size unchanged across an assign path is unusual; track via stagnantNoAssign above
            }
            lastFrontierCount = frontierAfter
            if stagnantNoAssign > 100_000 {
                HangTrace.progress(
                    "STUCK RegionGrowth queue stagnating | seed=\(regionID) "
                        + "stagnant=\(stagnantNoAssign) frontier=\(frontierAfter) "
                        + "owned=\(ownedIndices.count)"
                )
                assertionFailure(
                    "RegionGrowth frontier stagnating without assignments for seed \(regionID)"
                )
            }
            #endif
        }

        ownedIndices.sort()
        let count = Float(ownedIndices.count)
        return BuiltRegion(
            id: regionID,
            seed: seed,
            pixelIndices: ownedIndices,
            quantisedColourKey: regionColour,
            minX: minX,
            maxX: maxX,
            minY: minY,
            maxY: maxY,
            meanPreferredGrowth: sumGrowth / count,
            meanBoundaryStrength: sumBoundary / count,
            // Budget stage fills classification, neighbours, and merge targets.
            budgetClassification: .preserve,
            neighbourRegionIDs: [],
            preferredMergeTargetIDs: []
        )
    }

    private struct FrontierItem {
        let confidence: Float
        let x: Int
        let y: Int
        let index: Int
    }

    private func enqueueNeighbours(
        ofX x: Int,
        y: Int,
        width: Int,
        height: Int,
        regionColour: UInt32,
        colourKeys: [UInt32],
        plan: PaintabilityPlan,
        ownership: [UInt32],
        frontier: inout [FrontierItem]
    ) {
        let deltas = [(0, -1), (1, 0), (0, 1), (-1, 0)]
        for (dx, dy) in deltas {
            let nx = x + dx
            let ny = y + dy
            guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
            let index = (ny * width) + nx
            guard ownership[index] == 0 else { continue }

            let boundary = planValue(plan.protectedBoundaries, at: index)
            let growth = planValue(plan.preferredRegionGrowth, at: index)
            let gradient = planValue(plan.protectedGradients, at: index)
            let simplification = planValue(plan.simplificationZones, at: index)

            guard let confidence = expansionConfidence(
                regionColour: regionColour,
                pixelKey: colourKeys[index],
                boundary: boundary,
                growth: growth,
                gradient: gradient,
                simplification: simplification
            ) else {
                continue
            }

            frontier.append(
                FrontierItem(confidence: confidence, x: nx, y: ny, index: index)
            )
        }
    }

    /// Returns expansion confidence, or `nil` when growth must stop.
    private func expansionConfidence(
        regionColour: UInt32,
        pixelKey: UInt32,
        boundary: Float,
        growth: Float,
        gradient: Float,
        simplification: Float
    ) -> Float? {
        if boundary >= Self.significantBoundary {
            return nil
        }

        let sameColour = regionColour == pixelKey
        if !sameColour {
            // Soft ramp across a palette step — plan must explicitly support it.
            guard growth >= Self.softRampGrowthMinimum,
                  gradient >= Self.softRampGradientMinimum,
                  boundary < Self.softRampBoundaryMaximum,
                  simplification < Self.simplificationColourBlock
            else {
                return nil
            }
        }

        let open = 1 - boundary
        let growthFactor: Float = sameColour
            ? max(0.70, 0.35 + 0.65 * growth)
            : (0.35 + 0.65 * growth)
        let simplifyFactor = 1 - (0.55 * simplification)
        let colourFactor: Float = sameColour ? 1.0 : 0.85
        let score = open * growthFactor * simplifyFactor * colourFactor

        guard score >= Self.minimumExpansionConfidence else { return nil }
        return min(score, 1)
    }

    // MARK: - Ordering / plan access

    private static func seedOrder(_ lhs: RegionSeed, _ rhs: RegionSeed) -> Bool {
        if lhs.confidence != rhs.confidence { return lhs.confidence > rhs.confidence }
        return lhs.id < rhs.id
    }

    private static func frontierOrder(_ lhs: FrontierItem, _ rhs: FrontierItem) -> Bool {
        if lhs.confidence != rhs.confidence { return lhs.confidence > rhs.confidence }
        if lhs.y != rhs.y { return lhs.y < rhs.y }
        return lhs.x < rhs.x
    }

    private func planValue(_ field: ProtectedBoundaryPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: PreferredRegionGrowthPlan, at index: Int) -> Float {
        // Placeholder plan: neutral growth so same-colour expansion can proceed.
        guard !field.isPlaceholder, index < field.strengths.count else { return 0.55 }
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

    private func rgbKey(_ pixel: PixelBuffer.RGBPixel) -> UInt32 {
        let red = UInt32(clamping: Int((pixel.x * 255).rounded()))
        let green = UInt32(clamping: Int((pixel.y * 255).rounded()))
        let blue = UInt32(clamping: Int((pixel.z * 255).rounded()))
        return (red << 16) | (green << 8) | blue
    }
}

/// Compatibility placeholder — forwards to `DeterministicRegionGrowthEngine`.
nonisolated struct PlaceholderRegionGrowthEngine: RegionGrowthEngine {
    private let engine = DeterministicRegionGrowthEngine()

    func growRegions(
        context: RegionBuilderContext,
        seeds: [RegionSeed]
    ) throws -> [BuiltRegion] {
        try engine.growRegions(context: context, seeds: seeds)
    }
}
