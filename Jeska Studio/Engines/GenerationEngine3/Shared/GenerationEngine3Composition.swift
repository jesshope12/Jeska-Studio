//
//  GenerationEngine3Composition.swift
//  Jeska Studio
//
//  Generation Engine 3 — deterministic composition of subsystem ownership.
//

import Foundation

/// Assembled Generation Engine 3 composition.
///
/// Captures explicit dependencies and an ordered, validated subsystem ownership
/// map. Performs no generation, pipeline execution, or domain behaviour.
/// Subsystems do not compose themselves; callers assemble this value.
nonisolated struct GenerationEngine3Composition: Sendable, Hashable {
    /// Constructor-injected composition dependencies.
    let container: GenerationEngine3DependencyContainer

    /// Architectural domain progression used to validate and order registrations.
    let domainProgression: [GenerationEngine3Domain]

    /// Subsystem registrations in deterministic progression order.
    let orderedRegistrations: [GenerationEngine3SubsystemRegistration]

    /// Domains represented by `orderedRegistrations`.
    var orderedDomains: [GenerationEngine3Domain] {
        orderedRegistrations.map(\.domain)
    }

    /// Deterministically assembles a composition from explicit inputs.
    ///
    /// Fails closed when any progression domain lacks a registry binding.
    static func assemble(
        container: GenerationEngine3DependencyContainer,
        registry: GenerationEngine3SubsystemRegistry,
        domainProgression: [GenerationEngine3Domain] = GenerationEngine3DomainProgression.primary
    ) throws -> GenerationEngine3Composition {
        let orderedRegistrations = try registry.registrations(inOrderOf: domainProgression)
        return GenerationEngine3Composition(
            container: container,
            domainProgression: domainProgression,
            orderedRegistrations: orderedRegistrations
        )
    }

    /// Registration bound to a domain in this composition, if present.
    func registration(for domain: GenerationEngine3Domain) -> GenerationEngine3SubsystemRegistration? {
        orderedRegistrations.first { $0.domain == domain }
    }
}
