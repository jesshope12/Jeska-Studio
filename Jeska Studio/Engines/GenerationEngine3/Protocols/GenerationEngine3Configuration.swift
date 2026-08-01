//
//  GenerationEngine3Configuration.swift
//  Jeska Studio
//
//  Generation Engine 3 — authoring configuration posture contract.
//

import Foundation

/// Authoring configuration for a Generation Engine 3 run.
///
/// Configuration may vary (difficulty posture, collection rules, style posture).
/// Architecture must not. Determinism keys off configuration identity together
/// with admitted inputs and owned model state.
nonisolated protocol GenerationEngine3Configuration: Sendable, Hashable {
    /// Stable identity of this configuration posture.
    var identity: GenerationEngine3ConfigurationIdentity { get }
}
