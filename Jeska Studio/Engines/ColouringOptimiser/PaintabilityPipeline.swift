//
//  PaintabilityPipeline.swift
//  Jeska Studio
//
//  Created by Jessica Hope on 12/07/2026.
//

import Foundation

/// Shared interface for Phase 4 paintability pipeline stages.
///
/// Passes are deterministic: each consumes pipeline state and returns an
/// updated state. Identity passes leave geometry unchanged.
nonisolated protocol PaintabilityOptimisationPass: Sendable {
    /// Human-readable stage name for diagnostics.
    var displayName: String { get }

    /// Processes working pipeline state.
    func process(_ state: PaintabilityPipelineState) throws -> PaintabilityPipelineState
}

/// Deterministic execution order for paintability pipeline stages.
nonisolated enum PaintabilityPipelineStage: Int, Sendable, Equatable, CaseIterable, CustomStringConvertible {
    case noiseRemoval = 0
    case shapeRecovery = 1
    case paintability = 2
    case difficultyAdjustment = 3

    var description: String {
        switch self {
        case .noiseRemoval:
            "Noise Removal"
        case .shapeRecovery:
            "Shape Recovery"
        case .paintability:
            "Paintability"
        case .difficultyAdjustment:
            "Difficulty Adjustment"
        }
    }
}

/// Timing and execution record for one paintability pipeline pass.
nonisolated struct PaintabilityPassExecution: Sendable, Equatable {
    let stage: PaintabilityPipelineStage
    let displayName: String
    let executed: Bool
    let seconds: TimeInterval

    init(
        stage: PaintabilityPipelineStage,
        displayName: String,
        executed: Bool,
        seconds: TimeInterval
    ) {
        self.stage = stage
        self.displayName = displayName
        self.executed = executed
        self.seconds = seconds
    }
}

/// Diagnostics for a complete Phase 4 paintability pipeline run.
nonisolated struct PaintabilityPipelineReport: Sendable, Equatable {
    let executions: [PaintabilityPassExecution]
    let totalSeconds: TimeInterval
    /// Phase 4.1 noise-removal metrics (empty when no removals / not run).
    let noiseRemoval: NoiseRemovalReport
    /// Phase 4.2 shape-recovery metrics (empty when no recoveries / not run).
    let shapeRecoveryReport: ShapeRecoveryReport

    static let empty = PaintabilityPipelineReport(
        executions: PaintabilityPipelineStage.allCases.map { stage in
            PaintabilityPassExecution(
                stage: stage,
                displayName: stage.description,
                executed: false,
                seconds: 0
            )
        },
        totalSeconds: 0,
        noiseRemoval: .empty,
        shapeRecoveryReport: .empty
    )

    var noiseRemovalExecution: PaintabilityPassExecution {
        execution(for: .noiseRemoval)
    }

    var shapeRecovery: PaintabilityPassExecution {
        execution(for: .shapeRecovery)
    }

    var paintability: PaintabilityPassExecution {
        execution(for: .paintability)
    }

    var difficultyAdjustment: PaintabilityPassExecution {
        execution(for: .difficultyAdjustment)
    }

    /// Sum of recorded pass durations (should match `totalSeconds`).
    var sumOfPassSeconds: TimeInterval {
        executions.reduce(0) { $0 + $1.seconds }
    }

    func execution(for stage: PaintabilityPipelineStage) -> PaintabilityPassExecution {
        if let match = executions.first(where: { $0.stage == stage }) {
            return match
        }
        return PaintabilityPassExecution(
            stage: stage,
            displayName: stage.description,
            executed: false,
            seconds: 0
        )
    }

    func replacingNoiseRemoval(_ noiseRemoval: NoiseRemovalReport) -> PaintabilityPipelineReport {
        PaintabilityPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            noiseRemoval: noiseRemoval,
            shapeRecoveryReport: shapeRecoveryReport
        )
    }

    func replacingShapeRecovery(_ shapeRecoveryReport: ShapeRecoveryReport) -> PaintabilityPipelineReport {
        PaintabilityPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            noiseRemoval: noiseRemoval,
            shapeRecoveryReport: shapeRecoveryReport
        )
    }
}

/// Phase 4 — owns paintability pass execution order.
///
/// Runs Noise Removal → Shape Recovery → Paintability → Difficulty Adjustment
/// exactly once each. Phase 4.1 activates Noise Removal; Phase 4.2 activates
/// Shape Recovery. Later passes remain identity transforms.
nonisolated enum PaintabilityPipeline {
    /// Executes every paintability pass once in deterministic order.
    static func run(state: PaintabilityPipelineState) throws -> PaintabilityPipelineState {
        #if DEBUG
        print("[Import] Paintability Pipeline started")
        HangTrace.progress("PaintabilityPipeline.run start")
        #endif
        let passes: [(PaintabilityPipelineStage, any PaintabilityOptimisationPass)] = [
            (.noiseRemoval, NoiseRemovalPass()),
            (.shapeRecovery, ShapeRecoveryPass()),
            (.paintability, PaintabilityPass()),
            (.difficultyAdjustment, DifficultyAdjustmentPass()),
        ]

        var current = state
        current.report = current.report.replacingPaintabilityPipeline(.empty)

        var executions: [PaintabilityPassExecution] = []
        executions.reserveCapacity(passes.count)
        var noiseRemovalReport = NoiseRemovalReport.empty
        var shapeRecoveryReport = ShapeRecoveryReport.empty

        for (stage, pass) in passes {
            let measured = try PipelineProfiler.measure {
                try pass.process(current)
            }
            current = measured.value

            if stage == .noiseRemoval {
                // Prefer metrics produced by the pass; stamp measured duration.
                let produced = current.report.paintabilityPipeline.noiseRemoval
                noiseRemovalReport = NoiseRemovalReport.make(
                    candidatesFound: produced.candidatesFound,
                    records: produced.records,
                    executionSeconds: measured.seconds
                )
            }

            if stage == .shapeRecovery {
                let produced = current.report.paintabilityPipeline.shapeRecoveryReport
                shapeRecoveryReport = ShapeRecoveryReport.make(
                    candidatesAnalysed: produced.candidatesAnalysed,
                    records: produced.records,
                    executionSeconds: measured.seconds
                )
            }

            executions.append(
                PaintabilityPassExecution(
                    stage: stage,
                    displayName: pass.displayName,
                    executed: true,
                    seconds: measured.seconds
                )
            )
        }

        let totalSeconds = executions.reduce(0.0) { $0 + $1.seconds }
        let pipelineReport = PaintabilityPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds,
            noiseRemoval: noiseRemovalReport,
            shapeRecoveryReport: shapeRecoveryReport
        )
        current.report = current.report.replacingPaintabilityPipeline(pipelineReport)
        return current
    }
}
