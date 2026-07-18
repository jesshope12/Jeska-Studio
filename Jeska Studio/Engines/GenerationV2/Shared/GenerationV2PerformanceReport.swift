//
//  GenerationV2PerformanceReport.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// One timed stage (or Region Builder substage) for Generation V2 diagnostics.
///
/// Sprint G4.3a — diagnostics only. Does not affect generation behaviour.
nonisolated struct GenerationV2StageTiming: Sendable, Equatable {
    let name: String
    /// Wall-clock elapsed for the stage in milliseconds.
    let milliseconds: Double
    /// Share of the reported total generation time (`0...100`).
    let percentOfTotal: Double

    var seconds: Double { milliseconds / 1_000 }
}

/// Region Builder substage timings (milliseconds).
nonisolated struct RegionBuilderStageTimings: Sendable, Equatable {
    let seedSelectionMilliseconds: Double
    let growthMilliseconds: Double
    let budgetMilliseconds: Double
    let coverageMilliseconds: Double

    var totalMilliseconds: Double {
        seedSelectionMilliseconds
            + growthMilliseconds
            + budgetMilliseconds
            + coverageMilliseconds
    }

    static let zero = RegionBuilderStageTimings(
        seedSelectionMilliseconds: 0,
        growthMilliseconds: 0,
        budgetMilliseconds: 0,
        coverageMilliseconds: 0
    )
}

/// Timings collected inside the Generation V2 middle pipeline
/// (Visual Analysis → Region Refinement), plus geometry counters.
///
/// Outer stages (Import, Quantisation, Tail, Placement, Export) are attached by
/// the ViewModel when printing the full report.
nonisolated struct GenerationV2MiddleStageTimings: Sendable, Equatable {
    let visualAnalysisMilliseconds: Double
    let paintabilityDecisionMilliseconds: Double
    let regionBuilder: RegionBuilderStageTimings
    let regionRefinementMilliseconds: Double

    let imageWidth: Int
    let imageHeight: Int
    let seedCount: Int
    let regionCount: Int
    let regionBudgetTarget: Int?
    let regionBudgetMinimum: Int?
    let regionBudgetMaximum: Int?
    let coverageComplete: Bool
    let coverageDiagnostics: CoverageDiagnostics

    var pixelCount: Int { imageWidth * imageHeight }

    var regionBuilderMilliseconds: Double { regionBuilder.totalMilliseconds }

    var totalMilliseconds: Double {
        visualAnalysisMilliseconds
            + paintabilityDecisionMilliseconds
            + regionBuilderMilliseconds
            + regionRefinementMilliseconds
    }
}

/// Full Generation V2 run timing report (Import → Export).
nonisolated struct GenerationV2PerformanceReport: Sendable, Equatable {
    let difficultyDisplayName: String
    let imageWidth: Int
    let imageHeight: Int
    let pixelCount: Int
    let seedCount: Int
    let regionCount: Int
    let regionBudgetTarget: Int?
    let regionBudgetMinimum: Int?
    let regionBudgetMaximum: Int?
    let coverageComplete: Bool
    let coverageAssignedPixels: Int
    let coverageUnassignedPixels: Int
    let coveragePercentage: Float
    let coveragePixelsFilled: Int
    /// Sprint G4.3b — Coverage internal phase timings / counters (diagnostics only).
    let coverageInternalProfile: CoverageInternalProfile

    let stages: [GenerationV2StageTiming]
    /// Sum of reported stage milliseconds (denominator for percentages).
    let totalMilliseconds: Double
    /// Measured wall-clock for the orchestrated pipeline span (milliseconds).
    let wallClockMilliseconds: Double

    /// Human-readable console dump for Sprint G4.3a diagnostics.
    var consoleSummary: String {
        var lines: [String] = []
        lines.append("=== Generation V2 Performance Report (G4.3a) ===")
        lines.append("Difficulty: \(difficultyDisplayName)")
        lines.append(
            "Image: \(imageWidth) × \(imageHeight) (\(formatInt(pixelCount)) px)"
        )
        lines.append(
            "Seeds: \(seedCount) · Regions: \(regionCount) · Budget target: \(budgetLabel)"
        )
        if let minimum = regionBudgetMinimum, let maximum = regionBudgetMaximum {
            lines.append("Budget range: \(minimum)…\(maximum)")
        }
        lines.append(
            "Coverage: \(coverageComplete ? "complete" : "incomplete")"
                + " · assigned \(formatInt(coverageAssignedPixels))"
                + " · unassigned \(formatInt(coverageUnassignedPixels))"
                + " · \(String(format: "%.2f", coveragePercentage))%"
                + " · filled \(formatInt(coveragePixelsFilled))"
        )
        lines.append("────────────────────")
        lines.append(formatTableRow(name: "Stage", milliseconds: "ms", percent: "% total"))

        for stage in stages {
            let percentLabel = String(format: "%.1f%%", stage.percentOfTotal)
            lines.append(
                formatTableRow(
                    name: stage.name,
                    milliseconds: formatMilliseconds(stage.milliseconds),
                    percent: percentLabel
                )
            )
        }

        lines.append("────────────────────")
        lines.append(
            "Sum of stages: \(formatMilliseconds(totalMilliseconds)) ms"
                + " (\(formatSeconds(totalMilliseconds / 1_000)))"
        )
        lines.append(
            "Wall-clock:    \(formatMilliseconds(wallClockMilliseconds)) ms"
                + " (\(formatSeconds(wallClockMilliseconds / 1_000)))"
        )

        if let bottleneck = stages.max(by: { $0.milliseconds < $1.milliseconds }) {
            lines.append(
                "Largest stage: \(bottleneck.name)"
                    + " · \(formatMilliseconds(bottleneck.milliseconds)) ms"
                    + " (\(String(format: "%.1f", bottleneck.percentOfTotal))%)"
            )
        }

        // Highlight Region Builder substages when they dominate.
        let builderStages = stages.filter { $0.name.hasPrefix("  ") }
        if let slowestSub = builderStages.max(by: { $0.milliseconds < $1.milliseconds }),
           slowestSub.milliseconds > 0
        {
            lines.append(
                "Slowest Region Builder substage: \(slowestSub.name.trimmingCharacters(in: .whitespaces))"
                    + " · \(formatMilliseconds(slowestSub.milliseconds)) ms"
            )
        }

        lines.append("=== End V2 Performance Report ===")

        // Sprint G4.3b — append Coverage internal breakdown when collected.
        if coverageInternalProfile.timings.totalMilliseconds > 0
            || coverageInternalProfile.counters.frontierIterations > 0
        {
            lines.append("")
            lines.append(coverageInternalProfile.consoleSummary)
        }

        return lines.joined(separator: "\n")
    }

    private var budgetLabel: String {
        if let target = regionBudgetTarget {
            return "\(target)"
        }
        return "n/a"
    }

    /// Builds a full report from outer ViewModel timings + middle-pipeline timings.
    static func make(
        difficultyDisplayName: String,
        importMilliseconds: Double,
        quantisationMilliseconds: Double,
        middle: GenerationV2MiddleStageTimings,
        tailAdapterMilliseconds: Double,
        numberPlacementMilliseconds: Double,
        exportMilliseconds: Double,
        wallClockMilliseconds: Double
    ) -> GenerationV2PerformanceReport {
        var raw: [(String, Double)] = [
            ("Import", importMilliseconds),
            ("Colour Quantisation", quantisationMilliseconds),
            ("Visual Analysis", middle.visualAnalysisMilliseconds),
            ("Paintability Decision", middle.paintabilityDecisionMilliseconds),
            ("Region Builder (total)", middle.regionBuilderMilliseconds),
            ("  Seed Selection", middle.regionBuilder.seedSelectionMilliseconds),
            ("  Region Growth", middle.regionBuilder.growthMilliseconds),
            ("  Region Budget", middle.regionBuilder.budgetMilliseconds),
            ("  Coverage", middle.regionBuilder.coverageMilliseconds),
            ("Region Refinement", middle.regionRefinementMilliseconds),
            ("Tail Adapter", tailAdapterMilliseconds),
            ("Number Placement", numberPlacementMilliseconds),
            ("Export", exportMilliseconds),
        ]

        // Denominator excludes indented substages (already counted in Region Builder total).
        let total = raw
            .filter { !$0.0.hasPrefix("  ") }
            .reduce(0.0) { $0 + $1.1 }

        let stages: [GenerationV2StageTiming] = raw.map { name, ms in
            let percent: Double
            if total > 0 {
                percent = (ms / total) * 100
            } else {
                percent = 0
            }
            return GenerationV2StageTiming(
                name: name,
                milliseconds: ms,
                percentOfTotal: percent
            )
        }

        return GenerationV2PerformanceReport(
            difficultyDisplayName: difficultyDisplayName,
            imageWidth: middle.imageWidth,
            imageHeight: middle.imageHeight,
            pixelCount: middle.pixelCount,
            seedCount: middle.seedCount,
            regionCount: middle.regionCount,
            regionBudgetTarget: middle.regionBudgetTarget,
            regionBudgetMinimum: middle.regionBudgetMinimum,
            regionBudgetMaximum: middle.regionBudgetMaximum,
            coverageComplete: middle.coverageComplete,
            coverageAssignedPixels: middle.coverageDiagnostics.assignedPixels,
            coverageUnassignedPixels: middle.coverageDiagnostics.unassignedPixels,
            coveragePercentage: middle.coverageDiagnostics.coveragePercentage,
            coveragePixelsFilled: middle.coverageDiagnostics.pixelsAssignedDuringCoverage,
            coverageInternalProfile: middle.coverageDiagnostics.internalProfile,
            stages: stages,
            totalMilliseconds: total,
            wallClockMilliseconds: wallClockMilliseconds
        )
    }

    private static func formatMilliseconds(_ value: Double) -> String {
        if value >= 1_000 {
            return String(format: "%.0f", value)
        }
        if value >= 10 {
            return String(format: "%.1f", value)
        }
        return String(format: "%.2f", value)
    }

    private static func formatSeconds(_ value: Double) -> String {
        String(format: "%.3fs", value)
    }

    private static func formatInt(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    /// Aligned table row using Swift padding (not C `%s` with Swift `String`).
    private static func formatTableRow(name: String, milliseconds: String, percent: String) -> String {
        let nameColumn = pad(name, width: 28, alignment: .left)
        let msColumn = pad(milliseconds, width: 12, alignment: .right)
        let percentColumn = pad(percent, width: 10, alignment: .right)
        return "\(nameColumn) \(msColumn) \(percentColumn)"
    }

    private enum PadAlignment {
        case left
        case right
    }

    private static func pad(_ text: String, width: Int, alignment: PadAlignment) -> String {
        let count = text.count
        if count >= width {
            return text
        }
        let padding = String(repeating: " ", count: width - count)
        switch alignment {
        case .left:
            return text + padding
        case .right:
            return padding + text
        }
    }

    private func formatMilliseconds(_ value: Double) -> String {
        Self.formatMilliseconds(value)
    }

    private func formatSeconds(_ value: Double) -> String {
        Self.formatSeconds(value)
    }

    private func formatInt(_ value: Int) -> String {
        Self.formatInt(value)
    }

    private func formatTableRow(name: String, milliseconds: String, percent: String) -> String {
        Self.formatTableRow(name: name, milliseconds: milliseconds, percent: percent)
    }
}

extension TimeInterval {
    /// Converts profiler seconds to milliseconds for V2 performance reports.
    var milliseconds: Double { self * 1_000 }
}
