//
//  CoverageInternalProfile.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 18/07/2026.
//

import Foundation

/// Sprint G4.3b — Coverage internal phase timings (diagnostics only).
///
/// Does not affect paintability, ownership, traversal order, or determinism.
nonisolated struct CoverageInternalTimings: Sendable, Equatable {
    var rgbExtractionMilliseconds: Double = 0
    var colourKeyGenerationMilliseconds: Double = 0
    var ownershipSeedingMilliseconds: Double = 0
    var initialFrontierMilliseconds: Double = 0
    var frontierExpansionMilliseconds: Double = 0
    var frontierSortingMilliseconds: Double = 0
    var popNextItemMilliseconds: Double = 0
    /// Exclusive wall time of `bestAssignment` at the frontier-loop call site.
    var frontierBestAssignmentMilliseconds: Double = 0
    var neighbourEnqueueMilliseconds: Double = 0
    var loopOverheadMilliseconds: Double = 0
    var leftoverResolutionMilliseconds: Double = 0
    var relaxedExpansionMilliseconds: Double = 0
    var remainingScanMilliseconds: Double = 0
    var nearestOwnedBFSMilliseconds: Double = 0
    var regionRebuildMilliseconds: Double = 0
    var diagnosticsMilliseconds: Double = 0
    /// Cross-cutting: total time inside every `bestAssignment` call.
    var bestAssignmentTotalMilliseconds: Double = 0

    /// Top-level Coverage phases (should approximate Coverage wall-clock).
    var totalMilliseconds: Double {
        rgbExtractionMilliseconds
            + colourKeyGenerationMilliseconds
            + ownershipSeedingMilliseconds
            + initialFrontierMilliseconds
            + frontierExpansionMilliseconds
            + leftoverResolutionMilliseconds
            + regionRebuildMilliseconds
            + diagnosticsMilliseconds
    }
}

/// Sprint G4.3b — Coverage internal counters (diagnostics only).
nonisolated struct CoverageInternalCounters: Sendable, Equatable {
    var initialFrontierSize: Int = 0
    var maximumFrontierSize: Int = 0
    var frontierIterations: Int = 0
    var bestAssignmentCalls: Int = 0
    var pixelsAssigned: Int = 0
    var pixelsRetired: Int = 0
    var pixelsSkippedAlreadyOwned: Int = 0
}

/// Combined Coverage internal diagnostics snapshot (Sprint G4.3b).
nonisolated struct CoverageInternalProfile: Sendable, Equatable {
    var timings: CoverageInternalTimings
    var counters: CoverageInternalCounters

    static let zero = CoverageInternalProfile(
        timings: CoverageInternalTimings(),
        counters: CoverageInternalCounters()
    )

    /// Human-readable console dump for Sprint G4.3b diagnostics.
    var consoleSummary: String {
        let t = timings
        let c = counters
        let total = t.totalMilliseconds
        var lines: [String] = []
        lines.append("=== Coverage Internal Profile (G4.3b) ===")
        lines.append(Self.row("Phase", "ms", "% cov"))
        lines.append(Self.phase("RGB Extraction", t.rgbExtractionMilliseconds, total))
        lines.append(Self.phase("Colour Key Generation", t.colourKeyGenerationMilliseconds, total))
        lines.append(Self.phase("Ownership Seeding", t.ownershipSeedingMilliseconds, total))
        lines.append(Self.phase("Initial Frontier Construction", t.initialFrontierMilliseconds, total))
        lines.append(Self.phase("Frontier Expansion", t.frontierExpansionMilliseconds, total))
        lines.append(Self.phase("  Frontier Sorting", t.frontierSortingMilliseconds, total))
        lines.append(Self.phase("  Pop Next Item", t.popNextItemMilliseconds, total))
        lines.append(Self.phase("  bestAssignment()", t.frontierBestAssignmentMilliseconds, total))
        lines.append(Self.phase("  Neighbour Enqueue", t.neighbourEnqueueMilliseconds, total))
        lines.append(Self.phase("  Loop Overhead", t.loopOverheadMilliseconds, total))
        lines.append(Self.phase("Leftover Resolution", t.leftoverResolutionMilliseconds, total))
        lines.append(Self.phase("  Relaxed Expansion", t.relaxedExpansionMilliseconds, total))
        lines.append(Self.phase("  Remaining Scan", t.remainingScanMilliseconds, total))
        lines.append(Self.phase("  Nearest Owned BFS", t.nearestOwnedBFSMilliseconds, total))
        lines.append(Self.phase("Region Rebuild", t.regionRebuildMilliseconds, total))
        lines.append(Self.phase("Diagnostics", t.diagnosticsMilliseconds, total))
        lines.append("────────────────────")
        lines.append(
            "Sum of Coverage phases: \(Self.formatMs(total)) ms"
        )
        lines.append(
            "bestAssignment() total (all call sites): \(Self.formatMs(t.bestAssignmentTotalMilliseconds)) ms"
                + " · \(Self.formatInt(c.bestAssignmentCalls)) calls"
        )
        lines.append("────────────────────")
        lines.append("Counters")
        lines.append("  Initial frontier size:     \(Self.formatInt(c.initialFrontierSize))")
        lines.append("  Maximum frontier size:    \(Self.formatInt(c.maximumFrontierSize))")
        lines.append("  Frontier iterations:      \(Self.formatInt(c.frontierIterations))")
        lines.append("  bestAssignment() calls:   \(Self.formatInt(c.bestAssignmentCalls))")
        lines.append("  Pixels assigned:          \(Self.formatInt(c.pixelsAssigned))")
        lines.append("  Pixels retired:           \(Self.formatInt(c.pixelsRetired))")
        lines.append("  Pixels skipped (owned):   \(Self.formatInt(c.pixelsSkippedAlreadyOwned))")

        if let hotspot = Self.hottestPhase(t) {
            lines.append("────────────────────")
            lines.append(
                "Hottest Coverage phase: \(hotspot.name)"
                    + " · \(Self.formatMs(hotspot.milliseconds)) ms"
                    + " (\(Self.percentLabel(hotspot.milliseconds, of: total)))"
            )
        }
        lines.append("=== End Coverage Internal Profile ===")
        return lines.joined(separator: "\n")
    }

    private static func hottestPhase(
        _ t: CoverageInternalTimings
    ) -> (name: String, milliseconds: Double)? {
        let candidates: [(String, Double)] = [
            ("RGB Extraction", t.rgbExtractionMilliseconds),
            ("Colour Key Generation", t.colourKeyGenerationMilliseconds),
            ("Ownership Seeding", t.ownershipSeedingMilliseconds),
            ("Initial Frontier Construction", t.initialFrontierMilliseconds),
            ("Frontier Sorting", t.frontierSortingMilliseconds),
            ("Pop Next Item", t.popNextItemMilliseconds),
            ("bestAssignment() (frontier loop)", t.frontierBestAssignmentMilliseconds),
            ("Neighbour Enqueue", t.neighbourEnqueueMilliseconds),
            ("Loop Overhead", t.loopOverheadMilliseconds),
            ("Relaxed Expansion", t.relaxedExpansionMilliseconds),
            ("Remaining Scan", t.remainingScanMilliseconds),
            ("Nearest Owned BFS", t.nearestOwnedBFSMilliseconds),
            ("Region Rebuild", t.regionRebuildMilliseconds),
            ("Diagnostics", t.diagnosticsMilliseconds),
        ]
        return candidates.max(by: { $0.1 < $1.1 }).map { ($0.0, $0.1) }
    }

    private static func phase(_ name: String, _ ms: Double, _ total: Double) -> String {
        row(name, formatMs(ms), percentLabel(ms, of: total))
    }

    private static func percentLabel(_ ms: Double, of total: Double) -> String {
        guard total > 0 else { return "0.0%" }
        return String(format: "%.1f%%", (ms / total) * 100)
    }

    private static func formatMs(_ value: Double) -> String {
        if value >= 1_000 {
            return String(format: "%.0f", value)
        }
        if value >= 10 {
            return String(format: "%.1f", value)
        }
        return String(format: "%.2f", value)
    }

    private static func formatInt(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private static func row(_ name: String, _ ms: String, _ percent: String) -> String {
        let nameColumn = pad(name, width: 34, alignment: .left)
        let msColumn = pad(ms, width: 12, alignment: .right)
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
}

/// Mutable accumulator used only inside Coverage (not part of the public result model).
nonisolated struct CoverageProfileAccumulator: Sendable {
    var timings = CoverageInternalTimings()
    var counters = CoverageInternalCounters()

    mutating func add(_ seconds: TimeInterval, to keyPath: WritableKeyPath<CoverageInternalTimings, Double>) {
        timings[keyPath: keyPath] += seconds.milliseconds
    }

    func snapshot() -> CoverageInternalProfile {
        CoverageInternalProfile(timings: timings, counters: counters)
    }
}
