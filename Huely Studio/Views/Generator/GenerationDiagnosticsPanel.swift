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
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 360, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private func content(_ diagnostics: GenerationDiagnostics) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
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
                row("Optimisation", GenerationDiagnostics.formatSeconds(diagnostics.optimisationSeconds))
                row("Number Placement", GenerationDiagnostics.formatSeconds(diagnostics.numberPlacementSeconds))
                row("Palette", GenerationDiagnostics.formatSeconds(diagnostics.paletteAssignmentSeconds))
                row("Export", GenerationDiagnostics.formatSeconds(diagnostics.exportSeconds))
                row("Preview", GenerationDiagnostics.formatSeconds(diagnostics.previewRenderSeconds))
            }

            Divider()

            performanceBreakdown(diagnostics)

            Divider()

            section("Segmentation") {
                row("Initial regions", "\(diagnostics.initialRegionCount)")
                row("Final regions", "\(diagnostics.finalRegionCount)")
            }

            section("Optimisation") {
                row("Passes", "\(diagnostics.optimisationPassCount)")
                row("Candidates evaluated", "\(diagnostics.candidatesEvaluated)")
                row("Candidates merged", "\(diagnostics.candidatesMerged)")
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
}

#Preview {
    GenerationDiagnosticsPanel(
        diagnostics: GenerationDiagnostics(
            imageWidth: 2048,
            imageHeight: 2048,
            imageLoadSeconds: 0.12,
            quantisationSeconds: 1.8,
            segmentationSeconds: 14.2,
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
            finalPaletteSize: 16,
            labelCount: 860,
            exportPackageByteCount: 128_000
        )
    )
    .padding()
}
