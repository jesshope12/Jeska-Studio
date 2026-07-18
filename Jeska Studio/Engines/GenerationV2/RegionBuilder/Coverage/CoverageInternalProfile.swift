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

/// Per-mode frontier expansion statistics (Sprint G4.3b.2 — diagnostics only).
nonisolated struct CoverageExpansionModeStats: Sendable, Equatable {
    var initialFrontierSize: Int = 0
    var maximumFrontierSize: Int = 0
    var frontierIterations: Int = 0
    /// Distinct pixel indices dequeued during the expansion loop.
    var uniquePixelsDequeued: Int = 0
    var pixelsAssigned: Int = 0
    var pixelsRetired: Int = 0
    var pixelsSkippedAlreadyOwned: Int = 0
    var bestAssignmentCalls: Int = 0
    var zeroProgressExits: Int = 0
    var freePixelsBefore: Int = 0
    var freePixelsAfter: Int = 0
    var initialFrontierMilliseconds: Double = 0
    var expansionLoopMilliseconds: Double = 0
    var frontierSortingMilliseconds: Double = 0
    var popNextItemMilliseconds: Double = 0
    var frontierBestAssignmentMilliseconds: Double = 0
    var neighbourEnqueueMilliseconds: Double = 0

    /// `frontierIterations - uniquePixelsDequeued` (0 ⇒ no repeated dequeues).
    var repeatedDequeues: Int {
        max(frontierIterations - uniquePixelsDequeued, 0)
    }

    var totalModeMilliseconds: Double {
        initialFrontierMilliseconds + expansionLoopMilliseconds
    }
}

/// Sprint G4.3b — Coverage internal counters (diagnostics only).
nonisolated struct CoverageInternalCounters: Sendable, Equatable {
    /// Aggregate (normal + relaxed) totals retained for G4.3b.1 compatibility.
    var initialFrontierSize: Int = 0
    var maximumFrontierSize: Int = 0
    var frontierIterations: Int = 0
    var bestAssignmentCalls: Int = 0
    var pixelsAssigned: Int = 0
    var pixelsRetired: Int = 0
    var pixelsSkippedAlreadyOwned: Int = 0

    /// Sprint G4.3b.2 — separate Normal vs Relaxed expansion statistics.
    var normal: CoverageExpansionModeStats = CoverageExpansionModeStats()
    var relaxed: CoverageExpansionModeStats = CoverageExpansionModeStats()
}

/// Combined Coverage internal diagnostics snapshot (Sprint G4.3b).
nonisolated struct CoverageInternalProfile: Sendable, Equatable {
    var timings: CoverageInternalTimings
    var counters: CoverageInternalCounters

    static let zero = CoverageInternalProfile(
        timings: CoverageInternalTimings(),
        counters: CoverageInternalCounters()
    )

    /// Human-readable console dump for Sprint G4.3b / G4.3b.2 diagnostics.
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

        lines.append("")
        lines.append("=== Expansion Mode Comparison (G4.3b.2) ===")
        lines.append(Self.modeComparisonSection(normal: c.normal, relaxed: c.relaxed))
        lines.append("=== End Expansion Mode Comparison ===")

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

    private static func modeComparisonSection(
        normal: CoverageExpansionModeStats,
        relaxed: CoverageExpansionModeStats
    ) -> String {
        var lines: [String] = []
        lines.append(modeStatRow("Metric", "Normal", "Relaxed"))
        lines.append(modeStatRow("─────────────────", "──────────", "──────────"))
        lines.append(modeInt("Initial frontier size", normal.initialFrontierSize, relaxed.initialFrontierSize))
        lines.append(modeInt("Maximum frontier size", normal.maximumFrontierSize, relaxed.maximumFrontierSize))
        lines.append(modeInt("Frontier iterations", normal.frontierIterations, relaxed.frontierIterations))
        lines.append(modeInt("Unique pixels dequeued", normal.uniquePixelsDequeued, relaxed.uniquePixelsDequeued))
        lines.append(modeInt("Repeated dequeues", normal.repeatedDequeues, relaxed.repeatedDequeues))
        lines.append(modeInt("Pixels assigned", normal.pixelsAssigned, relaxed.pixelsAssigned))
        lines.append(modeInt("Pixels retired", normal.pixelsRetired, relaxed.pixelsRetired))
        lines.append(modeInt("Pixels skipped (owned)", normal.pixelsSkippedAlreadyOwned, relaxed.pixelsSkippedAlreadyOwned))
        lines.append(modeInt("bestAssignment() calls", normal.bestAssignmentCalls, relaxed.bestAssignmentCalls))
        lines.append(modeInt("Zero-progress exits", normal.zeroProgressExits, relaxed.zeroProgressExits))
        lines.append(modeInt("Free pixels before", normal.freePixelsBefore, relaxed.freePixelsBefore))
        lines.append(modeInt("Free pixels after", normal.freePixelsAfter, relaxed.freePixelsAfter))
        lines.append(modeMs("Initial frontier ms", normal.initialFrontierMilliseconds, relaxed.initialFrontierMilliseconds))
        lines.append(modeMs("Expansion loop ms", normal.expansionLoopMilliseconds, relaxed.expansionLoopMilliseconds))
        lines.append(modeMs("  Frontier sorting ms", normal.frontierSortingMilliseconds, relaxed.frontierSortingMilliseconds))
        lines.append(modeMs("  Pop next item ms", normal.popNextItemMilliseconds, relaxed.popNextItemMilliseconds))
        lines.append(modeMs("  bestAssignment() ms", normal.frontierBestAssignmentMilliseconds, relaxed.frontierBestAssignmentMilliseconds))
        lines.append(modeMs("  Neighbour enqueue ms", normal.neighbourEnqueueMilliseconds, relaxed.neighbourEnqueueMilliseconds))
        lines.append(modeMs("Mode total ms", normal.totalModeMilliseconds, relaxed.totalModeMilliseconds))

        lines.append("────────────────────")
        lines.append(interpretation(normal: normal, relaxed: relaxed))
        return lines.joined(separator: "\n")
    }

    private static func interpretation(
        normal: CoverageExpansionModeStats,
        relaxed: CoverageExpansionModeStats
    ) -> String {
        var notes: [String] = []

        let normalAssigned = normal.pixelsAssigned
        let relaxedAssigned = relaxed.pixelsAssigned
        if normalAssigned == 0 {
            notes.append("1. Normal Expansion assigned 0 pixels.")
        } else if relaxedAssigned > 0, normalAssigned * 20 < relaxedAssigned {
            notes.append(
                "1. Normal Expansion assigned far fewer pixels than Relaxed"
                    + " (\(formatInt(normalAssigned)) vs \(formatInt(relaxedAssigned)))."
            )
        } else {
            notes.append(
                "1. Normal Expansion assigned \(formatInt(normalAssigned)) pixels"
                    + " (Relaxed \(formatInt(relaxedAssigned)))."
            )
        }

        if normal.pixelsRetired > 0, normal.pixelsAssigned == 0 {
            notes.append(
                "2. Normal Expansion retired \(formatInt(normal.pixelsRetired)) pixels"
                    + " with no successful assignments (aggressive retirement under normal rules)."
            )
        } else if normal.pixelsRetired > normal.pixelsAssigned, normal.pixelsAssigned == 0 {
            notes.append(
                "2. Normal Expansion retired \(formatInt(normal.pixelsRetired)) pixels aggressively."
            )
        } else if normal.zeroProgressExits > 0, normal.pixelsAssigned == 0 {
            notes.append(
                "2. Normal Expansion exited via zero-progress with"
                    + " \(formatInt(normal.pixelsRetired)) retired /"
                    + " \(formatInt(normal.initialFrontierSize)) initial frontier."
            )
        } else {
            notes.append(
                "2. Normal retired \(formatInt(normal.pixelsRetired));"
                    + " Relaxed retired \(formatInt(relaxed.pixelsRetired))."
            )
        }

        let freeBeforeRelaxed = relaxed.freePixelsBefore
        if freeBeforeRelaxed > 0, relaxedAssigned * 2 >= freeBeforeRelaxed {
            notes.append(
                "3. Relaxed Expansion assigned \(formatInt(relaxedAssigned))"
                    + " of \(formatInt(freeBeforeRelaxed)) free pixels"
                    + " (processing most/all remaining coverage work)."
            )
        } else {
            notes.append(
                "3. Relaxed free-before \(formatInt(freeBeforeRelaxed));"
                    + " assigned \(formatInt(relaxedAssigned));"
                    + " free-after \(formatInt(relaxed.freePixelsAfter))."
            )
        }

        if relaxed.repeatedDequeues == 0 {
            notes.append(
                "4. Relaxed Expansion did not repeatedly dequeue pixels"
                    + " (iterations=\(formatInt(relaxed.frontierIterations)),"
                    + " unique=\(formatInt(relaxed.uniquePixelsDequeued)))."
            )
        } else {
            notes.append(
                "4. Relaxed Expansion re-dequeued pixels"
                    + " (\(formatInt(relaxed.repeatedDequeues)) repeated dequeues)."
            )
        }

        if relaxed.frontierSortingMilliseconds > relaxed.expansionLoopMilliseconds * 0.5,
           relaxed.expansionLoopMilliseconds > 0
        {
            notes.append(
                "Note: Relaxed frontier sorting dominates the expansion loop"
                    + " (\(formatMs(relaxed.frontierSortingMilliseconds)) ms)."
            )
        }

        return notes.joined(separator: "\n")
    }

    private static func modeStatRow(_ metric: String, _ normal: String, _ relaxed: String) -> String {
        let m = pad(metric, width: 28, alignment: .left)
        let n = pad(normal, width: 14, alignment: .right)
        let r = pad(relaxed, width: 14, alignment: .right)
        return "\(m) \(n) \(r)"
    }

    private static func modeInt(_ name: String, _ normal: Int, _ relaxed: Int) -> String {
        modeStatRow(name, formatInt(normal), formatInt(relaxed))
    }

    private static func modeMs(_ name: String, _ normal: Double, _ relaxed: Double) -> String {
        modeStatRow(name, formatMs(normal), formatMs(relaxed))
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
