//
//  GenerationEngine3DependencyContainer.swift
//  Jeska Studio
//
//  Generation Engine 3 — constructor-injected dependencies for composition.
//

import Foundation

/// Explicit dependencies required to assemble Generation Engine 3.
///
/// Values are supplied by constructor injection at composition time.
/// This container does not locate services, hold singletons, or own global state.
nonisolated struct GenerationEngine3DependencyContainer: Sendable, Hashable {
    /// Authoring/admission configuration posture for composed runs.
    let configuration: GenerationEngine3RunConfiguration

    /// Engine / version / posture identity participating in reproducibility.
    let enginePostureIdentity: GenerationEngine3EnginePostureIdentity

    init(
        configuration: GenerationEngine3RunConfiguration,
        enginePostureIdentity: GenerationEngine3EnginePostureIdentity
    ) {
        self.configuration = configuration
        self.enginePostureIdentity = enginePostureIdentity
    }
}
