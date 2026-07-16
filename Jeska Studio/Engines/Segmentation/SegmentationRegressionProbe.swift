//
//  SegmentationRegressionProbe.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import CoreGraphics
import Foundation

#if DEBUG

/// Phase 5.2.1 — observational stage-funnel probe.
///
/// Runs Engines 1→2 (and Engine 3 when region count stays manageable) on a
/// high-fragmentation fixture and prints enter/leave region counts for every
/// stage. Does not change thresholds, heuristics, or merge behaviour.
///
/// Invoke manually: `SegmentationRegressionProbe.run()` or set
/// `JESKA_REGRESSION_PROBE=1` before launching Debug.
nonisolated enum SegmentationRegressionProbe {
    /// Width/height chosen so random 16-colour assignment typically yields
    /// tens of thousands of 4-connected components (portrait-scale explosion).
    private static let fixtureWidth = 320
    private static let fixtureHeight = 320
    private static let colourCount = 16
    /// Skip Engine 3 above this count — optimisation on 20k+ regions can hang
    /// the probe and obscure Phase 5 funnel results.
    private static let engine3RegionCap = 4_000

    static func runIfRequested() {
        let env = ProcessInfo.processInfo.environment["JESKA_REGRESSION_PROBE"]
        guard env == "1" || env?.lowercased() == "true" else { return }
        run()
    }

    static func run() {
        print("=== Phase 5.2.1 Segmentation Regression Probe ===")
        do {
            let image = try makeHighFragmentationImage(
                width: fixtureWidth,
                height: fixtureHeight,
                colourCount: colourCount
            )
            let quantisation = try KMeansColourQuantisationEngine().process(
                ColourQuantisationInput(image: image, colourCount: colourCount)
            )

            let ccStarted = CFAbsoluteTimeGetCurrent()
            let (paletteIndexMap, width, height) = try PixelClassifier.classify(
                quantisedImage: quantisation.quantisedImage,
                palette: quantisation.palette
            )
            let labelling = try ConnectedComponentLabeller.label(
                paletteIndexMap: paletteIndexMap,
                width: width,
                height: height,
                connectivity: SmartSegmentationParameters().connectivity
            )
            let ccSeconds = CFAbsoluteTimeGetCurrent() - ccStarted
            print(
                funnelLine(
                    stage: "Connected Components",
                    entering: 0,
                    leaving: labelling.regionCount,
                    candidates: nil,
                    attempted: nil,
                    accepted: nil,
                    seconds: ccSeconds
                )
            )
            print(
                "  note: CC is the only stage that *creates* regions "
                    + "(palette-index 4-connectivity)."
            )

            let pipelineState = try PaintabilitySegmentationPipeline.run(
                state: PaintabilitySegmentationState(
                    labelling: labelling,
                    palette: quantisation.palette,
                    quantisedImage: quantisation.quantisedImage,
                    parameters: SmartSegmentationParameters()
                )
            )

            for execution in pipelineState.report.executions {
                print(
                    funnelLine(
                        stage: execution.displayName,
                        entering: execution.regionsEntering,
                        leaving: execution.regionsLeaving,
                        candidates: execution.candidatesFound,
                        attempted: execution.mergesAttempted,
                        accepted: execution.mergesAccepted,
                        seconds: execution.seconds
                    )
                )
            }

            let graphStarted = CFAbsoluteTimeGetCurrent()
            let graphEnter = pipelineState.regionCount
            let (adjacencyGraph, regions) = RegionAdjacencyGraphBuilder.build(
                labelMap: pipelineState.labelMap,
                regions: pipelineState.regions
            )
            let graphSeconds = CFAbsoluteTimeGetCurrent() - graphStarted
            print(
                funnelLine(
                    stage: "Region Graph Build",
                    entering: graphEnter,
                    leaving: regions.count,
                    candidates: 0,
                    attempted: 0,
                    accepted: 0,
                    seconds: graphSeconds
                )
            )
            print("  edges=\(adjacencyGraph.edges.count) (adjacency only; does not re-label)")

            let segmentation = SmartSegmentationResult(
                labelMap: pipelineState.labelMap,
                regions: regions,
                regionCount: pipelineState.regionCount,
                adjacencyGraph: adjacencyGraph,
                palette: quantisation.palette,
                quantisedImage: quantisation.quantisedImage,
                statistics: SegmentationStatistics(
                    totalRegions: regions.count,
                    regionsPerPaletteIndex: [:],
                    smallestRegionPixels: 0,
                    largestRegionPixels: 0
                ),
                paintabilitySegmentationPipeline: pipelineState.report
            )

            if regions.count > engine3RegionCap {
                print(
                    "[Funnel] Engine 3 Optimisation: SKIPPED "
                        + "(regions=\(regions.count) > cap \(engine3RegionCap); "
                        + "would obscure Phase 5 timing). "
                        + "Engine 3 path remains wired in GeneratorViewModel."
                )
            } else {
                let optStarted = CFAbsoluteTimeGetCurrent()
                let optimisation = try ColouringOptimiserEngine().process(
                    ColouringOptimisationInput(
                        segmentationResult: segmentation,
                        parameters: DifficultyEngine.profile(for: .classic).optimisationParameters
                    )
                )
                let optSeconds = CFAbsoluteTimeGetCurrent() - optStarted
                let report = optimisation.optimisationReport
                print(
                    funnelLine(
                        stage: "Engine 3 Optimisation",
                        entering: report.regionsBefore,
                        leaving: report.regionsAfter,
                        candidates: report.passSummaries.reduce(0) { $0 + $1.candidateCount },
                        attempted: report.passSummaries.reduce(0) { $0 + $1.acceptedCandidateCount },
                        accepted: report.numberOfMergesApplied,
                        seconds: optSeconds
                    )
                )
                print(
                    "  passes=\(report.passesCompleted) stop=\(report.stopReason) "
                        + "reduction=\(String(format: "%.1f", report.percentageReduction))%"
                )
            }

            print("=== Probe conclusions ===")
            print(
                "CC created \(labelling.regionCount) regions; "
                    + "Phase 5 left \(pipelineState.regionCount); "
                    + "Region Graph left \(regions.count)."
            )
            let phase5Reduction = labelling.regionCount - pipelineState.regionCount
            let phase5Pct = labelling.regionCount > 0
                ? Double(phase5Reduction) / Double(labelling.regionCount) * 100.0
                : 0
            print(
                "Phase 5 net reduction: \(phase5Reduction) "
                    + "(\(String(format: "%.1f", phase5Pct))%)."
            )
            if regions.count != pipelineState.regionCount {
                print(
                    "WARNING: Region Graph changed region count "
                        + "(\(pipelineState.regionCount) → \(regions.count)) — unexpected."
                )
            } else {
                print("Region Graph did not change region count.")
            }
            if phase5Reduction == 0 {
                print(
                    "Phase 5 applied zero net merges on this fixture "
                        + "(Texture/Grouping ineffective or no eligible candidates)."
                )
            }
        } catch {
            print("SegmentationRegressionProbe failed: \(error)")
        }
        print("=== End Phase 5.2.1 Probe ===")
        fflush(stdout)
        fflush(stderr)
    }

    private static func funnelLine(
        stage: String,
        entering: Int,
        leaving: Int,
        candidates: Int?,
        attempted: Int?,
        accepted: Int?,
        seconds: TimeInterval
    ) -> String {
        let reduction: String
        if entering > 0 {
            let pct = Double(entering - leaving) / Double(entering) * 100.0
            reduction = String(format: "%+.1f%%", -pct)
        } else {
            reduction = "n/a"
        }
        let cand = candidates.map(String.init) ?? "n/a"
        let att = attempted.map(String.init) ?? "n/a"
        let acc = accepted.map(String.init) ?? "n/a"
        return (
            "[Funnel] \(stage): \(entering) → \(leaving) (\(reduction)) · "
                + "candidates=\(cand) attempted=\(att) accepted=\(acc) · "
                + String(format: "%.3fs", seconds)
        )
    }

    /// Deterministic high-frequency palette noise (not photographic, but CC-heavy).
    private static func makeHighFragmentationImage(
        width: Int,
        height: Int,
        colourCount: Int
    ) throws -> CGImage {
        var pixels: [PixelBuffer.RGBPixel] = []
        pixels.reserveCapacity(width * height)
        let colours: [(Float, Float, Float)] = (0..<colourCount).map { index in
            let t = Float(index) / Float(max(colourCount - 1, 1))
            return (t, 1 - t, Float((index * 37) % 255) / 255)
        }
        for y in 0..<height {
            for x in 0..<width {
                // Spatially noisy but deterministic — maximises 4-connected fragments.
                let hash = (x &* 73856093) ^ (y &* 19349663) ^ ((x &+ y) &* 83492791)
                let colourIndex = abs(hash) % colourCount
                let colour = colours[colourIndex]
                pixels.append(PixelBuffer.RGBPixel(x: colour.0, y: colour.1, z: colour.2))
            }
        }
        return try PixelBuffer.makeImage(from: pixels, width: width, height: height)
    }
}

#endif
