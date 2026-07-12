//
//  PaintabilitySegmentationPipeline.swift
//  Huely Studio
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
nonisolated struct PaintabilitySegmentationPassExecution: Sendable, Equatable {
    let stage: PaintabilitySegmentationStage
    let displayName: String
    let executed: Bool
    let seconds: TimeInterval

    init(
        stage: PaintabilitySegmentationStage,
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

/// Diagnostics for a complete Phase 5 paintability segmentation pipeline run.
nonisolated struct PaintabilitySegmentationPipelineReport: Sendable, Equatable {
    let executions: [PaintabilitySegmentationPassExecution]
    let totalSeconds: TimeInterval

    static let empty = PaintabilitySegmentationPipelineReport(
        executions: PaintabilitySegmentationStage.allCases.map { stage in
            PaintabilitySegmentationPassExecution(
                stage: stage,
                displayName: stage.description,
                executed: false,
                seconds: 0
            )
        },
        totalSeconds: 0
    )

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
            seconds: 0
        )
    }
}

/// Phase 5 — owns paintability-aware segmentation pass execution order.
///
/// Runs Texture Simplification → Paintability Grouping → Silhouette Protection
/// exactly once each. Phase 5.0 keeps every pass as an identity transform;
/// region-graph generation remains outside this pipeline.
nonisolated enum PaintabilitySegmentationPipeline {
    /// Executes every segmentation pass once in deterministic order.
    static func run(state: PaintabilitySegmentationState) throws -> PaintabilitySegmentationState {
        #if DEBUG
        print("[Import] Segmentation Pipeline started")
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

        for (stage, pass) in passes {
            let measured = try PipelineProfiler.measure {
                try pass.process(current)
            }
            current = measured.value
            executions.append(
                PaintabilitySegmentationPassExecution(
                    stage: stage,
                    displayName: pass.displayName,
                    executed: true,
                    seconds: measured.seconds
                )
            )
        }

        let totalSeconds = executions.reduce(0.0) { $0 + $1.seconds }
        current.report = PaintabilitySegmentationPipelineReport(
            executions: executions,
            totalSeconds: totalSeconds
        )
        return current
    }
}
