//
//  GenerationDiagnostics.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Snapshot of pipeline timings and counters from one generation run.
///
/// Built by the Studio ViewModel from engine outputs — engines themselves are
/// never instrumented.
struct GenerationDiagnostics: Sendable, Equatable {
    // MARK: - Image

    let imageWidth: Int
    let imageHeight: Int
    let imageLoadSeconds: TimeInterval?

    var totalPixels: Int {
        imageWidth * imageHeight
    }

    // MARK: - Stage timings (seconds)

    let quantisationSeconds: TimeInterval
    let segmentationSeconds: TimeInterval
    let optimisationSeconds: TimeInterval
    let numberPlacementSeconds: TimeInterval
    let paletteAssignmentSeconds: TimeInterval
    let exportSeconds: TimeInterval
    let previewRenderSeconds: TimeInterval

    /// Sum of Load (if any) + every pipeline stage. This is the reported total.
    let sumOfStageSeconds: TimeInterval

    /// Measured wall-clock for Load (if any) + pipeline orchestration span.
    let wallClockTotalSeconds: TimeInterval

    /// `sumOfStageSeconds - wallClockTotalSeconds` (positive ⇒ stages over-report).
    var timingDifferenceSeconds: TimeInterval {
        sumOfStageSeconds - wallClockTotalSeconds
    }

    var absoluteTimingDifferenceSeconds: TimeInterval {
        abs(timingDifferenceSeconds)
    }

    var hasProfilingMismatch: Bool {
        absoluteTimingDifferenceSeconds > PipelineProfiling.mismatchToleranceSeconds
    }

    // MARK: - Segmentation / optimisation metrics

    let initialRegionCount: Int
    let finalRegionCount: Int
    let optimisationPassCount: Int
    let candidatesEvaluated: Int
    let candidatesMerged: Int

    // MARK: - Output metrics

    let finalPaletteSize: Int
    let labelCount: Int
    /// Encoded export JSON byte count.
    let exportPackageByteCount: Int

    /// Load + Engines 1–6 + preview.
    var computedSumOfStages: TimeInterval {
        (imageLoadSeconds ?? 0)
            + quantisationSeconds
            + segmentationSeconds
            + optimisationSeconds
            + numberPlacementSeconds
            + paletteAssignmentSeconds
            + exportSeconds
            + previewRenderSeconds
    }

    /// Formats seconds for the diagnostics panel (e.g. `1.8 s`, `31.4 s`).
    static func formatSeconds(_ seconds: TimeInterval) -> String {
        let magnitude = abs(seconds)
        if magnitude < 0.01 {
            return String(format: "%.0f ms", seconds * 1_000)
        }
        if magnitude < 1 {
            return String(format: "%.0f ms", seconds * 1_000)
        }
        return String(format: "%.1f s", seconds)
    }

    static func formatBytes(_ byteCount: Int) -> String {
        if byteCount < 1_024 {
            return "\(byteCount) B"
        }
        if byteCount < 1_024 * 1_024 {
            return String(format: "%.1f KB", Double(byteCount) / 1_024)
        }
        return String(format: "%.2f MB", Double(byteCount) / (1_024 * 1_024))
    }

    /// Emits a DEBUG warning when sum-of-stages and wall-clock disagree.
    func validateConsistency() {
        #if DEBUG
        guard PipelineProfiling.isEnabled else { return }

        let recomputed = computedSumOfStages
        let sumDrift = abs(recomputed - sumOfStageSeconds)
        if sumDrift > 0.000_1 {
            print("⚠ Profiling mismatch detected: stored sum \(Self.formatSeconds(sumOfStageSeconds)) != recomputed \(Self.formatSeconds(recomputed))")
        }

        if hasProfilingMismatch {
            print(
                """
                ⚠ Profiling mismatch detected
                Sum of stages: \(Self.formatSeconds(sumOfStageSeconds))
                Wall-clock total: \(Self.formatSeconds(wallClockTotalSeconds))
                Difference: \(Self.formatSeconds(timingDifferenceSeconds))
                Tolerance: \(Self.formatSeconds(PipelineProfiling.mismatchToleranceSeconds))
                """
            )
        }
        #endif
    }
}
