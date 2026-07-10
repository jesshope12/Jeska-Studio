//
//  PipelineProfiler.swift
//  Huely Studio
//
//  Created by Jessica Hope on 10/07/2026.
//

import Foundation

/// Development-only pipeline profiling controls.
///
/// Profiling is kept outside engine code. Flip `isEnabled` to disable the
/// diagnostics panel and stop collecting stage timings without touching engines.
enum PipelineProfiling {
    #if DEBUG
    static var isEnabled = true
    #else
    static var isEnabled = false
    #endif

    /// Allowed |sum(stages) − wall-clock| before a mismatch warning is emitted.
    static let mismatchToleranceSeconds: TimeInterval = 0.5
}

/// Lightweight stopwatch helpers for Stage timing.
///
/// Uses `CFAbsoluteTime` so measurements are unambiguous wall-clock seconds.
/// Stage work is timed *inside* detached tasks so scheduling wait is excluded
/// and sequential stages cannot overlap in the reported numbers.
nonisolated enum PipelineProfiler {
    /// Runs synchronous `work` and returns its result with elapsed seconds.
    static func measure<T>(_ work: () throws -> T) rethrows -> (value: T, seconds: TimeInterval) {
        let startedAt = CFAbsoluteTimeGetCurrent()
        let value = try work()
        return (value, CFAbsoluteTimeGetCurrent() - startedAt)
    }

    /// Runs `work` on a detached task and times only the work itself.
    ///
    /// Timing starts after the worker begins executing, not when the task is
    /// scheduled. This prevents inflated stage times under thread-pool load.
    static func measureDetached<T: Sendable>(
        priority: TaskPriority = .userInitiated,
        _ work: @Sendable @escaping () throws -> T
    ) async throws -> (value: T, seconds: TimeInterval) {
        try await Task.detached(priority: priority) {
            try measure(work)
        }.value
    }

    /// Wall-clock seconds since `startedAt` (`CFAbsoluteTimeGetCurrent` origin).
    static func elapsedSeconds(since startedAt: CFAbsoluteTime) -> TimeInterval {
        CFAbsoluteTimeGetCurrent() - startedAt
    }

    static func now() -> CFAbsoluteTime {
        CFAbsoluteTimeGetCurrent()
    }
}
