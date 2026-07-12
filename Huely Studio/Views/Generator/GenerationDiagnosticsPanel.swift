//
//  GenerationDiagnosticsPanel.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Development-only panel showing per-stage pipeline timings and counters.
struct GenerationDiagnosticsPanel: View {
    let diagnostics: GenerationDiagnostics?
    var history: [GenerationDiagnosticsHistoryEntry] = []
    var onClearHistory: (() -> Void)?

    @State private var expandedHistoryEntryID: GenerationDiagnosticsHistoryEntry.ID?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Generation Diagnostics")
                .font(Typography.sectionTitle)

            if let diagnostics {
                content(diagnostics)
            } else {
                Text("Run a generation to capture timings.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)

                if !history.isEmpty {
                    Divider()
                    recentGenerations
                }
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 360, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private func content(_ diagnostics: GenerationDiagnostics) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            section("Difficulty") {
                row("Mode", diagnostics.difficulty.displayName)
                Text(diagnostics.difficultyPrimaryObjective)
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                Text(diagnostics.difficultyStrategySummary)
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                row(
                    "Tiny threshold",
                    "\(diagnostics.difficultyMinimumPaintablePixels) px"
                )
                row(
                    "Merge score ≥",
                    String(format: "%.2f", diagnostics.difficultyMinimumMergeScore)
                )
                row(
                    "Palette Δ ≤",
                    "\(diagnostics.difficultyMaximumPaletteDistance)"
                )
                row("Max passes", "\(diagnostics.difficultyMaximumPasses)")
                row(
                    "Quality stop",
                    diagnostics.difficultyTargetOptimisationQuality <= 1.0
                        ? String(format: "%.2f", diagnostics.difficultyTargetOptimisationQuality)
                        : "Off"
                )
                row(
                    "Placement readability",
                    String(format: "%.2f", diagnostics.difficultyPlacementReadabilityWeight)
                )
                row(
                    "Min clearance",
                    "\(diagnostics.difficultyPlacementMinimumClearance)"
                )
            }

            Divider()

            section("Image") {
                row("Size", "\(diagnostics.imageWidth) × \(diagnostics.imageHeight)")
                row("Pixels", "\(diagnostics.totalPixels)")
                if let load = diagnostics.imageLoadSeconds {
                    row("Load", GenerationDiagnostics.formatSeconds(load))
                }
            }

            Divider()

            section("Timings") {
                row("Quantisation", GenerationDiagnostics.formatSeconds(diagnostics.quantisationSeconds))
                row("Segmentation", GenerationDiagnostics.formatSeconds(diagnostics.segmentationSeconds))
                row("Simplification", GenerationDiagnostics.formatSeconds(diagnostics.simplificationSeconds))
                row("Optimisation", GenerationDiagnostics.formatSeconds(diagnostics.optimisationSeconds))
                row("Number Placement", GenerationDiagnostics.formatSeconds(diagnostics.numberPlacementSeconds))
                row("Palette", GenerationDiagnostics.formatSeconds(diagnostics.paletteAssignmentSeconds))
                row("Export", GenerationDiagnostics.formatSeconds(diagnostics.exportSeconds))
                row("Preview", GenerationDiagnostics.formatSeconds(diagnostics.previewRenderSeconds))
            }

            Divider()

            performanceBreakdown(diagnostics)

            Divider()

            recentGenerations

            Divider()

            section("Segmentation") {
                row("Initial regions", "\(diagnostics.initialRegionCount)")
                row("Final regions", "\(diagnostics.finalRegionCount)")
            }

            section("Simplification Analysis") {
                row(
                    "Analysis duration",
                    GenerationDiagnostics.formatSeconds(diagnostics.simplificationSeconds)
                )
                row(
                    "Avg importance",
                    String(format: "%.3f", diagnostics.simplificationAverageImportance)
                )
                row(
                    "Avg edge strength",
                    String(format: "%.3f", diagnostics.simplificationAverageEdgeStrength)
                )
                row(
                    "Avg contrast",
                    String(format: "%.3f", diagnostics.simplificationAverageColourContrast)
                )
                row(
                    "Avg shape stability",
                    String(format: "%.3f", diagnostics.simplificationAverageShapeStability)
                )
                row(
                    "Avg neighbour consistency",
                    String(format: "%.3f", diagnostics.simplificationAverageNeighbourConsistency)
                )
                row(
                    "Avg compactness",
                    String(format: "%.3f", diagnostics.simplificationAverageCompactness)
                )
                row(
                    "Avg noise probability",
                    String(format: "%.3f", diagnostics.simplificationAverageNoiseProbability)
                )
                if let highestID = diagnostics.simplificationHighestImportanceRegionID,
                   let highest = diagnostics.simplificationHighestImportance
                {
                    row(
                        "Highest importance",
                        "#\(highestID) · \(String(format: "%.3f", highest))"
                    )
                } else {
                    row("Highest importance", "—")
                }
                if let lowestID = diagnostics.simplificationLowestImportanceRegionID,
                   let lowest = diagnostics.simplificationLowestImportance
                {
                    row(
                        "Lowest importance",
                        "#\(lowestID) · \(String(format: "%.3f", lowest))"
                    )
                } else {
                    row("Lowest importance", "—")
                }
            }

            section("Optimisation") {
                row("Passes", "\(diagnostics.optimisationPassCount)")
                row("Candidates evaluated", "\(diagnostics.candidatesEvaluated)")
                row("Candidates merged", "\(diagnostics.candidatesMerged)")
            }

            section("Merge Quality") {
                row(
                    "Tiny regions",
                    "\(diagnostics.tinyRegionsBefore) → \(diagnostics.tinyRegionsAfter)"
                )
                row(
                    "Thin / sliver",
                    "\(diagnostics.thinSliverRegionsBefore) → \(diagnostics.thinSliverRegionsAfter)"
                )
                row("Accepted · reduced tiny", "\(diagnostics.mergeAcceptedReducedTiny)")
                row("Accepted · compactness", "\(diagnostics.mergeAcceptedImprovedCompactness)")
                row("Accepted · placement", "\(diagnostics.mergeAcceptedBetterPlacement)")
                row("Rejected · colour", "\(diagnostics.mergeRejectedByColourGate)")
                row("Rejected · score", "\(diagnostics.mergeRejectedByScoreThreshold)")
                row("Rejected · fragmentation", "\(diagnostics.mergeRejectedByFragmentationGate)")
                row(
                    "Avg importance penalty",
                    String(format: "%.4f", diagnostics.importanceAveragePenalty)
                )
                row(
                    "Highest importance penalty",
                    String(format: "%.4f", diagnostics.importanceHighestPenalty)
                )
                row(
                    "Lowest importance penalty",
                    String(format: "%.4f", diagnostics.importanceLowestPenalty)
                )
                row(
                    "Rejected · importance",
                    "\(diagnostics.mergesRejectedDueToImportance)"
                )
                row(
                    "Accepted · high importance",
                    "\(diagnostics.mergesAcceptedDespiteHighImportance)"
                )
            }

            section("Merge Decision Audit") {
                row("Candidates analysed", "\(diagnostics.mergeDecisionCandidatesAnalysed)")
                row("Accepted", "\(diagnostics.mergeDecisionAccepted)")
                row("Rejected", "\(diagnostics.mergeDecisionRejected)")
                row(
                    "Acceptance rate",
                    String(format: "%.1f%%", diagnostics.mergeDecisionAcceptanceRate)
                )
                row(
                    "Average score",
                    String(format: "%.4f", diagnostics.mergeDecisionAverageScore)
                )
                row(
                    "Avg importance penalty",
                    String(format: "%.4f", diagnostics.mergeDecisionAverageImportancePenalty)
                )
                row(
                    "Avg colour compatibility",
                    String(format: "%.4f", diagnostics.mergeDecisionAverageColourCompatibility)
                )
                row(
                    "Avg boundary score",
                    String(format: "%.4f", diagnostics.mergeDecisionAverageBoundaryScore)
                )
                row(
                    "Avg size score",
                    String(format: "%.4f", diagnostics.mergeDecisionAverageSizeScore)
                )
                if diagnostics.mergeDecisionRejectionBreakdown.isEmpty {
                    row("Rejection breakdown", "—")
                } else {
                    Text("Rejection breakdown")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                        .padding(.top, 2)
                    ForEach(diagnostics.mergeDecisionRejectionBreakdown) { entry in
                        row(
                            entry.reason.displayName,
                            String(
                                format: "%.0f%% · %d",
                                entry.percentage,
                                entry.count
                            )
                        )
                    }
                }
            }

            section("Colour Compatibility Analysis") {
                row("Strategy", diagnostics.colourCompatibilityStrategy.displayName)
                row(
                    "Avg RGB distance",
                    String(format: "%.1f", diagnostics.colourCompatibilityAverageRGBDistance)
                )
                row(
                    "Median RGB distance",
                    String(format: "%.1f", diagnostics.colourCompatibilityMedianRGBDistance)
                )
                row(
                    "Average compatibility",
                    String(format: "%.4f", diagnostics.colourCompatibilityAverage)
                )
                row(
                    "Lowest / highest",
                    String(
                        format: "%.3f / %.3f",
                        diagnostics.colourCompatibilityLowest,
                        diagnostics.colourCompatibilityHighest
                    )
                )
                row(
                    "Avg accepted compat.",
                    String(format: "%.4f", diagnostics.colourCompatibilityAverageAccepted)
                )
                row(
                    "Avg rejected compat.",
                    String(format: "%.4f", diagnostics.colourCompatibilityAverageRejected)
                )

                Text("A/B Strategy Comparison")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                row(
                    "Legacy avg / acc / rej",
                    String(
                        format: "%.3f · %.3f · %.3f",
                        diagnostics.colourCompatibilityLegacyAverage,
                        diagnostics.colourCompatibilityLegacyAcceptedAverage,
                        diagnostics.colourCompatibilityLegacyRejectedAverage
                    )
                )
                row(
                    "Perceptual avg / acc / rej",
                    String(
                        format: "%.3f · %.3f · %.3f",
                        diagnostics.colourCompatibilityPerceptualAverage,
                        diagnostics.colourCompatibilityPerceptualAcceptedAverage,
                        diagnostics.colourCompatibilityPerceptualRejectedAverage
                    )
                )

                Text("Active Categories")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                ForEach(diagnostics.colourCompatibilityCategories) { entry in
                    row(
                        "\(entry.category.displayName) (\(entry.category.rangeLabel))",
                        String(format: "%d · %.0f%%", entry.count, entry.percentage)
                    )
                }

                Text("Legacy vs Perceptual categories")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                ForEach(ColourCompatibilityCategory.allCases) { category in
                    let legacy = diagnostics.colourCompatibilityLegacyCategories
                        .first { $0.category == category }
                    let perceptual = diagnostics.colourCompatibilityPerceptualCategories
                        .first { $0.category == category }
                    row(
                        category.displayName,
                        String(
                            format: "L %.0f%% · P %.0f%%",
                            legacy?.percentage ?? 0,
                            perceptual?.percentage ?? 0
                        )
                    )
                }

                Text("Distribution (accepted / rejected)")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                ForEach(diagnostics.colourCompatibilityHistogram) { band in
                    row(
                        band.label,
                        "\(band.totalCount) · \(band.acceptedCount)/\(band.rejectedCount)"
                    )
                }

                Text("Histogram comparison (legacy / perceptual totals)")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                ForEach(
                    Array(
                        zip(
                            diagnostics.colourCompatibilityLegacyHistogram,
                            diagnostics.colourCompatibilityPerceptualHistogram
                        ).enumerated()
                    ),
                    id: \.offset
                ) { _, pair in
                    let (legacyBand, perceptualBand) = pair
                    row(
                        legacyBand.label,
                        "\(legacyBand.totalCount) / \(perceptualBand.totalCount)"
                    )
                }

                Text("Calibration")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
                    .padding(.top, 2)
                row(
                    "Suggested range",
                    String(
                        format: "%.2f–%.2f (observation only)",
                        diagnostics.colourCompatibilitySuggestedThresholdLower,
                        diagnostics.colourCompatibilitySuggestedThresholdUpper
                    )
                )
                row(
                    "Clustered near zero",
                    diagnostics.colourCompatibilityClusteredNearZero ? "Yes" : "No"
                )
                row(
                    "Normalisation OK",
                    diagnostics.colourCompatibilityNormalisationCorrect ? "Yes" : "No"
                )
                ForEach(
                    Array(diagnostics.colourCompatibilityCalibrationObservations.enumerated()),
                    id: \.offset
                ) { _, observation in
                    Text("• \(observation)")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            section("Segmentation Pipeline") {
                paintabilityPassRows(
                    title: "Texture Simplification",
                    executed: diagnostics.segmentationTextureSimplificationExecuted,
                    seconds: diagnostics.segmentationTextureSimplificationSeconds
                )
                row("Texture candidates found", "\(diagnostics.segmentationTextureCandidatesFound)")
                row("Texture candidates merged", "\(diagnostics.segmentationTextureCandidatesMerged)")
                row(
                    "Avg removed size",
                    diagnostics.segmentationTextureCandidatesMerged > 0
                        ? String(format: "%.1f px", diagnostics.segmentationTextureAverageRemovedSize)
                        : "—"
                )
                row(
                    "Largest removed size",
                    diagnostics.segmentationTextureCandidatesMerged > 0
                        ? "\(diagnostics.segmentationTextureLargestRemovedSize) px"
                        : "—"
                )
                row(
                    "Smallest removed size",
                    diagnostics.segmentationTextureCandidatesMerged > 0
                        ? "\(diagnostics.segmentationTextureSmallestRemovedSize) px"
                        : "—"
                )
                row(
                    "Avg compatibility",
                    diagnostics.segmentationTextureCandidatesMerged > 0
                        ? String(format: "%.4f", diagnostics.segmentationTextureAverageCompatibility)
                        : "—"
                )
                row(
                    "Avg importance",
                    diagnostics.segmentationTextureCandidatesMerged > 0
                        ? String(format: "%.4f", diagnostics.segmentationTextureAverageImportance)
                        : "—"
                )
                paintabilityPassRows(
                    title: "Paintability Grouping",
                    executed: diagnostics.segmentationPaintabilityGroupingExecuted,
                    seconds: diagnostics.segmentationPaintabilityGroupingSeconds
                )
                row("Grouping candidates", "\(diagnostics.segmentationGroupingCandidatesFound)")
                row("Successful groups", "\(diagnostics.segmentationGroupingSuccessfulGroups)")
                row(
                    "Avg grouped size",
                    diagnostics.segmentationGroupingSuccessfulGroups > 0
                        ? String(format: "%.1f px", diagnostics.segmentationGroupingAverageGroupedSize)
                        : "—"
                )
                row(
                    "Largest grouped area",
                    diagnostics.segmentationGroupingSuccessfulGroups > 0
                        ? "\(diagnostics.segmentationGroupingLargestGroupedArea) px"
                        : "—"
                )
                row(
                    "Avg grouping compatibility",
                    diagnostics.segmentationGroupingSuccessfulGroups > 0
                        ? String(format: "%.4f", diagnostics.segmentationGroupingAverageCompatibility)
                        : "—"
                )
                row(
                    "Avg grouping importance",
                    diagnostics.segmentationGroupingSuccessfulGroups > 0
                        ? String(format: "%.4f", diagnostics.segmentationGroupingAverageImportance)
                        : "—"
                )
                paintabilityPassRows(
                    title: "Silhouette Protection",
                    executed: diagnostics.segmentationSilhouetteProtectionExecuted,
                    seconds: diagnostics.segmentationSilhouetteProtectionSeconds
                )
                row(
                    "Total Pipeline Time",
                    GenerationDiagnostics.formatSeconds(diagnostics.segmentationPipelineTotalSeconds)
                )
            }

            section("Paintability Pipeline") {
                paintabilityPassRows(
                    title: "Noise Removal",
                    executed: diagnostics.paintabilityNoiseRemovalExecuted,
                    seconds: diagnostics.paintabilityNoiseRemovalSeconds
                )
                row("Noise candidates found", "\(diagnostics.paintabilityNoiseCandidatesFound)")
                row("Noise merges performed", "\(diagnostics.paintabilityNoiseMergesPerformed)")
                row(
                    "Avg removed region size",
                    diagnostics.paintabilityNoiseMergesPerformed > 0
                        ? String(format: "%.1f px", diagnostics.paintabilityNoiseAverageRemovedSize)
                        : "—"
                )
                row(
                    "Largest removed region",
                    diagnostics.paintabilityNoiseMergesPerformed > 0
                        ? "\(diagnostics.paintabilityNoiseLargestRemoved) px"
                        : "—"
                )
                row(
                    "Smallest removed region",
                    diagnostics.paintabilityNoiseMergesPerformed > 0
                        ? "\(diagnostics.paintabilityNoiseSmallestRemoved) px"
                        : "—"
                )
                paintabilityPassRows(
                    title: "Shape Recovery",
                    executed: diagnostics.paintabilityShapeRecoveryExecuted,
                    seconds: diagnostics.paintabilityShapeRecoverySeconds
                )
                row("Shape candidates analysed", "\(diagnostics.paintabilityShapeCandidatesAnalysed)")
                row("Shape regions merged", "\(diagnostics.paintabilityShapeRegionsMerged)")
                row(
                    "Avg recovered region size",
                    diagnostics.paintabilityShapeRegionsMerged > 0
                        ? String(format: "%.1f px", diagnostics.paintabilityShapeAverageRecoveredSize)
                        : "—"
                )
                row(
                    "Interior fragments removed",
                    diagnostics.paintabilityShapeRegionsMerged > 0
                        ? "\(diagnostics.paintabilityShapeInteriorFragmentsRemoved)"
                        : "—"
                )
                row(
                    "Largest recovered region",
                    diagnostics.paintabilityShapeRegionsMerged > 0
                        ? "\(diagnostics.paintabilityShapeLargestRecovered) px"
                        : "—"
                )
                row(
                    "Avg compatibility",
                    diagnostics.paintabilityShapeRegionsMerged > 0
                        ? String(format: "%.4f", diagnostics.paintabilityShapeAverageCompatibility)
                        : "—"
                )
                row(
                    "Avg importance penalty",
                    diagnostics.paintabilityShapeRegionsMerged > 0
                        ? String(format: "%.4f", diagnostics.paintabilityShapeAverageImportancePenalty)
                        : "—"
                )
                paintabilityPassRows(
                    title: "Paintability",
                    executed: diagnostics.paintabilityPassExecuted,
                    seconds: diagnostics.paintabilityPassSeconds
                )
                paintabilityPassRows(
                    title: "Difficulty Adjustment",
                    executed: diagnostics.paintabilityDifficultyAdjustmentExecuted,
                    seconds: diagnostics.paintabilityDifficultyAdjustmentSeconds
                )
                row(
                    "Total Pipeline Time",
                    GenerationDiagnostics.formatSeconds(diagnostics.paintabilityPipelineTotalSeconds)
                )
            }

            section("Number Placement Quality") {
                row(
                    "Primary / fallback",
                    "\(diagnostics.placementPrimaryCount) / \(diagnostics.placementFallbackCount)"
                )
                row(
                    "Avg quality",
                    String(format: "%.3f", diagnostics.placementAverageQualityScore)
                )
                row(
                    "Avg clearance",
                    String(format: "%.2f", diagnostics.placementAverageClearance)
                )
                row(
                    "Avg centre distance",
                    String(format: "%.2f", diagnostics.placementAverageCentreDistance)
                )
                row(
                    "Avg readability",
                    String(format: "%.3f", diagnostics.placementAverageReadabilityScore)
                )
                row("Candidates evaluated", "\(diagnostics.placementCandidatesEvaluated)")
                row("Candidates pruned", "\(diagnostics.placementCandidatesPruned)")
                row("Low clearance", "\(diagnostics.placementLowClearanceCount)")
                row(
                    "Placement time",
                    GenerationDiagnostics.formatSeconds(diagnostics.numberPlacementSeconds)
                )
            }

            section("Output") {
                row("Palette size", "\(diagnostics.finalPaletteSize)")
                row("Labels", "\(diagnostics.labelCount)")
                row("Export package", GenerationDiagnostics.formatBytes(diagnostics.exportPackageByteCount))
            }

            Divider()

            section("Totals") {
                row("Sum of stages", GenerationDiagnostics.formatSeconds(diagnostics.sumOfStageSeconds))
                row("Wall-clock total", GenerationDiagnostics.formatSeconds(diagnostics.wallClockTotalSeconds))
                row("Difference", GenerationDiagnostics.formatSeconds(diagnostics.timingDifferenceSeconds))
            }

            if diagnostics.hasProfilingMismatch {
                Text("⚠ Profiling mismatch detected")
                    .font(Typography.captionMedium)
                    .foregroundStyle(.orange)
            }

            HStack {
                Text("Total")
                    .font(Typography.panelLabel)
                Spacer()
                Text(GenerationDiagnostics.formatSeconds(diagnostics.sumOfStageSeconds))
                    .font(Typography.panelLabel)
                    .monospacedDigit()
            }
        }
    }

    private func performanceBreakdown(_ diagnostics: GenerationDiagnostics) -> some View {
        let longestName = diagnostics.longestStage?.name

        return section("Performance Breakdown") {
            if let longest = diagnostics.longestStage {
                row(
                    "Longest",
                    "\(longest.name) · \(GenerationDiagnostics.formatSeconds(longest.seconds))"
                )
            }
            if let shortest = diagnostics.shortestStage {
                row(
                    "Shortest",
                    "\(shortest.name) · \(GenerationDiagnostics.formatSeconds(shortest.seconds))"
                )
            }
            row(
                "Average",
                GenerationDiagnostics.formatSeconds(diagnostics.averagePipelineStageSeconds)
            )

            ForEach(diagnostics.pipelineStageTimings) { stage in
                percentageRow(
                    stage.name,
                    GenerationDiagnostics.formatPercent(stage.percentOfPipeline),
                    highlighted: stage.name == longestName
                )
            }
        }
    }

    private var recentGenerations: some View {
        section("Recent Generations") {
            if history.isEmpty {
                Text("No recent runs.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            } else {
                ForEach(history) { entry in
                    historyRow(entry)
                }

                Button("Clear History") {
                    expandedHistoryEntryID = nil
                    onClearHistory?()
                }
                .font(Typography.caption)
                .buttonStyle(.plain)
                .foregroundStyle(Theme.Colors.diagnosticsAccent)
                .padding(.top, 2)
            }
        }
    }

    private func historyRow(_ entry: GenerationDiagnosticsHistoryEntry) -> some View {
        let isExpanded = expandedHistoryEntryID == entry.id

        return VStack(alignment: .leading, spacing: 2) {
            Button {
                expandedHistoryEntryID = isExpanded ? nil : entry.id
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(Self.formatHistoryTime(entry.timestamp))
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                    Text(entry.diagnostics.difficulty.displayName)
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.diagnosticsAccent)
                    Spacer(minLength: Theme.Spacing.xxs)
                    Text(GenerationDiagnostics.formatSeconds(entry.totalGenerationSeconds))
                        .font(Typography.caption)
                        .monospacedDigit()
                    Text("·")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                    Text("\(entry.finalRegionCount) reg")
                        .font(Typography.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.Colors.subtleText)
                    Text("·")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                    Text("\(entry.candidatesMerged) merges")
                        .font(Typography.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.Colors.subtleText)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                historyExpandedSummary(entry)
                    .padding(.leading, Theme.Spacing.xs)
                    .padding(.bottom, 2)
            }
        }
    }

    private func historyExpandedSummary(_ entry: GenerationDiagnosticsHistoryEntry) -> some View {
        let diagnostics = entry.diagnostics
        return VStack(alignment: .leading, spacing: 2) {
            row("Difficulty", diagnostics.difficulty.displayName)
            row("Size", "\(entry.imageWidth) × \(entry.imageHeight)")
            row("Quantisation", GenerationDiagnostics.formatSeconds(diagnostics.quantisationSeconds))
            row("Segmentation", GenerationDiagnostics.formatSeconds(diagnostics.segmentationSeconds))
            row("Optimisation", GenerationDiagnostics.formatSeconds(diagnostics.optimisationSeconds))
            row("Number Placement", GenerationDiagnostics.formatSeconds(diagnostics.numberPlacementSeconds))
            row("Palette", GenerationDiagnostics.formatSeconds(diagnostics.paletteAssignmentSeconds))
            row("Export", GenerationDiagnostics.formatSeconds(diagnostics.exportSeconds))
            row("Preview", GenerationDiagnostics.formatSeconds(diagnostics.previewRenderSeconds))
            row("Sum of stages", GenerationDiagnostics.formatSeconds(entry.sumOfStageSeconds))
            row("Wall-clock", GenerationDiagnostics.formatSeconds(entry.wallClockTotalSeconds))
            row("Difference", GenerationDiagnostics.formatSeconds(entry.differenceSeconds))
            row("Regions", "\(entry.initialRegionCount) → \(entry.finalRegionCount)")
            row("Candidates", "\(entry.candidatesEvaluated)")
            row("Merges", "\(entry.candidatesMerged)")
        }
    }

    private func section(
        _ title: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Typography.captionMedium)
                .foregroundStyle(Theme.Colors.subtleText)
            content()
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private func paintabilityPassRows(
        title: String,
        executed: Bool,
        seconds: TimeInterval
    ) -> some View {
        Text(title)
            .font(Typography.caption)
            .foregroundStyle(Theme.Colors.subtleText)
            .padding(.top, 2)
        Text(executed ? "Executed" : "Not executed")
            .font(Typography.caption)
            .monospacedDigit()
        Text(GenerationDiagnostics.formatSeconds(seconds))
            .font(Typography.caption)
            .monospacedDigit()
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value)
                .font(Typography.caption)
                .monospacedDigit()
        }
    }

    /// Same layout as `row`, with a subtle accent on the longest stage.
    private func percentageRow(
        _ label: String,
        _ value: String,
        highlighted: Bool
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(highlighted ? Theme.Colors.diagnosticsAccent : Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value)
                .font(Typography.caption)
                .monospacedDigit()
                .foregroundStyle(highlighted ? Theme.Colors.diagnosticsAccent : Color.primary)
        }
    }

    private static func formatHistoryTime(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}

#Preview {
    let sample = GenerationDiagnostics(
        difficulty: .classic,
        difficultyPrimaryObjective: "Signature Huely balance of detail and paintability.",
        difficultyStrategySummary: "Moderate merges and colour sensitivity; preserve important features while keeping numbers readable.",
        difficultyMinimumPaintablePixels: 100,
        difficultyMinimumMergeScore: 0.55,
        difficultyMaximumPaletteDistance: 60,
        difficultyMaximumPasses: 5,
        difficultyTargetOptimisationQuality: 1.01,
        difficultyPlacementReadabilityWeight: 0.15,
        difficultyPlacementMinimumClearance: 1,
        imageWidth: 2048,
        imageHeight: 2048,
        imageLoadSeconds: 0.12,
        quantisationSeconds: 1.8,
        segmentationSeconds: 14.2,
        simplificationSeconds: 0.35,
        optimisationSeconds: 31.4,
        numberPlacementSeconds: 0.4,
        paletteAssignmentSeconds: 0.1,
        exportSeconds: 0.2,
        previewRenderSeconds: 0.5,
        sumOfStageSeconds: 48.72,
        wallClockTotalSeconds: 48.6,
        initialRegionCount: 4200,
        finalRegionCount: 860,
        optimisationPassCount: 6,
        candidatesEvaluated: 18400,
        candidatesMerged: 3340,
        mergeRejectedByColourGate: 9200,
        mergeRejectedByScoreThreshold: 4100,
        mergeRejectedByFragmentationGate: 120,
        mergeAcceptedReducedTiny: 1800,
        mergeAcceptedImprovedCompactness: 640,
        mergeAcceptedBetterPlacement: 420,
        tinyRegionsBefore: 480,
        tinyRegionsAfter: 62,
        thinSliverRegionsBefore: 210,
        thinSliverRegionsAfter: 74,
        simplificationAverageImportance: 0.612,
        simplificationAverageCompactness: 0.448,
        simplificationAverageNoiseProbability: 0.214,
        simplificationAverageEdgeStrength: 0.381,
        simplificationAverageColourContrast: 0.524,
        simplificationAverageShapeStability: 0.467,
        simplificationAverageNeighbourConsistency: 0.402,
        simplificationHighestImportanceRegionID: 42,
        simplificationLowestImportanceRegionID: 1803,
        simplificationHighestImportance: 0.941,
        simplificationLowestImportance: 0.082,
        importanceAveragePenalty: 0.084,
        importanceHighestPenalty: 0.162,
        importanceLowestPenalty: 0.012,
        mergesRejectedDueToImportance: 38,
        mergesAcceptedDespiteHighImportance: 12,
        mergeDecisionCandidatesAnalysed: 18400,
        mergeDecisionAccepted: 3340,
        mergeDecisionRejected: 15060,
        mergeDecisionAcceptanceRate: 18.2,
        mergeDecisionAverageScore: 0.312,
        mergeDecisionAverageImportancePenalty: 0.084,
        mergeDecisionAverageColourCompatibility: 0.18,
        mergeDecisionAverageBoundaryScore: 0.42,
        mergeDecisionAverageSizeScore: 0.55,
        mergeDecisionRejectionBreakdown: [
            MergeDecisionRejectionBreakdownEntry(
                reason: .colourCompatibilityFailed,
                count: 8735,
                percentage: 58.0
            ),
            MergeDecisionRejectionBreakdownEntry(
                reason: .scoreBelowThreshold,
                count: 2861,
                percentage: 19.0
            ),
            MergeDecisionRejectionBreakdownEntry(
                reason: .importancePenaltyTooHigh,
                count: 2108,
                percentage: 14.0
            ),
            MergeDecisionRejectionBreakdownEntry(
                reason: .boundaryTooWeak,
                count: 904,
                percentage: 6.0
            ),
            MergeDecisionRejectionBreakdownEntry(
                reason: .other,
                count: 452,
                percentage: 3.0
            ),
        ],
        colourCompatibilityStrategy: .legacyLinear,
        colourCompatibilityAverageRGBDistance: 96.4,
        colourCompatibilityMedianRGBDistance: 112.0,
        colourCompatibilityAverage: 0.18,
        colourCompatibilityLowest: 0.0,
        colourCompatibilityHighest: 1.0,
        colourCompatibilityAverageAccepted: 0.82,
        colourCompatibilityAverageRejected: 0.04,
        colourCompatibilityHistogram: [
            ColourCompatibilityHistogramBand(lowerBound: 0.90, upperBound: 1.00, totalCount: 1200, acceptedCount: 1100, rejectedCount: 100),
            ColourCompatibilityHistogramBand(lowerBound: 0.80, upperBound: 0.90, totalCount: 800, acceptedCount: 600, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.70, upperBound: 0.80, totalCount: 500, acceptedCount: 300, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.60, upperBound: 0.70, totalCount: 400, acceptedCount: 200, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.50, upperBound: 0.60, totalCount: 300, acceptedCount: 100, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.40, upperBound: 0.50, totalCount: 250, acceptedCount: 40, rejectedCount: 210),
            ColourCompatibilityHistogramBand(lowerBound: 0.30, upperBound: 0.40, totalCount: 200, acceptedCount: 0, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.20, upperBound: 0.30, totalCount: 250, acceptedCount: 0, rejectedCount: 250),
            ColourCompatibilityHistogramBand(lowerBound: 0.10, upperBound: 0.20, totalCount: 500, acceptedCount: 0, rejectedCount: 500),
            ColourCompatibilityHistogramBand(lowerBound: 0.00, upperBound: 0.10, totalCount: 14000, acceptedCount: 0, rejectedCount: 14000),
        ],
        colourCompatibilityCategories: [
            ColourCompatibilityCategoryCount(category: .excellent, count: 1200, percentage: 6.5),
            ColourCompatibilityCategoryCount(category: .veryGood, count: 800, percentage: 4.3),
            ColourCompatibilityCategoryCount(category: .good, count: 500, percentage: 2.7),
            ColourCompatibilityCategoryCount(category: .fair, count: 700, percentage: 3.8),
            ColourCompatibilityCategoryCount(category: .poor, count: 700, percentage: 3.8),
            ColourCompatibilityCategoryCount(category: .veryPoor, count: 14500, percentage: 78.8),
        ],
        colourCompatibilityCalibrationObservations: [
            "Active strategy: Legacy Linear",
            "Perceptual vs Legacy average compatibility delta: +0.220 (observation only).",
        ],
        colourCompatibilitySuggestedThresholdLower: 0.05,
        colourCompatibilitySuggestedThresholdUpper: 0.82,
        colourCompatibilityClusteredNearZero: true,
        colourCompatibilityNormalisationCorrect: true,
        colourCompatibilityLegacyAverage: 0.18,
        colourCompatibilityPerceptualAverage: 0.40,
        colourCompatibilityLegacyAcceptedAverage: 0.82,
        colourCompatibilityPerceptualAcceptedAverage: 0.88,
        colourCompatibilityLegacyRejectedAverage: 0.04,
        colourCompatibilityPerceptualRejectedAverage: 0.28,
        colourCompatibilityLegacyCategories: [
            ColourCompatibilityCategoryCount(category: .excellent, count: 1200, percentage: 6.5),
            ColourCompatibilityCategoryCount(category: .veryGood, count: 800, percentage: 4.3),
            ColourCompatibilityCategoryCount(category: .good, count: 500, percentage: 2.7),
            ColourCompatibilityCategoryCount(category: .fair, count: 700, percentage: 3.8),
            ColourCompatibilityCategoryCount(category: .poor, count: 700, percentage: 3.8),
            ColourCompatibilityCategoryCount(category: .veryPoor, count: 14500, percentage: 78.8),
        ],
        colourCompatibilityPerceptualCategories: [
            ColourCompatibilityCategoryCount(category: .excellent, count: 2800, percentage: 15.2),
            ColourCompatibilityCategoryCount(category: .veryGood, count: 1600, percentage: 8.7),
            ColourCompatibilityCategoryCount(category: .good, count: 1400, percentage: 7.6),
            ColourCompatibilityCategoryCount(category: .fair, count: 2200, percentage: 12.0),
            ColourCompatibilityCategoryCount(category: .poor, count: 2400, percentage: 13.0),
            ColourCompatibilityCategoryCount(category: .veryPoor, count: 8000, percentage: 43.5),
        ],
        colourCompatibilityLegacyHistogram: [
            ColourCompatibilityHistogramBand(lowerBound: 0.90, upperBound: 1.00, totalCount: 1200, acceptedCount: 1100, rejectedCount: 100),
            ColourCompatibilityHistogramBand(lowerBound: 0.80, upperBound: 0.90, totalCount: 800, acceptedCount: 600, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.70, upperBound: 0.80, totalCount: 500, acceptedCount: 300, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.60, upperBound: 0.70, totalCount: 400, acceptedCount: 200, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.50, upperBound: 0.60, totalCount: 300, acceptedCount: 100, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.40, upperBound: 0.50, totalCount: 250, acceptedCount: 40, rejectedCount: 210),
            ColourCompatibilityHistogramBand(lowerBound: 0.30, upperBound: 0.40, totalCount: 200, acceptedCount: 0, rejectedCount: 200),
            ColourCompatibilityHistogramBand(lowerBound: 0.20, upperBound: 0.30, totalCount: 250, acceptedCount: 0, rejectedCount: 250),
            ColourCompatibilityHistogramBand(lowerBound: 0.10, upperBound: 0.20, totalCount: 500, acceptedCount: 0, rejectedCount: 500),
            ColourCompatibilityHistogramBand(lowerBound: 0.00, upperBound: 0.10, totalCount: 14000, acceptedCount: 0, rejectedCount: 14000),
        ],
        colourCompatibilityPerceptualHistogram: [
            ColourCompatibilityHistogramBand(lowerBound: 0.90, upperBound: 1.00, totalCount: 2800, acceptedCount: 1200, rejectedCount: 1600),
            ColourCompatibilityHistogramBand(lowerBound: 0.80, upperBound: 0.90, totalCount: 1600, acceptedCount: 800, rejectedCount: 800),
            ColourCompatibilityHistogramBand(lowerBound: 0.70, upperBound: 0.80, totalCount: 1400, acceptedCount: 500, rejectedCount: 900),
            ColourCompatibilityHistogramBand(lowerBound: 0.60, upperBound: 0.70, totalCount: 1200, acceptedCount: 300, rejectedCount: 900),
            ColourCompatibilityHistogramBand(lowerBound: 0.50, upperBound: 0.60, totalCount: 1000, acceptedCount: 200, rejectedCount: 800),
            ColourCompatibilityHistogramBand(lowerBound: 0.40, upperBound: 0.50, totalCount: 1000, acceptedCount: 100, rejectedCount: 900),
            ColourCompatibilityHistogramBand(lowerBound: 0.30, upperBound: 0.40, totalCount: 1200, acceptedCount: 50, rejectedCount: 1150),
            ColourCompatibilityHistogramBand(lowerBound: 0.20, upperBound: 0.30, totalCount: 1400, acceptedCount: 0, rejectedCount: 1400),
            ColourCompatibilityHistogramBand(lowerBound: 0.10, upperBound: 0.20, totalCount: 1800, acceptedCount: 0, rejectedCount: 1800),
            ColourCompatibilityHistogramBand(lowerBound: 0.00, upperBound: 0.10, totalCount: 5000, acceptedCount: 0, rejectedCount: 5000),
        ],
        segmentationTextureSimplificationExecuted: true,
        segmentationTextureSimplificationSeconds: 0.001,
        segmentationTextureCandidatesFound: 120,
        segmentationTextureCandidatesMerged: 86,
        segmentationTextureAverageRemovedSize: 3.4,
        segmentationTextureLargestRemovedSize: 11,
        segmentationTextureSmallestRemovedSize: 1,
        segmentationTextureAverageCompatibility: 0.842,
        segmentationTextureAverageImportance: 0.186,
        segmentationPaintabilityGroupingExecuted: true,
        segmentationPaintabilityGroupingSeconds: 0.001,
        segmentationGroupingCandidatesFound: 48,
        segmentationGroupingSuccessfulGroups: 31,
        segmentationGroupingAverageGroupedSize: 42.6,
        segmentationGroupingLargestGroupedArea: 118,
        segmentationGroupingAverageCompatibility: 0.812,
        segmentationGroupingAverageImportance: 0.224,
        segmentationSilhouetteProtectionExecuted: true,
        segmentationSilhouetteProtectionSeconds: 0.001,
        segmentationPipelineTotalSeconds: 0.003,
        paintabilityNoiseRemovalExecuted: true,
        paintabilityNoiseRemovalSeconds: 0.001,
        paintabilityNoiseCandidatesFound: 48,
        paintabilityNoiseMergesPerformed: 36,
        paintabilityNoiseAverageRemovedSize: 3.2,
        paintabilityNoiseLargestRemoved: 12,
        paintabilityNoiseSmallestRemoved: 1,
        paintabilityShapeRecoveryExecuted: true,
        paintabilityShapeRecoverySeconds: 0.001,
        paintabilityShapeCandidatesAnalysed: 64,
        paintabilityShapeRegionsMerged: 41,
        paintabilityShapeAverageRecoveredSize: 186.4,
        paintabilityShapeInteriorFragmentsRemoved: 41,
        paintabilityShapeLargestRecovered: 920,
        paintabilityShapeAverageCompatibility: 0.812,
        paintabilityShapeAverageImportancePenalty: 0.214,
        paintabilityPassExecuted: true,
        paintabilityPassSeconds: 0.001,
        paintabilityDifficultyAdjustmentExecuted: true,
        paintabilityDifficultyAdjustmentSeconds: 0.001,
        paintabilityPipelineTotalSeconds: 0.004,
        placementPrimaryCount: 720,
        placementFallbackCount: 140,
        placementAverageQualityScore: 0.812,
        placementAverageClearance: 3.4,
        placementAverageCentreDistance: 2.1,
        placementAverageReadabilityScore: 0.68,
        placementCandidatesEvaluated: 42_000,
        placementCandidatesPruned: 180_000,
        placementLowClearanceCount: 48,
        finalPaletteSize: 16,
        labelCount: 860,
        exportPackageByteCount: 128_000
    )

    GenerationDiagnosticsPanel(
        diagnostics: sample,
        history: [
            GenerationDiagnosticsHistoryEntry(
                timestamp: Date().addingTimeInterval(-120),
                diagnostics: sample
            ),
            GenerationDiagnosticsHistoryEntry(
                timestamp: Date().addingTimeInterval(-300),
                diagnostics: GenerationDiagnostics(
                    difficulty: .relax,
                    difficultyPrimaryObjective: "Most approachable, enjoyable painting experience.",
                    difficultyStrategySummary: "Aggressive simplification: merge freely, enlarge regions, suppress tinies and slivers, favour readable numbers.",
                    difficultyMinimumPaintablePixels: 400,
                    difficultyMinimumMergeScore: 0.45,
                    difficultyMaximumPaletteDistance: 80,
                    difficultyMaximumPasses: 8,
                    difficultyTargetOptimisationQuality: 0.94,
                    difficultyPlacementReadabilityWeight: 0.25,
                    difficultyPlacementMinimumClearance: 2,
                    imageWidth: 1024,
                    imageHeight: 1024,
                    imageLoadSeconds: 0.08,
                    quantisationSeconds: 0.9,
                    segmentationSeconds: 6.1,
                    simplificationSeconds: 0.18,
                    optimisationSeconds: 12.4,
                    numberPlacementSeconds: 0.2,
                    paletteAssignmentSeconds: 0.05,
                    exportSeconds: 0.1,
                    previewRenderSeconds: 0.25,
                    sumOfStageSeconds: 20.08,
                    wallClockTotalSeconds: 20.0,
                    initialRegionCount: 2100,
                    finalRegionCount: 520,
                    optimisationPassCount: 4,
                    candidatesEvaluated: 8200,
                    candidatesMerged: 1580,
                    mergeRejectedByColourGate: 4100,
                    mergeRejectedByScoreThreshold: 1800,
                    mergeRejectedByFragmentationGate: 40,
                    mergeAcceptedReducedTiny: 700,
                    mergeAcceptedImprovedCompactness: 260,
                    mergeAcceptedBetterPlacement: 180,
                    tinyRegionsBefore: 220,
                    tinyRegionsAfter: 38,
                    thinSliverRegionsBefore: 90,
                    thinSliverRegionsAfter: 31,
                    simplificationAverageImportance: 0.548,
                    simplificationAverageCompactness: 0.512,
                    simplificationAverageNoiseProbability: 0.168,
                    simplificationAverageEdgeStrength: 0.290,
                    simplificationAverageColourContrast: 0.410,
                    simplificationAverageShapeStability: 0.538,
                    simplificationAverageNeighbourConsistency: 0.355,
                    simplificationHighestImportanceRegionID: 12,
                    simplificationLowestImportanceRegionID: 901,
                    simplificationHighestImportance: 0.902,
                    simplificationLowestImportance: 0.110,
                    importanceAveragePenalty: 0.042,
                    importanceHighestPenalty: 0.088,
                    importanceLowestPenalty: 0.006,
                    mergesRejectedDueToImportance: 14,
                    mergesAcceptedDespiteHighImportance: 22,
                    mergeDecisionCandidatesAnalysed: 8200,
                    mergeDecisionAccepted: 1580,
                    mergeDecisionRejected: 6620,
                    mergeDecisionAcceptanceRate: 19.3,
                    mergeDecisionAverageScore: 0.358,
                    mergeDecisionAverageImportancePenalty: 0.042,
                    mergeDecisionAverageColourCompatibility: 0.24,
                    mergeDecisionAverageBoundaryScore: 0.48,
                    mergeDecisionAverageSizeScore: 0.61,
                    mergeDecisionRejectionBreakdown: [
                        MergeDecisionRejectionBreakdownEntry(
                            reason: .colourCompatibilityFailed,
                            count: 3840,
                            percentage: 58.0
                        ),
                        MergeDecisionRejectionBreakdownEntry(
                            reason: .scoreBelowThreshold,
                            count: 1258,
                            percentage: 19.0
                        ),
                        MergeDecisionRejectionBreakdownEntry(
                            reason: .importancePenaltyTooHigh,
                            count: 927,
                            percentage: 14.0
                        ),
                        MergeDecisionRejectionBreakdownEntry(
                            reason: .boundaryTooWeak,
                            count: 397,
                            percentage: 6.0
                        ),
                        MergeDecisionRejectionBreakdownEntry(
                            reason: .other,
                            count: 198,
                            percentage: 3.0
                        ),
                    ],
                    colourCompatibilityStrategy: .legacyLinear,
                    colourCompatibilityAverageRGBDistance: 88.2,
                    colourCompatibilityMedianRGBDistance: 98.0,
                    colourCompatibilityAverage: 0.24,
                    colourCompatibilityLowest: 0.0,
                    colourCompatibilityHighest: 1.0,
                    colourCompatibilityAverageAccepted: 0.78,
                    colourCompatibilityAverageRejected: 0.06,
                    colourCompatibilityHistogram: ColourCompatibilityStatistics.empty.histogram,
                    colourCompatibilityCategories: ColourCompatibilityStatistics.empty.categoryCounts,
                    colourCompatibilityCalibrationObservations: [
                        "Active strategy: Legacy Linear",
                    ],
                    colourCompatibilitySuggestedThresholdLower: 0.06,
                    colourCompatibilitySuggestedThresholdUpper: 0.78,
                    colourCompatibilityClusteredNearZero: true,
                    colourCompatibilityNormalisationCorrect: true,
                    colourCompatibilityLegacyAverage: 0.24,
                    colourCompatibilityPerceptualAverage: 0.44,
                    colourCompatibilityLegacyAcceptedAverage: 0.78,
                    colourCompatibilityPerceptualAcceptedAverage: 0.85,
                    colourCompatibilityLegacyRejectedAverage: 0.06,
                    colourCompatibilityPerceptualRejectedAverage: 0.30,
                    colourCompatibilityLegacyCategories: ColourCompatibilityStatistics.empty.categoryCounts,
                    colourCompatibilityPerceptualCategories: ColourCompatibilityStatistics.empty.categoryCounts,
                    colourCompatibilityLegacyHistogram: ColourCompatibilityStatistics.empty.histogram,
                    colourCompatibilityPerceptualHistogram: ColourCompatibilityStatistics.empty.histogram,
                    segmentationTextureSimplificationExecuted: true,
                    segmentationTextureSimplificationSeconds: 0.001,
                    segmentationTextureCandidatesFound: 54,
                    segmentationTextureCandidatesMerged: 38,
                    segmentationTextureAverageRemovedSize: 2.9,
                    segmentationTextureLargestRemovedSize: 9,
                    segmentationTextureSmallestRemovedSize: 1,
                    segmentationTextureAverageCompatibility: 0.810,
                    segmentationTextureAverageImportance: 0.172,
                    segmentationPaintabilityGroupingExecuted: true,
                    segmentationPaintabilityGroupingSeconds: 0.001,
                    segmentationGroupingCandidatesFound: 22,
                    segmentationGroupingSuccessfulGroups: 14,
                    segmentationGroupingAverageGroupedSize: 38.2,
                    segmentationGroupingLargestGroupedArea: 96,
                    segmentationGroupingAverageCompatibility: 0.798,
                    segmentationGroupingAverageImportance: 0.210,
                    segmentationSilhouetteProtectionExecuted: true,
                    segmentationSilhouetteProtectionSeconds: 0.001,
                    segmentationPipelineTotalSeconds: 0.003,
                    paintabilityNoiseRemovalExecuted: true,
                    paintabilityNoiseRemovalSeconds: 0.001,
                    paintabilityNoiseCandidatesFound: 22,
                    paintabilityNoiseMergesPerformed: 18,
                    paintabilityNoiseAverageRemovedSize: 2.8,
                    paintabilityNoiseLargestRemoved: 8,
                    paintabilityNoiseSmallestRemoved: 1,
                    paintabilityShapeRecoveryExecuted: true,
                    paintabilityShapeRecoverySeconds: 0.001,
                    paintabilityShapeCandidatesAnalysed: 28,
                    paintabilityShapeRegionsMerged: 19,
                    paintabilityShapeAverageRecoveredSize: 142.0,
                    paintabilityShapeInteriorFragmentsRemoved: 19,
                    paintabilityShapeLargestRecovered: 640,
                    paintabilityShapeAverageCompatibility: 0.790,
                    paintabilityShapeAverageImportancePenalty: 0.188,
                    paintabilityPassExecuted: true,
                    paintabilityPassSeconds: 0.001,
                    paintabilityDifficultyAdjustmentExecuted: true,
                    paintabilityDifficultyAdjustmentSeconds: 0.001,
                    paintabilityPipelineTotalSeconds: 0.004,
                    placementPrimaryCount: 430,
                    placementFallbackCount: 90,
                    placementAverageQualityScore: 0.790,
                    placementAverageClearance: 2.8,
                    placementAverageCentreDistance: 1.9,
                    placementAverageReadabilityScore: 0.64,
                    placementCandidatesEvaluated: 18_000,
                    placementCandidatesPruned: 62_000,
                    placementLowClearanceCount: 22,
                    finalPaletteSize: 12,
                    labelCount: 520,
                    exportPackageByteCount: 64_000
                )
            ),
        ],
        onClearHistory: {}
    )
    .padding()
}
