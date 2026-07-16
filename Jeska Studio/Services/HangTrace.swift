//
//  HangTrace.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// DEBUG-only hang investigation probe.
///
/// Emits BEGIN/END and progress breadcrumbs to stderr (flushed immediately).
/// Tracks the active location so a stall can be attributed to a function/loop.
/// Does not alter pipeline behaviour.
#if DEBUG
nonisolated enum HangTrace {
    /// Stages requested for Phase 5.2 hang investigation (+ Generation v2 Region Builder).
    enum Stage: String, Sendable {
        case quantisation = "Quantisation"
        case connectedComponents = "Connected Components"
        case textureSimplification = "Texture Simplification"
        case paintabilityGrouping = "Paintability Grouping"
        case silhouetteProtection = "Silhouette Protection"
        case regionGraphGeneration = "Region Graph Generation"
        case noiseRemoval = "Noise Removal"
        case shapeRecovery = "Shape Recovery"
        case difficultyAdjustment = "Difficulty Adjustment"
        case numberPlacement = "Number Placement"
        case export = "Export"
        // Generation Engine v2 — Region Builder (G4.5 diagnostics)
        case regionBuilder = "Region Builder"
        case seedSelection = "Seed Selection"
        case regionGrowth = "Region Growth"
        case regionBudget = "Region Budget"
        case coverage = "Coverage"
        case generationV2TailAdapter = "GenerationV2 Tail Adapter"
    }

    private static let lock = NSLock()
    private static var activeStage: String = "none"
    private static var activeLocation: String = "idle"
    private static var stageStartedAt: CFAbsoluteTime = 0
    private static var locationStartedAt: CFAbsoluteTime = 0

    private static var adjacencyBuildCount = 0
    private static var metricsEnrichCount = 0
    private static var regionGraphRebuildCount = 0

    /// Last known stage / location (safe to read from a watchdog).
    static var snapshot: (stage: String, location: String, locationSeconds: TimeInterval) {
        lock.lock()
        defer { lock.unlock() }
        return (
            activeStage,
            activeLocation,
            CFAbsoluteTimeGetCurrent() - locationStartedAt
        )
    }

    static func begin(_ stage: Stage, detail: String = "") {
        lock.lock()
        activeStage = stage.rawValue
        activeLocation = "BEGIN"
        stageStartedAt = CFAbsoluteTimeGetCurrent()
        locationStartedAt = stageStartedAt
        lock.unlock()
        emit("BEGIN \(stage.rawValue)\(detail.isEmpty ? "" : " | \(detail)")")
    }

    static func end(_ stage: Stage, detail: String = "") {
        let elapsed: TimeInterval
        lock.lock()
        elapsed = CFAbsoluteTimeGetCurrent() - stageStartedAt
        activeLocation = "END"
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit(
            "END \(stage.rawValue) | \(String(format: "%.3fs", elapsed))"
                + (detail.isEmpty ? "" : " | \(detail)")
        )
    }

    /// Marks the active function / loop. Use for nested progress.
    static func enter(_ location: String, detail: String = "") {
        lock.lock()
        activeLocation = location
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit("ENTER \(location)\(detail.isEmpty ? "" : " | \(detail)")")
    }

    static func leave(_ location: String, detail: String = "") {
        let elapsed: TimeInterval
        lock.lock()
        elapsed = CFAbsoluteTimeGetCurrent() - locationStartedAt
        if activeLocation == location {
            activeLocation = "after:\(location)"
        }
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit(
            "LEAVE \(location) | \(String(format: "%.3fs", elapsed))"
                + (detail.isEmpty ? "" : " | \(detail)")
        )
    }

    static func progress(_ message: String) {
        emit("PROGRESS \(message)")
    }

    /// Call from long loops. Logs every `interval` iterations and updates location.
    static func loopTick(
        _ loopName: String,
        index: Int,
        total: Int? = nil,
        interval: Int = 500
    ) {
        guard interval > 0, index > 0, index % interval == 0 else {
            if index == 0 || index == 1 {
                lock.lock()
                activeLocation = "\(loopName)[i=\(index)]"
                locationStartedAt = CFAbsoluteTimeGetCurrent()
                lock.unlock()
            }
            return
        }
        lock.lock()
        activeLocation = "\(loopName)[i=\(index)]"
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        if let total {
            emit("PROGRESS \(loopName) | \(index)/\(total)")
        } else {
            emit("PROGRESS \(loopName) | \(index)")
        }
    }

    // MARK: - Rebuild counters (detect repeated graph/metric rebuilds)

    static func noteAdjacencyGraphBuild(caller: String) {
        let count: Int
        lock.lock()
        adjacencyBuildCount += 1
        count = adjacencyBuildCount
        activeLocation = "RegionAdjacencyGraphBuilder.build via \(caller)"
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit("REBUILD adjacency #\(count) | caller=\(caller)")
    }

    static func noteMetricsEnrich(caller: String) {
        let count: Int
        lock.lock()
        metricsEnrichCount += 1
        count = metricsEnrichCount
        activeLocation = "RegionMetricsEnricher.enrich via \(caller)"
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit("REBUILD metrics #\(count) | caller=\(caller)")
    }

    static func noteRegionGraphRebuild(caller: String) {
        let count: Int
        lock.lock()
        regionGraphRebuildCount += 1
        count = regionGraphRebuildCount
        activeLocation = "RegionGraphBuilder.rebuild via \(caller)"
        locationStartedAt = CFAbsoluteTimeGetCurrent()
        lock.unlock()
        emit("REBUILD regionGraph #\(count) | caller=\(caller)")
    }

    static func resetRebuildCounters() {
        lock.lock()
        adjacencyBuildCount = 0
        metricsEnrichCount = 0
        regionGraphRebuildCount = 0
        lock.unlock()
        emit("REBUILD counters reset")
    }

    static func reportRebuildSummary() {
        lock.lock()
        let a = adjacencyBuildCount
        let m = metricsEnrichCount
        let r = regionGraphRebuildCount
        lock.unlock()
        emit("REBUILD summary | adjacency=\(a) metrics=\(m) regionGraph=\(r)")
    }

    // MARK: - Stall watchdog

    /// Starts a background watchdog that reports if the active location does not
    /// change for `stallSeconds`. Does not interrupt work.
    @discardableResult
    static func startWatchdog(stallSeconds: TimeInterval = 15) -> DispatchSourceTimer {
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .utility))
        var lastLocation = ""
        var lastChange = CFAbsoluteTimeGetCurrent()
        timer.schedule(deadline: .now() + stallSeconds, repeating: stallSeconds)
        timer.setEventHandler {
            let snap = snapshot
            let now = CFAbsoluteTimeGetCurrent()
            if snap.location != lastLocation {
                lastLocation = snap.location
                lastChange = now
                return
            }
            let stalledFor = now - lastChange
            if stalledFor >= stallSeconds {
                emit(
                    "STALL DETECTED | stage=\(snap.stage) location=\(snap.location) "
                        + "unchanged_for=\(String(format: "%.1fs", stalledFor)) "
                        + "— if process is terminated here, this is the blocking site"
                )
            }
        }
        timer.resume()
        emit("WATCHDOG started | stall_threshold=\(String(format: "%.0fs", stallSeconds))")
        return timer
    }

    // MARK: - Output

    private static func emit(_ message: String) {
        let timestamp = String(format: "%.3f", CFAbsoluteTimeGetCurrent())
        let line = "[HangTrace \(timestamp)] \(message)\n"
        fputs(line, stderr)
        fflush(stderr)
    }
}
#endif
