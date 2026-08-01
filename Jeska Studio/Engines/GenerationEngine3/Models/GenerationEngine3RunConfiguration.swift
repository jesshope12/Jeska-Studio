//
//  GenerationEngine3RunConfiguration.swift
//  Jeska Studio
//
//  Generation Engine 3 — concrete configuration posture for a Generation Run.
//

import Foundation

/// Authoring/admission configuration posture bound to one Generation Run.
///
/// Carries only stable configuration identity. Domain-specific posture details
/// belong to later configuration work and must not appear here as generation logic.
nonisolated struct GenerationEngine3RunConfiguration: GenerationEngine3Configuration, Sendable, Hashable {
    let identity: GenerationEngine3ConfigurationIdentity

    init(identity: GenerationEngine3ConfigurationIdentity) {
        self.identity = identity
    }
}
