//
//  GenerationEngine3Progress.swift
//  Jeska Studio
//
//  Generation Engine 3 — authoring-run progress contract.
//

import Foundation

/// Progress of a Generation Engine 3 authoring run.
///
/// Reports engine authorship progression for Studio/tooling. This is not
/// Painting Engine completion progress and is not authorship truth.
nonisolated protocol GenerationEngine3Progress: Sendable {
    /// Domain currently reporting progress.
    var domain: GenerationEngine3Domain { get }

    /// Lifecycle stage associated with this progress update.
    var lifecycleStage: GenerationEngine3LifecycleStage { get }

    /// Whether the reported lifecycle stage is complete for this run.
    var isStageComplete: Bool { get }
}

/// Value-type progress snapshot conforming to `GenerationEngine3Progress`.
nonisolated struct GenerationEngine3ProgressSnapshot: GenerationEngine3Progress, Hashable {
    let domain: GenerationEngine3Domain
    let lifecycleStage: GenerationEngine3LifecycleStage
    let isStageComplete: Bool

    init(
        domain: GenerationEngine3Domain,
        lifecycleStage: GenerationEngine3LifecycleStage,
        isStageComplete: Bool
    ) {
        self.domain = domain
        self.lifecycleStage = lifecycleStage
        self.isStageComplete = isStageComplete
    }
}
