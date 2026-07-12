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
    // MARK: - Difficulty profile (Phase 3.5)

    let difficulty: Difficulty
    let difficultyPrimaryObjective: String
    let difficultyStrategySummary: String
    let difficultyMinimumPaintablePixels: Int
    let difficultyMinimumMergeScore: Double
    let difficultyMaximumPaletteDistance: Int
    let difficultyMaximumPasses: Int
    let difficultyTargetOptimisationQuality: Double
    let difficultyPlacementReadabilityWeight: Double
    let difficultyPlacementMinimumClearance: Int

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
    let simplificationSeconds: TimeInterval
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

    // MARK: - Merge quality diagnostics (Engine 3)

    let mergeRejectedByColourGate: Int
    let mergeRejectedByScoreThreshold: Int
    let mergeRejectedByFragmentationGate: Int
    let mergeAcceptedReducedTiny: Int
    let mergeAcceptedImprovedCompactness: Int
    let mergeAcceptedBetterPlacement: Int
    let tinyRegionsBefore: Int
    let tinyRegionsAfter: Int
    let thinSliverRegionsBefore: Int
    let thinSliverRegionsAfter: Int

    // MARK: - Simplification analysis (Phase 3.6 / 3.6.1a)

    let simplificationAverageImportance: Double
    let simplificationAverageCompactness: Double
    let simplificationAverageNoiseProbability: Double
    let simplificationAverageEdgeStrength: Double
    let simplificationAverageColourContrast: Double
    let simplificationAverageShapeStability: Double
    let simplificationAverageNeighbourConsistency: Double
    let simplificationHighestImportanceRegionID: UInt32?
    let simplificationLowestImportanceRegionID: UInt32?
    let simplificationHighestImportance: Double?
    let simplificationLowestImportance: Double?

    // MARK: - Importance-aware merge scoring (Phase 3.6.1)

    let importanceAveragePenalty: Double
    let importanceHighestPenalty: Double
    let importanceLowestPenalty: Double
    let mergesRejectedDueToImportance: Int
    let mergesAcceptedDespiteHighImportance: Int

    // MARK: - Merge Decision Audit (Phase 3.6.B)

    let mergeDecisionCandidatesAnalysed: Int
    let mergeDecisionAccepted: Int
    let mergeDecisionRejected: Int
    let mergeDecisionAcceptanceRate: Double
    let mergeDecisionAverageScore: Double
    let mergeDecisionAverageImportancePenalty: Double
    let mergeDecisionAverageColourCompatibility: Double
    let mergeDecisionAverageBoundaryScore: Double
    let mergeDecisionAverageSizeScore: Double
    let mergeDecisionRejectionBreakdown: [MergeDecisionRejectionBreakdownEntry]

    // MARK: - Colour Compatibility Analysis (Phase 3.6.C / 3.6.D)

    let colourCompatibilityStrategy: ColourCompatibilityStrategy
    let colourCompatibilityAverageRGBDistance: Double
    let colourCompatibilityMedianRGBDistance: Double
    let colourCompatibilityAverage: Double
    let colourCompatibilityLowest: Double
    let colourCompatibilityHighest: Double
    let colourCompatibilityAverageAccepted: Double
    let colourCompatibilityAverageRejected: Double
    let colourCompatibilityHistogram: [ColourCompatibilityHistogramBand]
    let colourCompatibilityCategories: [ColourCompatibilityCategoryCount]
    let colourCompatibilityCalibrationObservations: [String]
    let colourCompatibilitySuggestedThresholdLower: Double
    let colourCompatibilitySuggestedThresholdUpper: Double
    let colourCompatibilityClusteredNearZero: Bool
    let colourCompatibilityNormalisationCorrect: Bool
    let colourCompatibilityLegacyAverage: Double
    let colourCompatibilityPerceptualAverage: Double
    let colourCompatibilityLegacyAcceptedAverage: Double
    let colourCompatibilityPerceptualAcceptedAverage: Double
    let colourCompatibilityLegacyRejectedAverage: Double
    let colourCompatibilityPerceptualRejectedAverage: Double
    let colourCompatibilityLegacyCategories: [ColourCompatibilityCategoryCount]
    let colourCompatibilityPerceptualCategories: [ColourCompatibilityCategoryCount]
    let colourCompatibilityLegacyHistogram: [ColourCompatibilityHistogramBand]
    let colourCompatibilityPerceptualHistogram: [ColourCompatibilityHistogramBand]

    // MARK: - Segmentation Pipeline (Phase 5.0)

    let segmentationTextureSimplificationExecuted: Bool
    let segmentationTextureSimplificationSeconds: TimeInterval
    let segmentationTextureCandidatesFound: Int
    let segmentationTextureCandidatesMerged: Int
    let segmentationTextureAverageRemovedSize: Double
    let segmentationTextureLargestRemovedSize: Int
    let segmentationTextureSmallestRemovedSize: Int
    let segmentationTextureAverageCompatibility: Double
    let segmentationTextureAverageImportance: Double
    let segmentationPaintabilityGroupingExecuted: Bool
    let segmentationPaintabilityGroupingSeconds: TimeInterval
    let segmentationGroupingCandidatesFound: Int
    let segmentationGroupingSuccessfulGroups: Int
    let segmentationGroupingAverageGroupedSize: Double
    let segmentationGroupingLargestGroupedArea: Int
    let segmentationGroupingAverageCompatibility: Double
    let segmentationGroupingAverageImportance: Double
    let segmentationSilhouetteProtectionExecuted: Bool
    let segmentationSilhouetteProtectionSeconds: TimeInterval
    let segmentationPipelineTotalSeconds: TimeInterval

    // MARK: - Paintability Pipeline (Phase 4.0)

    let paintabilityNoiseRemovalExecuted: Bool
    let paintabilityNoiseRemovalSeconds: TimeInterval
    let paintabilityNoiseCandidatesFound: Int
    let paintabilityNoiseMergesPerformed: Int
    let paintabilityNoiseAverageRemovedSize: Double
    let paintabilityNoiseLargestRemoved: Int
    let paintabilityNoiseSmallestRemoved: Int
    let paintabilityShapeRecoveryExecuted: Bool
    let paintabilityShapeRecoverySeconds: TimeInterval
    let paintabilityShapeCandidatesAnalysed: Int
    let paintabilityShapeRegionsMerged: Int
    let paintabilityShapeAverageRecoveredSize: Double
    let paintabilityShapeInteriorFragmentsRemoved: Int
    let paintabilityShapeLargestRecovered: Int
    let paintabilityShapeAverageCompatibility: Double
    let paintabilityShapeAverageImportancePenalty: Double
    let paintabilityPassExecuted: Bool
    let paintabilityPassSeconds: TimeInterval
    let paintabilityDifficultyAdjustmentExecuted: Bool
    let paintabilityDifficultyAdjustmentSeconds: TimeInterval
    let paintabilityPipelineTotalSeconds: TimeInterval

    // MARK: - Number placement quality (Engine 4)

    let placementPrimaryCount: Int
    let placementFallbackCount: Int
    let placementAverageQualityScore: Double
    let placementAverageClearance: Double
    let placementAverageCentreDistance: Double
    let placementAverageReadabilityScore: Double
    let placementCandidatesEvaluated: Int
    let placementCandidatesPruned: Int
    let placementLowClearanceCount: Int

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
            + simplificationSeconds
            + optimisationSeconds
            + numberPlacementSeconds
            + paletteAssignmentSeconds
            + exportSeconds
            + previewRenderSeconds
    }

    // MARK: - Performance breakdown

    /// Named pipeline stage duration used by the Performance Breakdown section.
    /// Image load is intentionally excluded from this list.
    struct StageTiming: Sendable, Equatable, Identifiable {
        let name: String
        let seconds: TimeInterval
        /// Percentage of `pipelineStageTotalSeconds` (0…100).
        let percentOfPipeline: Double

        var id: String { name }
    }

    /// Pipeline stages + preview only (excludes image load).
    var pipelineStageTimings: [StageTiming] {
        let stages: [(String, TimeInterval)] = [
            ("Quantisation", quantisationSeconds),
            ("Segmentation", segmentationSeconds),
            ("Simplification", simplificationSeconds),
            ("Optimisation", optimisationSeconds),
            ("Number Placement", numberPlacementSeconds),
            ("Palette", paletteAssignmentSeconds),
            ("Export", exportSeconds),
            ("Preview", previewRenderSeconds),
        ]
        let total = pipelineStageTotalSeconds
        let denominator = total > 0 ? total : 1
        return stages.map { name, seconds in
            StageTiming(
                name: name,
                seconds: seconds,
                percentOfPipeline: (seconds / denominator) * 100
            )
        }
    }

    /// Sum of pipeline stages + preview (excludes image load).
    var pipelineStageTotalSeconds: TimeInterval {
        quantisationSeconds
            + segmentationSeconds
            + simplificationSeconds
            + optimisationSeconds
            + numberPlacementSeconds
            + paletteAssignmentSeconds
            + exportSeconds
            + previewRenderSeconds
    }

    /// Longest pipeline stage for the current run (excludes image load).
    var longestStage: StageTiming? {
        pipelineStageTimings.max(by: { $0.seconds < $1.seconds })
    }

    /// Shortest pipeline stage for the current run (excludes image load).
    var shortestStage: StageTiming? {
        pipelineStageTimings.min(by: { $0.seconds < $1.seconds })
    }

    /// Mean duration of pipeline stages for the current run (excludes image load).
    var averagePipelineStageSeconds: TimeInterval {
        let stages = pipelineStageTimings
        guard !stages.isEmpty else { return 0 }
        return pipelineStageTotalSeconds / Double(stages.count)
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

    /// Formats a percentage for the Performance Breakdown (one decimal place).
    static func formatPercent(_ percent: Double) -> String {
        String(format: "%.1f%%", percent)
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
