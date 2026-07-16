//
//  BenchmarkPanel.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import SwiftUI

/// Development-only panel summarising Benchmark Artwork Suite validation.
struct BenchmarkPanel: View {
    let report: BenchmarkReport?
    var mergeQualitySummary: MergeQualityBenchmark.ComparisonSummary?
    var numberPlacementSummary: NumberPlacementBenchmark.ComparisonSummary?
    var difficultySummary: DifficultyBenchmark.ComparisonSummary?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Benchmark Artwork")
                .font(Typography.sectionTitle)

            Divider()

            if let report {
                content(report)
            } else {
                Text("Benchmark suite not loaded.")
                    .font(Typography.caption)
                    .foregroundStyle(Theme.Colors.subtleText)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: 360, alignment: .leading)
        .background(Theme.Colors.panelBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.panel))
    }

    private func content(_ report: BenchmarkReport) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            section("Suite") {
                row("Total images", "\(report.benchmarkCount)")
                row("Categories", "\(report.categoryCount)")
                row(
                    "Manifest version",
                    report.manifestVersion ?? "—"
                )
                statusRow(report)
            }

            if let mergeQualitySummary {
                Divider()
                section("Merge Quality (3.3)") {
                    row(
                        "Quality factors",
                        mergeQualitySummary.qualityFactorsEnabled ? "Enabled" : "Disabled"
                    )
                    row(
                        "Suite ready",
                        mergeQualitySummary.suiteValid ? "Yes" : "No"
                    )
                    ForEach(Array(mergeQualitySummary.messages.enumerated()), id: \.offset) { _, message in
                        Text(message)
                            .font(Typography.caption)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }
            }

            if let numberPlacementSummary {
                Divider()
                section("Number Placement (3.4)") {
                    row(
                        "Quality factors",
                        numberPlacementSummary.qualityFactorsEnabled ? "Enabled" : "Disabled"
                    )
                    row(
                        "Perf optimisations",
                        numberPlacementSummary.performanceOptimisationsEnabled ? "Enabled" : "Disabled"
                    )
                    ForEach(Array(numberPlacementSummary.messages.enumerated()), id: \.offset) { _, message in
                        Text(message)
                            .font(Typography.caption)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }
            }

            if let difficultySummary {
                Divider()
                section("Difficulty Engine (3.5)") {
                    row(
                        "Profiles distinct",
                        difficultySummary.profilesDistinct ? "Yes" : "No"
                    )
                    row(
                        "Engine authority",
                        difficultySummary.engineIsAuthority ? "Yes" : "No"
                    )
                    row(
                        "Suite ready",
                        difficultySummary.suiteValid ? "Yes" : "No"
                    )
                    ForEach(Array(difficultySummary.messages.enumerated()), id: \.offset) { _, message in
                        Text(message)
                            .font(Typography.caption)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }
            }

            if !report.missingCategories.isEmpty {
                Divider()
                section("Missing Categories") {
                    ForEach(report.missingCategories, id: \.self) { category in
                        Text(category)
                            .font(Typography.caption)
                            .foregroundStyle(.orange)
                    }
                }
            }

            Divider()

            section("Missing Assets") {
                if report.missingAssets.isEmpty {
                    Text("None")
                        .font(Typography.caption)
                        .foregroundStyle(Theme.Colors.subtleText)
                } else {
                    ForEach(report.missingAssets, id: \.self) { path in
                        Text(path)
                            .font(Typography.caption)
                            .foregroundStyle(.orange)
                    }
                }
            }

            if !report.validationMessages.isEmpty {
                Divider()
                section("Validation") {
                    ForEach(Array(report.validationMessages.enumerated()), id: \.offset) { _, message in
                        Text(message)
                            .font(Typography.caption)
                            .foregroundStyle(Theme.Colors.subtleText)
                    }
                }
            }
        }
    }

    private func statusRow(_ report: BenchmarkReport) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Validation")
                .font(Typography.caption)
                .foregroundStyle(Theme.Colors.subtleText)
            Spacer(minLength: Theme.Spacing.sm)
            Text(report.isValid ? "✓ \(report.validationStatusLabel)" : "⚠ \(report.validationStatusLabel)")
                .font(Typography.caption)
                .foregroundStyle(report.isValid ? Color.primary : .orange)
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
}

#Preview {
    BenchmarkPanel(
        report: BenchmarkReport(
            benchmarkCount: 11,
            categoryCount: 11,
            isValid: true,
            missingAssets: [],
            missingCategories: [],
            manifestVersion: "1.0.0",
            validationMessages: [
                "All required category folders are present.",
                "Manifest loaded (version 1.0.0).",
                "All manifest assets are present.",
                "Benchmark suite validation passed.",
            ]
        ),
        mergeQualitySummary: MergeQualityBenchmark.ComparisonSummary(
            suiteValid: true,
            suiteBenchmarkCount: 11,
            suiteCategoryCount: 11,
            suiteMissingAssets: 0,
            qualityFactorsEnabled: true,
            messages: [
                "Merge quality factors: mergedShapeBenefit, placementSuitabilityBenefit, fragmentation gate.",
            ]
        ),
        numberPlacementSummary: NumberPlacementBenchmark.ComparisonSummary(
            suiteValid: true,
            suiteBenchmarkCount: 11,
            suiteCategoryCount: 11,
            qualityFactorsEnabled: true,
            performanceOptimisationsEnabled: true,
            messages: [
                "Placement quality factors: clearance, centre proximity, readability; plateau pruning enabled.",
            ]
        ),
        difficultySummary: DifficultyBenchmark.ComparisonSummary(
            suiteValid: true,
            suiteBenchmarkCount: 11,
            suiteCategoryCount: 11,
            profilesDistinct: true,
            engineIsAuthority: true,
            messages: [
                "Difficulty Engine profiles: Relax / Classic / Masterpiece are distinct and deterministic.",
            ]
        )
    )
    .padding()
}
