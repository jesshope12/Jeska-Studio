//
//  GenerationEngine3SubsystemRegistration.swift
//  Jeska Studio
//
//  Generation Engine 3 — explicit subsystem ownership registration for composition.
//

import Foundation

/// Declares that a subsystem implementation is bound to one architectural domain.
///
/// Registrations are composition metadata only. They do not construct domain
/// behaviour, resolve services, or execute generation.
nonisolated struct GenerationEngine3SubsystemRegistration: Sendable, Hashable, Codable {
    /// Owned architectural domain for this registration.
    let domain: GenerationEngine3Domain

    /// Stable identity of the bound implementation for deterministic composition.
    let implementationIdentity: String

    init(domain: GenerationEngine3Domain, implementationIdentity: String) {
        self.domain = domain
        self.implementationIdentity = implementationIdentity
    }
}
