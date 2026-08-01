//
//  GenerationEngine3SubsystemRegistry.swift
//  Jeska Studio
//
//  Generation Engine 3 — explicit subsystem ownership registry for composition.
//

import Foundation

/// Maps architectural domains to exactly one subsystem registration.
///
/// This is an ownership registry for composition, not a service locator.
/// It does not resolve arbitrary types, retain global state, or run subsystems.
nonisolated struct GenerationEngine3SubsystemRegistry: Sendable, Hashable {
    private var storage: [GenerationEngine3Domain: GenerationEngine3SubsystemRegistration]

    init() {
        self.storage = [:]
    }

    /// Currently registered domains.
    var registeredDomains: Set<GenerationEngine3Domain> {
        Set(storage.keys)
    }

    /// Number of registrations.
    var count: Int { storage.count }

    /// Whether a domain has a registration.
    func contains(_ domain: GenerationEngine3Domain) -> Bool {
        storage[domain] != nil
    }

    /// Registration for a domain, if present.
    func registration(for domain: GenerationEngine3Domain) -> GenerationEngine3SubsystemRegistration? {
        storage[domain]
    }

    /// Registers one domain-owned subsystem binding.
    ///
    /// Fails closed if the domain is already registered.
    mutating func register(_ registration: GenerationEngine3SubsystemRegistration) throws {
        if storage[registration.domain] != nil {
            throw GenerationEngine3ContractError(
                domain: registration.domain,
                kind: .ownershipViolation,
                detail: "Subsystem domain is already registered for composition."
            )
        }
        storage[registration.domain] = registration
    }

    /// Registers a subsystem type by its declared domain ownership.
    mutating func register<S: GenerationEngine3Subsystem>(
        _ subsystemType: S.Type,
        implementationIdentity: String = String(describing: S.self)
    ) throws {
        try register(
            GenerationEngine3SubsystemRegistration(
                domain: S.domain,
                implementationIdentity: implementationIdentity
            )
        )
    }

    /// Returns registrations in the given architectural progression order.
    ///
    /// Fails closed if any required progression domain is missing.
    func registrations(
        inOrderOf progression: [GenerationEngine3Domain]
    ) throws -> [GenerationEngine3SubsystemRegistration] {
        try progression.map { domain in
            guard let registration = storage[domain] else {
                throw GenerationEngine3ContractError(
                    domain: domain,
                    kind: .contractUnmet,
                    detail: "Required subsystem domain is not registered for composition."
                )
            }
            return registration
        }
    }
}
