//
//  GenerationEngine3Stage.swift
//  Jeska Studio
//
//  Generation Engine 3 — lifecycle stage ownership contract.
//

import Foundation

/// Contract linking a lifecycle stage to its owning domain.
///
/// Completing a stage means the owning domain has written a coherent facet into
/// the Canonical Artwork Model. This protocol defines ownership only.
nonisolated protocol GenerationEngine3Stage: Sendable {
    /// Lifecycle stage this contract represents.
    static var lifecycleStage: GenerationEngine3LifecycleStage { get }

    /// Domain responsible for completing this stage.
    static var owningDomain: GenerationEngine3Domain { get }
}
