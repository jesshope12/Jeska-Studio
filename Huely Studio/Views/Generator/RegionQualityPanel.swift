//
//  RegionQualityPanel.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import SwiftUI

/// Diagnostics panel summarising region quality classifications for the last run.
struct RegionQualityPanel: View {
    let report: RegionQualityReport?
    @Binding var showHeatmap: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Region Quality")
                .font(Typography.sectionTitle)

            Toggle("Show Region Quality Heatmap", isOn: $showHeatmap)
                .toggleStyle(.checkbox)
                .font(Typography.caption)
                .disabled(report == nil)

            Divider()

            if let report {
                statistics(report)
                legend
            } else {
                Text("Run a generation to analyse region quality.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 360, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private func statistics(_ report: RegionQualityReport) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            section("Counts") {
                row("Total regions", "\(report.totalRegions)")
                row("Healthy", "\(report.healthyCount)")
                row("Small", "\(report.smallCount)")
                row("Tiny", "\(report.tinyCount)")
                row("Thin / Sliver", "\(report.thinSliverCount)")
                row("Difficult Number Placement", "\(report.difficultNumberPlacementCount)")
            }

            section("Area") {
                row("Largest region", "\(report.largestRegionArea) px")
                row("Smallest region", "\(report.smallestRegionArea) px")
                row(
                    "Average region area",
                    String(format: "%.1f px", report.averageRegionArea)
                )
            }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Heatmap Legend")
                .font(Typography.captionMedium)
                .foregroundStyle(Theme.Colors.subtleText)

            ForEach(RegionQualityClassification.allCases) { classification in
                HStack(spacing: Theme.Spacing.xs) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Self.swiftUIColor(for: classification))
                        .frame(width: 12, height: 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(Theme.Colors.panelBorder, lineWidth: 1)
                        )
                    Text(classification.displayName)
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                }
            }
        }
        .padding(.top, 2)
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

    private static func swiftUIColor(
        for classification: RegionQualityClassification
    ) -> Color {
        let rgba = RegionQualityOverlayRenderer.rgba(for: classification)
        return Color(
            red: Double(rgba.r) / 255,
            green: Double(rgba.g) / 255,
            blue: Double(rgba.b) / 255
        )
    }
}

#Preview {
    RegionQualityPanel(
        report: RegionQualityReport(
            qualities: [],
            totalRegions: 120,
            healthyCount: 80,
            smallCount: 20,
            tinyCount: 5,
            thinSliverCount: 10,
            difficultNumberPlacementCount: 5,
            largestRegionArea: 4200,
            smallestRegionArea: 8,
            averageRegionArea: 186.4
        ),
        showHeatmap: .constant(true)
    )
    .padding()
}
