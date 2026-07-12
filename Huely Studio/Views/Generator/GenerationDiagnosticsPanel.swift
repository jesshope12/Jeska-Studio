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
