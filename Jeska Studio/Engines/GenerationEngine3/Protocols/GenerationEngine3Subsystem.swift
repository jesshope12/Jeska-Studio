//
//  GenerationEngine3Subsystem.swift
//  Jeska Studio
//
//  Generation Engine 3 — subsystem ownership contract.
//

import Foundation

/// Contract for an independent Generation Engine 3 subsystem domain.
///
/// Subsystems own one responsibility, write owned facets only, remain
/// deterministic for the same inputs and configuration, and fail closed when
/// their contract cannot be met. No processing API is defined here — behaviour
/// belongs to later domain implementation sprints.
nonisolated protocol GenerationEngine3Subsystem: Sendable {
    /// Domain / ownership identity of this subsystem.
    static var domain: GenerationEngine3Domain { get }
}
