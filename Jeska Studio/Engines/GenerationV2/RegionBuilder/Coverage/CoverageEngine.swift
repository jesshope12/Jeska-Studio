//
//  CoverageEngine.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 16/07/2026.
//

import CoreGraphics
import Foundation

/// Ensures the built region set covers the full quantised image.
///
/// # Responsibility
///
/// Assign every remaining unassigned pixel to an existing neighbouring
/// `BuiltRegion` using deterministic, plan-guided rules. Does **not** create
/// regions, split regions, refine geometry, or optimise shapes.
///
/// # Architectural rule
///
/// Uses quantised image dimensions, plan, and `DifficultyProfile` from
/// `RegionBuilderContext`. Profile intent is unread in G4.1.
/// Must not read Visual Analysis maps.
nonisolated protocol CoverageEngine: Sendable {
    func ensureCoverage(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> CoverageResult
}

/// Result of a coverage pass.
nonisolated struct CoverageResult: Sendable {
    /// Regions after coverage fill-in (complete ownership when `isComplete`).
    let regions: [BuiltRegion]
    /// `true` when every image pixel belongs to exactly one region.
    let isComplete: Bool
    /// Coverage tallies for benchmarking against prior Region Builder stages.
    let diagnostics: CoverageDiagnostics
}

/// Snapshot of coverage completion progress (Sprint G4.4).
///
/// Sprint G4.3b: optionally carries `internalProfile` (phase timings + counters).
/// Profile data is diagnostics-only and does not affect generation behaviour.
nonisolated struct CoverageDiagnostics: Sendable, Equatable {
    let totalPixels: Int
    let assignedPixels: Int
    let unassignedPixels: Int
    /// `assignedPixels / totalPixels` as a percentage in `0...100`.
    let coveragePercentage: Float
    /// Pixels that were free before Coverage and owned afterward.
    let pixelsAssignedDuringCoverage: Int
    /// Internal phase timings and counters (Sprint G4.3b; diagnostics only).
    let internalProfile: CoverageInternalProfile

    static func make(
        totalPixels: Int,
        assignedAfter: Int,
        pixelsAssignedDuringCoverage: Int,
        internalProfile: CoverageInternalProfile = .zero
    ) -> CoverageDiagnostics {
        let unassigned = max(totalPixels - assignedAfter, 0)
        let percentage: Float
        if totalPixels > 0 {
            percentage = (Float(assignedAfter) / Float(totalPixels)) * 100
        } else {
            percentage = 100
        }
        return CoverageDiagnostics(
            totalPixels: totalPixels,
            assignedPixels: assignedAfter,
            unassignedPixels: unassigned,
            coveragePercentage: percentage,
            pixelsAssignedDuringCoverage: pixelsAssignedDuringCoverage,
            internalProfile: internalProfile
        )
    }

    static let empty = CoverageDiagnostics(
        totalPixels: 0,
        assignedPixels: 0,
        unassignedPixels: 0,
        coveragePercentage: 100,
        pixelsAssignedDuringCoverage: 0,
        internalProfile: .zero
    )
}

/// Deterministic coverage completion (Sprint G4.4).
///
/// # Philosophy
///
/// Coverage only closes gaps left by Growth and Budget. Existing region
/// identity, classification, and colour keys are preserved; unassigned pixels
/// join the most appropriate neighbouring region.
///
/// # Algorithm
///
/// 1. Build ownership from existing regions (`0` = free).
/// 2. Iterative frontier expansion: each free pixel adjacent to an owned
///    neighbour is scored against candidate regions (colour, growth, gradient,
///    boundary, simplification, seed confidence). Highest score wins; ties by
///    region size then region id; frontier order by score, then `(y, x)`.
/// 3. Strong protected boundaries block normal expansion; soft ramps require
///    gradient / growth support for cross-colour steps.
/// 4. Leftover pixels (blocked or isolated) are resolved with relaxed ranking
///    against owned 4-neighbours, then nearest owned pixel if needed.
/// 5. Rebuild region pixel lists, bounds, means, and neighbour ids. Budget
///    classifications are kept; merge-target lists are filtered to still-valid
///    neighbours.
///
/// Never creates regions. Identical input ⇒ identical ownership.
nonisolated struct DeterministicCoverageEngine: CoverageEngine {
    /// Boundary strength at/above which normal coverage stops.
    private static let significantBoundary: Float = 0.55
    /// Soft-ramp: minimum preferred growth to cross a colour step.
    private static let softRampGrowthMinimum: Float = 0.35
    /// Soft-ramp: minimum gradient protection to cross a colour step.
    private static let softRampGradientMinimum: Float = 0.10
    /// Soft-ramp: maximum boundary allowed when crossing a colour step.
    private static let softRampBoundaryMaximum: Float = 0.45
    /// Simplification strength that blocks cross-colour normal assignment.
    private static let simplificationColourBlock: Float = 0.80
    /// Minimum normal-assignment score.
    private static let minimumAssignmentScore: Float = 0.18

    enum CoverageError: Error {
        case dimensionMismatch
        case pixelExtractionFailed
    }

    func ensureCoverage(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> CoverageResult {
        let plan = context.plan
        let image = context.quantisation.quantisedImage
        let width = image.width
        let height = image.height
        let totalPixels = width * height

        #if DEBUG
        HangTrace.begin(
            .coverage,
            detail: "\(width)×\(height) regions=\(regions.count)"
        )
        print(
            "[GenerationV2] Coverage BEGIN | \(width)×\(height) regions=\(regions.count)"
        )
        #endif

        guard width > 0, height > 0 else {
            #if DEBUG
            HangTrace.end(.coverage, detail: "empty image")
            print("[GenerationV2] Coverage END | empty")
            #endif
            return CoverageResult(
                regions: regions,
                isComplete: true,
                diagnostics: .empty
            )
        }

        if plan.width != 0 || plan.height != 0 {
            guard plan.width == width, plan.height == height else {
                throw CoverageError.dimensionMismatch
            }
        }

        guard !regions.isEmpty else {
            // Cannot invent regions — report full shortfall.
            #if DEBUG
            HangTrace.end(.coverage, detail: "no regions")
            print("[GenerationV2] Coverage END | no regions")
            #endif
            return CoverageResult(
                regions: [],
                isComplete: false,
                diagnostics: .make(
                    totalPixels: totalPixels,
                    assignedAfter: 0,
                    pixelsAssignedDuringCoverage: 0
                )
            )
        }

        var profile = CoverageProfileAccumulator()

        #if DEBUG
        HangTrace.enter("Coverage.extractRGB")
        #endif
        let rgbMeasured = try PipelineProfiler.measure {
            try PixelBuffer.extractRGB(from: image)
        }
        let (pixels, extractedWidth, extractedHeight) = rgbMeasured.value
        profile.add(rgbMeasured.seconds, to: \.rgbExtractionMilliseconds)
        guard extractedWidth == width, extractedHeight == height, pixels.count == totalPixels else {
            throw CoverageError.dimensionMismatch
        }
        #if DEBUG
        HangTrace.leave("Coverage.extractRGB", detail: "pixels=\(pixels.count)")
        #endif

        let colourKeysMeasured = PipelineProfiler.measure {
            var keys = [UInt32](repeating: 0, count: totalPixels)
            for index in pixels.indices {
                keys[index] = rgbKey(pixels[index])
            }
            return keys
        }
        let colourKeys = colourKeysMeasured.value
        profile.add(colourKeysMeasured.seconds, to: \.colourKeyGenerationMilliseconds)

        let seedingMeasured = PipelineProfiler.measure {
            var ownership = [UInt32](repeating: 0, count: totalPixels)
            let regionMeta = Dictionary(uniqueKeysWithValues: regions.map { ($0.id, $0) })
            var regionSizes: [UInt32: Int] = [:]
            var assignedBefore = 0
            for region in regions {
                regionSizes[region.id] = region.pixelCount
                for index in region.pixelIndices where index >= 0 && index < totalPixels {
                    if ownership[index] == 0 {
                        ownership[index] = region.id
                        assignedBefore += 1
                    }
                }
            }
            return (ownership, regionMeta, regionSizes, assignedBefore)
        }
        profile.add(seedingMeasured.seconds, to: \.ownershipSeedingMilliseconds)
        var ownership = seedingMeasured.value.0
        let regionMeta = seedingMeasured.value.1
        var regionSizes = seedingMeasured.value.2
        let assignedBefore = seedingMeasured.value.3
        #if DEBUG
        HangTrace.progress(
            "Coverage ownership seeded | assignedBefore=\(assignedBefore)/\(totalPixels)"
        )
        HangTrace.enter("Coverage.expandNormal")
        #endif

        let assignedDuringNormal = expandCoverage(
            ownership: &ownership,
            regionSizes: &regionSizes,
            regionMeta: regionMeta,
            colourKeys: colourKeys,
            width: width,
            height: height,
            plan: plan,
            relaxed: false,
            profile: &profile
        )
        #if DEBUG
        HangTrace.leave(
            "Coverage.expandNormal",
            detail: "assigned=\(assignedDuringNormal)"
        )
        HangTrace.enter("Coverage.resolveLeftovers")
        #endif

        let assignedDuringRelaxed = resolveLeftovers(
            ownership: &ownership,
            regionSizes: &regionSizes,
            regionMeta: regionMeta,
            colourKeys: colourKeys,
            width: width,
            height: height,
            plan: plan,
            profile: &profile
        )
        #if DEBUG
        HangTrace.leave(
            "Coverage.resolveLeftovers",
            detail: "assigned=\(assignedDuringRelaxed)"
        )
        #endif

        let pixelsAssignedDuringCoverage = assignedDuringNormal + assignedDuringRelaxed
        let assignedAfter = assignedBefore + pixelsAssignedDuringCoverage
        let isComplete = assignedAfter == totalPixels
        profile.counters.pixelsAssigned = pixelsAssignedDuringCoverage

        #if DEBUG
        HangTrace.enter("Coverage.rebuildRegions")
        #endif
        let rebuildMeasured = PipelineProfiler.measure {
            rebuildRegions(
                from: ownership,
                originals: regions,
                width: width,
                height: height,
                plan: plan
            )
        }
        let rebuilt = rebuildMeasured.value
        profile.add(rebuildMeasured.seconds, to: \.regionRebuildMilliseconds)
        #if DEBUG
        HangTrace.leave("Coverage.rebuildRegions", detail: "regions=\(rebuilt.count)")
        #endif

        let diagnosticsMeasured = PipelineProfiler.measure {
            CoverageDiagnostics.make(
                totalPixels: totalPixels,
                assignedAfter: assignedAfter,
                pixelsAssignedDuringCoverage: pixelsAssignedDuringCoverage,
                internalProfile: profile.snapshot()
            )
        }
        // Attach timing after snapshot so Diagnostics ms is included in the printed profile.
        var diagnostics = diagnosticsMeasured.value
        var finalProfile = diagnostics.internalProfile
        finalProfile.timings.diagnosticsMilliseconds = diagnosticsMeasured.seconds.milliseconds
        diagnostics = CoverageDiagnostics.make(
            totalPixels: diagnostics.totalPixels,
            assignedAfter: diagnostics.assignedPixels,
            pixelsAssignedDuringCoverage: diagnostics.pixelsAssignedDuringCoverage,
            internalProfile: finalProfile
        )

        if PipelineProfiling.isEnabled {
            print(diagnostics.internalProfile.consoleSummary)
        }

        #if DEBUG
        HangTrace.end(
            .coverage,
            detail: "complete=\(isComplete) assigned=\(assignedAfter)/\(totalPixels) "
                + "filled=\(pixelsAssignedDuringCoverage) "
                + "unassigned=\(diagnostics.unassignedPixels)"
        )
        print(
            "[GenerationV2] Coverage END | complete=\(isComplete) "
                + "assigned=\(assignedAfter)/\(totalPixels) "
                + "filled=\(pixelsAssignedDuringCoverage) "
                + "unassigned=\(diagnostics.unassignedPixels)"
        )
        #endif

        return CoverageResult(
            regions: rebuilt,
            isComplete: isComplete,
            diagnostics: diagnostics
        )
    }

    // MARK: - Iterative expansion

    /// 4-neighbour offsets (N, E, S, W). Shared to avoid per-call temporary arrays.
    private static let neighbourDeltas = [(0, -1), (1, 0), (0, 1), (-1, 0)]

    private struct FrontierItem {
        let score: Float
        let regionID: UInt32
        let x: Int
        let y: Int
        let index: Int
    }

    private func expandCoverage(
        ownership: inout [UInt32],
        regionSizes: inout [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        relaxed: Bool,
        profile: inout CoverageProfileAccumulator
    ) -> Int {
        let totalPixels = width * height
        let collectDiagnostics = PipelineProfiling.isEnabled
        let freeBefore = collectDiagnostics ? Self.countFreePixels(ownership) : 0
        let bestAssignmentCallsBefore = profile.counters.bestAssignmentCalls
        #if DEBUG
        let mode = relaxed ? "relaxed" : "normal"
        HangTrace.enter("Coverage.initialFrontier", detail: mode)
        #endif

        // Termination bookkeeping (does not alter paintability scoring):
        // - `enqueued` prevents duplicate frontier entries for the same pixel.
        // - `retired` permanently drops pixels that cannot legally be assigned
        //   under the current mode, so they are not reconsidered forever.
        // - `processed` (relaxed only): each pixel may enter the frontier at most
        //   once; after dequeue it is never re-enqueued in this pass.
        var enqueued = [Bool](repeating: false, count: totalPixels)
        var retired = [Bool](repeating: false, count: totalPixels)
        // Normal expansion never sets `processed`; skip the allocation on that path.
        var processed = relaxed
            ? [Bool](repeating: false, count: totalPixels)
            : [Bool]()
        // Diagnostics only: track whether each index was dequeued at least once.
        var dequeuedOnce = collectDiagnostics
            ? [Bool](repeating: false, count: totalPixels)
            : [Bool]()
        var uniquePixelsDequeued = 0

        let frontierMeasured = PipelineProfiler.measure {
            initialFrontier(
                ownership: ownership,
                regionSizes: regionSizes,
                regionMeta: regionMeta,
                colourKeys: colourKeys,
                width: width,
                height: height,
                plan: plan,
                relaxed: relaxed,
                enqueued: &enqueued,
                retired: retired,
                processed: processed,
                profile: &profile
            )
        }
        var frontier = frontierMeasured.value
        let initialFrontierSize = frontier.count
        var maximumFrontierSize = initialFrontierSize
        // Growth headroom avoids repeated capacity doubling during neighbour appends.
        if initialFrontierSize > 0 {
            frontier.reserveCapacity(min(totalPixels, initialFrontierSize * 2))
        }
        if relaxed {
            profile.add(frontierMeasured.seconds, to: \.relaxedExpansionMilliseconds)
        } else {
            profile.add(frontierMeasured.seconds, to: \.initialFrontierMilliseconds)
            profile.counters.initialFrontierSize = initialFrontierSize
            profile.counters.maximumFrontierSize = max(
                profile.counters.maximumFrontierSize,
                initialFrontierSize
            )
        }
        #if DEBUG
        HangTrace.leave(
            "Coverage.initialFrontier",
            detail: "\(mode) size=\(frontier.count)"
        )
        HangTrace.progress(
            "Coverage expand start | mode=\(mode) frontier=\(frontier.count) "
                + "free=\(freeBefore)"
        )
        #endif

        var assigned = 0
        var dequeuesSinceLastAssign = 0
        // Streak limit = frontier size at last successful assignment (or start).
        // If we dequeue that many times with zero assignments, stop cleanly.
        var zeroProgressLimit = max(frontier.count, 1)
        var frontierIterations = 0
        var skippedOwned = 0
        var retiredCount = 0
        var zeroProgressExits = 0

        // Sub-phase accumulators for the frontier loop (exclusive).
        var sortingSeconds: TimeInterval = 0
        var popSeconds: TimeInterval = 0
        var frontierBestAssignmentSeconds: TimeInterval = 0
        var neighbourEnqueueSeconds: TimeInterval = 0

        // Implementation-only: after `sort` + `removeFirst`, the remainder stays
        // ordered by `frontierOrder`. Re-sort only when `append` mutates the array.
        // Dequeue order is identical to sorting on every iteration.
        var frontierNeedsSort = true

        let expansionStarted = PipelineProfiler.now()
        while !frontier.isEmpty {
            frontierIterations += 1
            #if DEBUG
            let frontierBefore = frontier.count
            HangTrace.loopTick(
                "Coverage.frontier.\(mode)",
                index: frontierIterations,
                interval: 2_000
            )
            if frontierIterations % 2_000 == 0 {
                let ownedNow = ownership.reduce(0) { $0 + ($1 == 0 ? 0 : 1) }
                HangTrace.progress(
                    "Coverage frontier | mode=\(mode) iter=\(frontierIterations) "
                        + "frontier=\(frontierBefore) assigned=\(assigned) "
                        + "owned=\(ownedNow)/\(totalPixels) "
                        + "skipOwned=\(skippedOwned) retired=\(retiredCount) "
                        + "sinceAssign=\(dequeuesSinceLastAssign)/\(zeroProgressLimit)"
                )
            }
            #endif

            if frontierNeedsSort {
                let sortStarted = PipelineProfiler.now()
                frontier.sort(by: Self.frontierOrder)
                sortingSeconds += PipelineProfiler.elapsedSeconds(since: sortStarted)
                frontierNeedsSort = false
            }

            let popStarted = PipelineProfiler.now()
            let next = frontier.removeFirst()
            popSeconds += PipelineProfiler.elapsedSeconds(since: popStarted)

            if collectDiagnostics, !dequeuedOnce[next.index] {
                dequeuedOnce[next.index] = true
                uniquePixelsDequeued += 1
            }

            if relaxed {
                // Relaxed pass: each pixel is processed at most once. Keep
                // `enqueued` set so it cannot re-enter; mark `processed`.
                processed[next.index] = true
            } else {
                enqueued[next.index] = false
            }

            if ownership[next.index] != 0 {
                skippedOwned += 1
                dequeuesSinceLastAssign += 1
            } else if retired[next.index] {
                dequeuesSinceLastAssign += 1
            } else {
                let assignStarted = PipelineProfiler.now()
                let choice = bestAssignment(
                    x: next.x,
                    y: next.y,
                    index: next.index,
                    ownership: ownership,
                    regionSizes: regionSizes,
                    regionMeta: regionMeta,
                    colourKeys: colourKeys,
                    width: width,
                    height: height,
                    plan: plan,
                    relaxed: relaxed,
                    profile: &profile
                )
                frontierBestAssignmentSeconds += PipelineProfiler.elapsedSeconds(since: assignStarted)

                if let choice {
                    ownership[next.index] = choice.regionID
                    regionSizes[choice.regionID, default: 0] += 1
                    assigned += 1
                    dequeuesSinceLastAssign = 0

                    let enqueueStarted = PipelineProfiler.now()
                    let frontierCountBeforeEnqueue = frontier.count
                    enqueueUnassignedNeighbours(
                        ofX: next.x,
                        y: next.y,
                        ownership: ownership,
                        regionSizes: regionSizes,
                        regionMeta: regionMeta,
                        colourKeys: colourKeys,
                        width: width,
                        height: height,
                        plan: plan,
                        relaxed: relaxed,
                        frontier: &frontier,
                        enqueued: &enqueued,
                        retired: retired,
                        processed: processed,
                        profile: &profile
                    )
                    neighbourEnqueueSeconds += PipelineProfiler.elapsedSeconds(since: enqueueStarted)
                    // Appends break sorted order; no-op enqueue leaves order intact.
                    if frontier.count > frontierCountBeforeEnqueue {
                        frontierNeedsSort = true
                    }
                    maximumFrontierSize = max(maximumFrontierSize, frontier.count)
                    if !relaxed {
                        profile.counters.maximumFrontierSize = max(
                            profile.counters.maximumFrontierSize,
                            frontier.count
                        )
                    }
                    zeroProgressLimit = max(frontier.count, 1)
                    continue
                } else {
                    // Cannot legally assign under current rules — retire permanently
                    // for this expansion mode so the pixel is not looped forever.
                    retired[next.index] = true
                    retiredCount += 1
                    dequeuesSinceLastAssign += 1
                }
            }

            if dequeuesSinceLastAssign >= zeroProgressLimit {
                zeroProgressExits += 1
                #if DEBUG
                let remainingFree = Self.countFreePixels(ownership)
                HangTrace.progress(
                    "Coverage zero-progress terminate | mode=\(mode) "
                        + "assigned=\(assigned) frontier=\(frontier.count) "
                        + "free=\(remainingFree) retired=\(retiredCount)"
                )
                print(
                    "[GenerationV2] Coverage zero-progress exit (\(mode)) | "
                        + "assigned=\(assigned) remainingFree=\(remainingFree)"
                )
                #endif
                break
            }
        }
        let expansionSeconds = PipelineProfiler.elapsedSeconds(since: expansionStarted)
        let freeAfter = collectDiagnostics ? Self.countFreePixels(ownership) : 0
        let bestAssignmentCallsDelta =
            profile.counters.bestAssignmentCalls - bestAssignmentCallsBefore

        var modeStats = CoverageExpansionModeStats()
        modeStats.initialFrontierSize = initialFrontierSize
        modeStats.maximumFrontierSize = maximumFrontierSize
        modeStats.frontierIterations = frontierIterations
        modeStats.uniquePixelsDequeued = uniquePixelsDequeued
        modeStats.pixelsAssigned = assigned
        modeStats.pixelsRetired = retiredCount
        modeStats.pixelsSkippedAlreadyOwned = skippedOwned
        modeStats.bestAssignmentCalls = bestAssignmentCallsDelta
        modeStats.zeroProgressExits = zeroProgressExits
        modeStats.freePixelsBefore = freeBefore
        modeStats.freePixelsAfter = freeAfter
        modeStats.initialFrontierMilliseconds = frontierMeasured.seconds.milliseconds
        modeStats.expansionLoopMilliseconds = expansionSeconds.milliseconds
        modeStats.frontierSortingMilliseconds = sortingSeconds.milliseconds
        modeStats.popNextItemMilliseconds = popSeconds.milliseconds
        modeStats.frontierBestAssignmentMilliseconds = frontierBestAssignmentSeconds.milliseconds
        modeStats.neighbourEnqueueMilliseconds = neighbourEnqueueSeconds.milliseconds

        // Aggregate counters (G4.3b.1 compatibility).
        profile.counters.pixelsRetired += retiredCount
        profile.counters.pixelsSkippedAlreadyOwned += skippedOwned
        profile.counters.frontierIterations += frontierIterations

        if relaxed {
            profile.add(expansionSeconds, to: \.relaxedExpansionMilliseconds)
            profile.counters.relaxed = modeStats
        } else {
            profile.add(expansionSeconds, to: \.frontierExpansionMilliseconds)
            profile.add(sortingSeconds, to: \.frontierSortingMilliseconds)
            profile.add(popSeconds, to: \.popNextItemMilliseconds)
            profile.add(frontierBestAssignmentSeconds, to: \.frontierBestAssignmentMilliseconds)
            profile.add(neighbourEnqueueSeconds, to: \.neighbourEnqueueMilliseconds)
            let accounted =
                sortingSeconds + popSeconds + frontierBestAssignmentSeconds + neighbourEnqueueSeconds
            let overhead = max(expansionSeconds - accounted, 0)
            profile.add(overhead, to: \.loopOverheadMilliseconds)
            profile.counters.normal = modeStats
            profile.counters.maximumFrontierSize = max(
                profile.counters.maximumFrontierSize,
                maximumFrontierSize
            )
        }

        #if DEBUG
        HangTrace.progress(
            "Coverage expand done | mode=\(mode) iter=\(frontierIterations) "
                + "assigned=\(assigned) free=\(freeAfter) "
                + "retired=\(retiredCount) zeroProgressExits=\(zeroProgressExits)"
        )
        #endif
        return assigned
    }

    private static func countFreePixels(_ ownership: [UInt32]) -> Int {
        ownership.reduce(0) { $0 + ($1 == 0 ? 1 : 0) }
    }

    private func initialFrontier(
        ownership: [UInt32],
        regionSizes: [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        relaxed: Bool,
        enqueued: inout [Bool],
        retired: [Bool],
        processed: [Bool],
        profile: inout CoverageProfileAccumulator
    ) -> [FrontierItem] {
        var frontier: [FrontierItem] = []
        let totalPixels = width * height
        // Heuristic headroom: boundary-sized frontiers are typically much smaller
        // than the full pixel count.
        frontier.reserveCapacity(min(totalPixels, max(totalPixels / 8, 256)))
        var scanned = 0
        for y in 0..<height {
            for x in 0..<width {
                scanned += 1
                #if DEBUG
                HangTrace.loopTick(
                    "Coverage.scanInitialFrontier",
                    index: scanned,
                    total: totalPixels,
                    interval: max(totalPixels / 10, 50_000)
                )
                #endif
                let index = (y * width) + x
                tryEnqueue(
                    x: x,
                    y: y,
                    index: index,
                    ownership: ownership,
                    regionSizes: regionSizes,
                    regionMeta: regionMeta,
                    colourKeys: colourKeys,
                    width: width,
                    height: height,
                    plan: plan,
                    relaxed: relaxed,
                    frontier: &frontier,
                    enqueued: &enqueued,
                    retired: retired,
                    processed: processed,
                    profile: &profile
                )
            }
        }
        return frontier
    }

    private func enqueueUnassignedNeighbours(
        ofX x: Int,
        y: Int,
        ownership: [UInt32],
        regionSizes: [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        relaxed: Bool,
        frontier: inout [FrontierItem],
        enqueued: inout [Bool],
        retired: [Bool],
        processed: [Bool],
        profile: inout CoverageProfileAccumulator
    ) {
        for (dx, dy) in Self.neighbourDeltas {
            let nx = x + dx
            let ny = y + dy
            guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
            let index = (ny * width) + nx
            tryEnqueue(
                x: nx,
                y: ny,
                index: index,
                ownership: ownership,
                regionSizes: regionSizes,
                regionMeta: regionMeta,
                colourKeys: colourKeys,
                width: width,
                height: height,
                plan: plan,
                relaxed: relaxed,
                frontier: &frontier,
                enqueued: &enqueued,
                retired: retired,
                processed: processed,
                profile: &profile
            )
        }
    }

    /// Sole frontier insertion path. Rejects owned / processed / retired /
    /// already-queued pixels before scoring; never appends without these guards.
    @discardableResult
    private func tryEnqueue(
        x: Int,
        y: Int,
        index: Int,
        ownership: [UInt32],
        regionSizes: [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        relaxed: Bool,
        frontier: inout [FrontierItem],
        enqueued: inout [Bool],
        retired: [Bool],
        processed: [Bool],
        profile: inout CoverageProfileAccumulator
    ) -> Bool {
        guard ownership[index] == 0 else { return false }
        // Empty `processed` means normal mode (never marks processed).
        if !processed.isEmpty, processed[index] { return false }
        guard !retired[index] else { return false }
        guard !enqueued[index] else { return false }
        guard let choice = bestAssignment(
            x: x,
            y: y,
            index: index,
            ownership: ownership,
            regionSizes: regionSizes,
            regionMeta: regionMeta,
            colourKeys: colourKeys,
            width: width,
            height: height,
            plan: plan,
            relaxed: relaxed,
            profile: &profile
        ) else {
            return false
        }
        enqueued[index] = true
        frontier.append(
            FrontierItem(
                score: choice.score,
                regionID: choice.regionID,
                x: x,
                y: y,
                index: index
            )
        )
        return true
    }

    private struct AssignmentChoice {
        let regionID: UInt32
        let score: Float
        let regionSize: Int
    }

    private func bestAssignment(
        x: Int,
        y: Int,
        index: Int,
        ownership: [UInt32],
        regionSizes: [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        relaxed: Bool,
        profile: inout CoverageProfileAccumulator
    ) -> AssignmentChoice? {
        let started = PipelineProfiler.now()
        defer {
            profile.add(
                PipelineProfiler.elapsedSeconds(since: started),
                to: \.bestAssignmentTotalMilliseconds
            )
            profile.counters.bestAssignmentCalls += 1
        }

        let pixelKey = colourKeys[index]
        let boundary = planValue(plan.protectedBoundaries, at: index)
        let growth = planValue(plan.preferredRegionGrowth, at: index)
        let gradient = planValue(plan.protectedGradients, at: index)
        let simplification = planValue(plan.simplificationZones, at: index)

        var best: AssignmentChoice?

        for (dx, dy) in Self.neighbourDeltas {
            let nx = x + dx
            let ny = y + dy
            guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
            let neighbourIndex = (ny * width) + nx
            let regionID = ownership[neighbourIndex]
            guard regionID > 0, let region = regionMeta[regionID] else { continue }

            guard let score = assignmentScore(
                regionColour: region.quantisedColourKey,
                pixelKey: pixelKey,
                boundary: boundary,
                growth: growth,
                gradient: gradient,
                simplification: simplification,
                regionConfidence: region.seed.confidence,
                relaxed: relaxed
            ) else {
                continue
            }

            let size = regionSizes[regionID] ?? region.pixelCount
            let candidate = AssignmentChoice(regionID: regionID, score: score, regionSize: size)
            if shouldPrefer(candidate, over: best) {
                best = candidate
            }
        }

        return best
    }

    private func assignmentScore(
        regionColour: UInt32,
        pixelKey: UInt32,
        boundary: Float,
        growth: Float,
        gradient: Float,
        simplification: Float,
        regionConfidence: Float,
        relaxed: Bool
    ) -> Float? {
        let sameColour = regionColour == pixelKey

        if !relaxed {
            if boundary >= Self.significantBoundary {
                return nil
            }
            if !sameColour {
                guard growth >= Self.softRampGrowthMinimum,
                      gradient >= Self.softRampGradientMinimum,
                      boundary < Self.softRampBoundaryMaximum,
                      simplification < Self.simplificationColourBlock
                else {
                    return nil
                }
            }
        }

        let colourScore = colourCompatibility(regionColour, pixelKey)
        // Cross-colour without gradient support is heavily penalised even when relaxed.
        let gradientGate: Float
        if sameColour {
            gradientGate = 1
        } else if gradient >= Self.softRampGradientMinimum || colourScore >= 0.85 {
            gradientGate = 0.85 + (0.15 * gradient)
        } else if relaxed {
            gradientGate = 0.55 + (0.25 * colourScore)
        } else {
            return nil
        }

        let open = 1 - boundary
        let growthFactor = 0.40 + (0.60 * growth)
        let simplifyFactor = 1 - (0.40 * simplification)
        let confidenceFactor = 0.70 + (0.30 * regionConfidence)

        let score =
            (0.30 * colourScore * gradientGate)
            + (0.20 * growthFactor)
            + (0.15 * (sameColour ? max(gradient, 0.35) : gradient))
            + (0.15 * open)
            + (0.10 * simplifyFactor)
            + (0.10 * confidenceFactor)

        if !relaxed, score < Self.minimumAssignmentScore {
            return nil
        }
        return min(max(score, 0), 1)
    }

    private func shouldPrefer(_ candidate: AssignmentChoice, over best: AssignmentChoice?) -> Bool {
        guard let best else { return true }
        if candidate.score != best.score { return candidate.score > best.score }
        // Size is a stable tie-breaker only.
        if candidate.regionSize != best.regionSize {
            return candidate.regionSize > best.regionSize
        }
        return candidate.regionID < best.regionID
    }

    private static func frontierOrder(_ lhs: FrontierItem, _ rhs: FrontierItem) -> Bool {
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        if lhs.y != rhs.y { return lhs.y < rhs.y }
        if lhs.x != rhs.x { return lhs.x < rhs.x }
        return lhs.regionID < rhs.regionID
    }

    // MARK: - Leftover resolution

    private func resolveLeftovers(
        ownership: inout [UInt32],
        regionSizes: inout [UInt32: Int],
        regionMeta: [UInt32: BuiltRegion],
        colourKeys: [UInt32],
        width: Int,
        height: Int,
        plan: PaintabilityPlan,
        profile: inout CoverageProfileAccumulator
    ) -> Int {
        let leftoversStarted = PipelineProfiler.now()

        // First try relaxed neighbour expansion for remaining reachable gaps.
        var assigned = expandCoverage(
            ownership: &ownership,
            regionSizes: &regionSizes,
            regionMeta: regionMeta,
            colourKeys: colourKeys,
            width: width,
            height: height,
            plan: plan,
            relaxed: true,
            profile: &profile
        )

        // Remaining free pixels: prefer relaxed 4-neighbour choice, else nearest
        // owned region via deterministic multi-source BFS (distance, then region id).
        let scanMeasured = PipelineProfiler.measure { () -> (
            leftovers: [(x: Int, y: Int, index: Int)],
            stillOpen: [(x: Int, y: Int, index: Int)],
            assignedDelta: Int
        ) in
            var leftovers: [(x: Int, y: Int, index: Int)] = []
            for y in 0..<height {
                for x in 0..<width {
                    let index = (y * width) + x
                    if ownership[index] == 0 {
                        leftovers.append((x, y, index))
                    }
                }
            }
            guard !leftovers.isEmpty else {
                return (leftovers, [], 0)
            }

            var stillOpen: [(x: Int, y: Int, index: Int)] = []
            var assignedDelta = 0
            for pixel in leftovers {
                if ownership[pixel.index] != 0 { continue }
                if let choice = bestAssignment(
                    x: pixel.x,
                    y: pixel.y,
                    index: pixel.index,
                    ownership: ownership,
                    regionSizes: regionSizes,
                    regionMeta: regionMeta,
                    colourKeys: colourKeys,
                    width: width,
                    height: height,
                    plan: plan,
                    relaxed: true,
                    profile: &profile
                ) {
                    ownership[pixel.index] = choice.regionID
                    regionSizes[choice.regionID, default: 0] += 1
                    assignedDelta += 1
                } else {
                    stillOpen.append(pixel)
                }
            }
            return (leftovers, stillOpen, assignedDelta)
        }
        profile.add(scanMeasured.seconds, to: \.remainingScanMilliseconds)
        assigned += scanMeasured.value.assignedDelta
        let stillOpen = scanMeasured.value.stillOpen

        if !stillOpen.isEmpty {
            let bfsMeasured = PipelineProfiler.measure {
                nearestOwnedRegionMap(
                    ownership: ownership,
                    width: width,
                    height: height
                )
            }
            profile.add(bfsMeasured.seconds, to: \.nearestOwnedBFSMilliseconds)
            let nearest = bfsMeasured.value
            for pixel in stillOpen where ownership[pixel.index] == 0 {
                let nearestID = nearest[pixel.index]
                guard nearestID > 0 else { continue }
                ownership[pixel.index] = nearestID
                regionSizes[nearestID, default: 0] += 1
                assigned += 1
            }
        }

        profile.add(
            PipelineProfiler.elapsedSeconds(since: leftoversStarted),
            to: \.leftoverResolutionMilliseconds
        )
        return assigned
    }

    /// For every free pixel, the nearest owned region id (Manhattan; ties → lower id).
    private func nearestOwnedRegionMap(
        ownership: [UInt32],
        width: Int,
        height: Int
    ) -> [UInt32] {
        let count = width * height
        var nearest = ownership
        var distance = [Int](repeating: Int.max, count: count)
        var queue: [Int] = []
        queue.reserveCapacity(count)

        for index in 0..<count where ownership[index] > 0 {
            distance[index] = 0
            queue.append(index)
        }

        #if DEBUG
        HangTrace.enter(
            "Coverage.nearestOwnedBFS",
            detail: "seeds=\(queue.count) pixels=\(count)"
        )
        var bfsSteps = 0
        let bfsCap = max(count * 8, 10_000)
        #endif

        var head = 0
        while head < queue.count {
            #if DEBUG
            bfsSteps += 1
            HangTrace.loopTick(
                "Coverage.nearestOwnedBFS",
                index: bfsSteps,
                total: count,
                interval: max(count / 10, 50_000)
            )
            if bfsSteps > bfsCap {
                HangTrace.progress(
                    "STUCK Coverage nearestOwnedBFS | steps=\(bfsSteps) "
                        + "queue=\(queue.count) head=\(head) cap=\(bfsCap)"
                )
                assertionFailure("Coverage nearestOwnedBFS exceeded diagnostic cap")
            }
            #endif
            let index = queue[head]
            head += 1
            let x = index % width
            let y = index / width
            let baseDistance = distance[index]
            let baseID = nearest[index]

            for (dx, dy) in Self.neighbourDeltas {
                let nx = x + dx
                let ny = y + dy
                guard nx >= 0, ny >= 0, nx < width, ny < height else { continue }
                let neighbour = (ny * width) + nx
                let nextDistance = baseDistance + 1
                if nextDistance < distance[neighbour] {
                    distance[neighbour] = nextDistance
                    nearest[neighbour] = baseID
                    queue.append(neighbour)
                } else if nextDistance == distance[neighbour], baseID < nearest[neighbour] {
                    nearest[neighbour] = baseID
                    queue.append(neighbour)
                }
            }
        }

        #if DEBUG
        HangTrace.leave(
            "Coverage.nearestOwnedBFS",
            detail: "steps=\(bfsSteps) queueFinal=\(queue.count)"
        )
        #endif
        return nearest
    }

    // MARK: - Rebuild regions

    private func rebuildRegions(
        from ownership: [UInt32],
        originals: [BuiltRegion],
        width: Int,
        height: Int,
        plan: PaintabilityPlan
    ) -> [BuiltRegion] {
        var pixelsByID: [UInt32: [Int]] = [:]
        for (index, id) in ownership.enumerated() where id > 0 {
            pixelsByID[id, default: []].append(index)
        }

        let neighboursByID = neighbourLists(
            ownership: ownership,
            width: width,
            height: height
        )

        var rebuilt: [BuiltRegion] = []
        rebuilt.reserveCapacity(originals.count)

        for original in originals.sorted(by: { $0.id < $1.id }) {
            guard var indices = pixelsByID[original.id], !indices.isEmpty else {
                continue
            }
            indices.sort()

            var minX = width
            var maxX = -1
            var minY = height
            var maxY = -1
            var sumGrowth: Float = 0
            var sumBoundary: Float = 0

            for index in indices {
                let px = index % width
                let py = index / width
                minX = min(minX, px)
                maxX = max(maxX, px)
                minY = min(minY, py)
                maxY = max(maxY, py)
                sumGrowth += planValue(plan.preferredRegionGrowth, at: index)
                sumBoundary += planValue(plan.protectedBoundaries, at: index)
            }

            let count = Float(indices.count)
            let neighbours = neighboursByID[original.id] ?? []
            let mergeTargets = original.preferredMergeTargetIDs.filter { neighbours.contains($0) }

            rebuilt.append(
                BuiltRegion(
                    id: original.id,
                    seed: original.seed,
                    pixelIndices: indices,
                    quantisedColourKey: original.quantisedColourKey,
                    minX: minX,
                    maxX: maxX,
                    minY: minY,
                    maxY: maxY,
                    meanPreferredGrowth: sumGrowth / count,
                    meanBoundaryStrength: sumBoundary / count,
                    budgetClassification: original.budgetClassification,
                    neighbourRegionIDs: neighbours,
                    preferredMergeTargetIDs: mergeTargets
                )
            )
        }

        return rebuilt
    }

    private func neighbourLists(
        ownership: [UInt32],
        width: Int,
        height: Int
    ) -> [UInt32: [UInt32]] {
        var sets: [UInt32: Set<UInt32>] = [:]

        for y in 0..<height {
            for x in 0..<width {
                let index = (y * width) + x
                let label = ownership[index]
                guard label > 0 else { continue }

                if x + 1 < width {
                    let right = ownership[index + 1]
                    if right > 0, right != label {
                        sets[label, default: []].insert(right)
                        sets[right, default: []].insert(label)
                    }
                }
                if y + 1 < height {
                    let below = ownership[index + width]
                    if below > 0, below != label {
                        sets[label, default: []].insert(below)
                        sets[below, default: []].insert(label)
                    }
                }
            }
        }

        return sets.mapValues { Array($0).sorted() }
    }

    // MARK: - Helpers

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

    private func planValue(_ field: ProtectedBoundaryPlan, at index: Int) -> Float {
        guard !field.isPlaceholder, index < field.strengths.count else { return 0 }
        return field.strengths[index]
    }

    private func planValue(_ field: PreferredRegionGrowthPlan, at index: Int) -> Float {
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

/// Placeholder coverage — does not fill gaps; marks coverage incomplete.
nonisolated struct PlaceholderCoverageEngine: CoverageEngine {
    func ensureCoverage(
        context: RegionBuilderContext,
        regions: [BuiltRegion]
    ) throws -> CoverageResult {
        let image = context.quantisation.quantisedImage
        let total = max(image.width * image.height, 0)
        var assigned = 0
        var seen = Set<Int>()
        for region in regions {
            for index in region.pixelIndices where seen.insert(index).inserted {
                assigned += 1
            }
        }
        return CoverageResult(
            regions: regions,
            isComplete: false,
            diagnostics: .make(
                totalPixels: total,
                assignedAfter: assigned,
                pixelsAssignedDuringCoverage: 0
            )
        )
    }
}
