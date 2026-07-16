//
//  PaintabilitySegmentationPipeline.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Shared interface for Phase 5 paintability-aware segmentation stages.
///
/// Passes are deterministic: each consumes pipeline state and returns an
/// updated state. Phase 5.0 identity passes leave labelling unchanged.
nonisolated protocol PaintabilitySegmentationPass: Sendable {
    /// Human-readable stage name for diagnostics.
    var displayName: String { get }

    /// Processes working segmentation pipeline state.
    func process(_ state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState
}

/// Deterministic execution order for paintability segmentation stages.
nonisolated enum PaintabilitySegmentationStage: Int, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case textureSimplification = 0
    case paintabilityGrouping = 1
    case silhouetteProtection = 2

    var description: String {
        switch self {
        case .textureSimplification:
            "Texture Simplification"
        case .paintabilityGrouping:
            "Paintability Grouping"
        case .silhouetteProtection:
            "Silhouette Protection"
        }
    }
}

/// Timing and execution record for one segmentation pipeline pass.
///
/// Phase 5.2.1 — `regionsEntering` / `regionsLeaving` are observational
/// regression-funnel counters only. They do not affect pass behaviour.
nonisolated struct PaintabilitySegmentationPassExecution: Sendable, Equatable {
    let stage: PaintabilitySegmentationStage
    let displayName: String
    let executed: Bool
    let seconds: TimeInterval
    /// Region count immediately before the pass ran.
    let regionsEntering: Int
    /// Region count immediately after the pass returned.
    let regionsLeaving: Int
    /// Candidates identified by the pass (0 for identity / non-merge stages).
    let candidatesFound: Int
    /// Candidates that selected a merge target (attempted).
    let mergesAttempted: Int
    /// Merges actually applied by `RegionMergeEngine`.
    let mergesAccepted: Int

    /// Percentage region reduction for this pass: `(enter - leave) / enter * 100`.
    var percentageReduction: Double {
        guard regionsEntering > 0 else { return 0 }
        return Double(regionsEntering - regionsLeaving) / Double(regionsEntering) * 100.0
    }

    init(
        stage: PaintabilitySegmentationStage,
        displayName: String,
        executed: Bool,
        seconds: TimeInterval,
        regionsEntering: Int = 0,
        regionsLeaving: Int = 0,
        candidatesFound: Int = 0,
        mergesAttempted: Int = 0,
        mergesAccepted: Int = 0
    ) {
        self.stage = stage
        self.displayName = displayName
        self.executed = executed
        self.seconds = seconds
        self.regionsEntering = regionsEntering
        self.regionsLeaving = regionsLeaving
        self.candidatesFound = candidatesFound
        self.mergesAttempted = mergesAttempted
        self.mergesAccepted = mergesAccepted
    }
}

/// Diagnostics for a complete Phase 5 paintability segmentation pipeline run.
nonisolated struct PaintabilitySegmentationPipelineReport: Sendable, Equatable {
    let executions: [PaintabilitySegmentationPassExecution]
    let totalSeconds: TimeInterval
    /// Phase 5.1 texture-simplification metrics (empty when no removals / not run).
    let textureSimplificationReport: TextureSimplificationReport
    /// Phase 5.2 paintability-grouping metrics (empty when no groups / not run).
    let paintabilityGroupingReport: PaintabilityGroupingReport

    static let empty = PaintabilitySegmentationPipelineReport(
        executions: PaintabilitySegmentationStage.allCases.map { stage in
            PaintabilitySegmentationPassExecution(
                stage: stage,
                displayName: stage.description,
                executed: false,
                seconds: 0,
                regionsEntering: 0,
                regionsLeaving: 0,
                candidatesFound: 0,
                mergesAttempted: 0,
                mergesAccepted: 0
            )
        },
        totalSeconds: 0,
        textureSimplificationReport: .empty,
        paintabilityGroupingReport: .empty
    )

    /// Observational Phase 5.2.1 funnel summary (no behavioural effect).
    var regressionFunnelSummary: String {
        var lines = ["=== Segmentation Pipeline Stage Funnel (observational) ==="]
        for execution in executions {
            lines.append(
                "\(execution.displayName): "
                    + "\(execution.regionsEntering) → \(execution.regionsLeaving) "
                    + "(\(String(format: "%+.1f", -execution.percentageReduction))% regions) · "
                    + "candidates=\(execution.candidatesFound) "
                    + "attempted=\(execution.mergesAttempted) "
                    + "accepted=\(execution.mergesAccepted) · "
                    + String(format: "%.3fs", execution.seconds)
            )
        }
        lines.append(String(format: "Pipeline total: %.3fs", totalSeconds))
        return lines.joined(separator: "\n")
    }

    var textureSimplification: PaintabilitySegmentationPassExecution {
        execution(for: .textureSimplification)
    }

    var paintabilityGrouping: PaintabilitySegmentationPassExecution {
        execution(for: .paintabilityGrouping)
    }

    var silhouetteProtection: PaintabilitySegmentationPassExecution {
        execution(for: .silhouetteProtection)
    }

    /// Sum of recorded pass durations (should match `totalSeconds`).
    var sumOfPassSeconds: TimeInterval {
        executions.reduce(0) { $0 + $1.seconds }
    }

    func execution(for stage: PaintabilitySegmentationStage) -> PaintabilitySegmentationPassExecution {
        if let match = executions.first(where: { $0.stage == stage }) {
            return match
        }
        return PaintabilitySegmentationPassExecution(
            stage: stage,
            displayName: stage.description,
            executed: false,
            seconds: 0,
            regionsEntering: 0,
            regionsLeaving: 0,
            candidatesFound: 0,
            mergesAttempted: 0,
            mergesAccepted: 0
        )
    }

    func replacingTextureSimplification(
        _ textureSimplificationReport: TextureSimplificationReport
    ) -> PaintabilitySegmentationPipelineReport {
        PaintabilitySegmentationPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            textureSimplificationReport: textureSimplificationReport,
            paintabilityGroupingReport: paintabilityGroupingReport
        )
    }

    func replacingPaintabilityGrouping(
        _ paintabilityGroupingReport: PaintabilityGroupingReport
    ) -> PaintabilitySegmentationPipelineReport {
        PaintabilitySegmentationPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            textureSimplificationReport: textureSimplificationReport,
            paintabilityGroupingReport: paintabilityGroupingReport
        )
    }
}

/// Phase 5 — owns paintability-aware segmentation pass execution order.
///
/// Runs Texture Simplification → Paintability Grouping → Silhouette Protection
/// exactly once each. Phase 5.1–5.2 activate behavioural passes; silhouette
/// protection remains an identity transform until a later phase.
/// Region-graph generation stays outside this pipeline.
nonisolated enum PaintabilitySegmentationPipeline {
    /// Executes every segmentation pass once in deterministic order.
    static func run(state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        #if DEBUG
        print("[Import] Segmentation Pipeline started")
        HangTrace.progress("PaintabilitySegmentationPipeline.run start")
        #endif
        let passes: [(PaintabilitySegmentationStage, any PaintabilitySegmentationPass)] = [
            (.textureSimplification, TextureSimplificationPass()),
            (.paintabilityGrouping, PaintabilityGroupingPass()),
            (.silhouetteProtection, SilhouetteProtectionPass()),
        ]

        var current = state
        current.report = .empty

        var executions: [PaintabilitySegmentationPassExecution] = []
        executions.reserveCapacity(passes.count)
        var textureReport = TextureSimplificationReport.empty
        var groupingReport = PaintabilityGroupingReport.empty

        for (stage, pass) in passes {
            let regionsEntering = current.regionCount
            let measured = try PipelineProfiler.measure {
                try pass.process(current)
            }
            current = measured.value
            let regionsLeaving = current.regionCount

            var candidatesFound = 0
            var mergesAttempted = 0
            var mergesAccepted = 0

            if stage == .textureSimplification {
                let produced = current.report.textureSimplificationReport
                textureReport = TextureSimplificationReport.make(
                    candidatesFound: produced.candidatesFound,
                    records: produced.records,
                    executionSeconds: measured.seconds,
                    mergesAttempted: produced.mergesAttempted
                )
                candidatesFound = textureReport.candidatesFound
                mergesAttempted = textureReport.mergesAttempted
                mergesAccepted = textureReport.candidatesMerged
            }

            if stage == .paintabilityGrouping {
                let produced = current.report.paintabilityGroupingReport
                groupingReport = PaintabilityGroupingReport.make(
                    candidatesFound: produced.candidatesFound,
                    records: produced.records,
                    executionSeconds: measured.seconds,
                    mergesAttempted: produced.mergesAttempted
                )
                candidatesFound = groupingReport.candidatesFound
                mergesAttempted = groupingReport.mergesAttempted
                mergesAccepted = groupingReport.successfulGroups
            }

            executions.append(
                PaintabilitySegmentationPassExecution(
                    stage: stage,
                    displayName: pass.displayName,
                    executed: true,
                    seconds: measured.seconds,
                    regionsEntering: regionsEntering,
                    regionsLeaving: regionsLeaving,
                    candidatesFound: candidatesFound,
                    mergesAttempted: mergesAttempted,
                    mergesAccepted: mergesAccepted
                )
            )
        }

        let totalSeconds = executions.reduce(0.0) { $0 + $1.seconds }
        current.report = PaintabilitySegmentationPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            textureSimplificationReport: textureReport,
            paintabilityGroupingReport: groupingReport
        )
        #if DEBUG
        print(current.report.regressionFunnelSummary)
        HangTrace.progress(
            "Segmentation funnel | "
                + executions.map {
                    "\($0.stage)=\($0.regionsEntering)→\($0.regionsLeaving)"
                        + "/c\($0.candidatesFound)/a\($0.mergesAccepted)"
                }.joined(separator: " · ")
        )
        #endif
        return current
    }
}
