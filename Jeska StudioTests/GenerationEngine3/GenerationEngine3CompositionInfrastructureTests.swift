//
//  GenerationEngine3CompositionInfrastructureTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 composition & dependency infrastructure.
//  No generation behaviour is exercised.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CompositionInfrastructureTests: XCTestCase {
    private enum StubImportSubsystem: GenerationEngine3Subsystem {
        static let domain: GenerationEngine3Domain = .import
    }

    private func makeContainer(
        configurationID: String = "config-1",
        postureID: String = "engine3-posture-1"
    ) -> GenerationEngine3DependencyContainer {
        GenerationEngine3DependencyContainer(
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configurationID)
            ),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity(postureID)
        )
    }

    private func makeCompleteRegistry(
        identityPrefix: String = "stub"
    ) throws -> GenerationEngine3SubsystemRegistry {
        var registry = GenerationEngine3SubsystemRegistry()
        for domain in GenerationEngine3DomainProgression.primary {
            try registry.register(
                GenerationEngine3SubsystemRegistration(
                    domain: domain,
                    implementationIdentity: "\(identityPrefix)-\(domain.rawValue)"
                )
            )
        }
        return registry
    }

    func testDependencyContainerConstructionIsExplicit() {
        let container = makeContainer(configurationID: "cfg-a", postureID: "posture-a")

        XCTAssertEqual(container.configuration.identity, GenerationEngine3ConfigurationIdentity("cfg-a"))
        XCTAssertEqual(container.enginePostureIdentity, GenerationEngine3EnginePostureIdentity("posture-a"))
    }

    func testRegistryOwnershipRegisterAndQuery() throws {
        var registry = GenerationEngine3SubsystemRegistry()

        try registry.register(StubImportSubsystem.self, implementationIdentity: "import-stub")

        XCTAssertTrue(registry.contains(.import))
        XCTAssertEqual(registry.count, 1)
        XCTAssertEqual(
            registry.registration(for: .import)?.implementationIdentity,
            "import-stub"
        )
        XCTAssertEqual(StubImportSubsystem.domain, .import)
    }

    func testRegistryRejectsDuplicateDomainOwnership() throws {
        var registry = GenerationEngine3SubsystemRegistry()
        try registry.register(StubImportSubsystem.self)

        XCTAssertThrowsError(
            try registry.register(
                GenerationEngine3SubsystemRegistration(
                    domain: .import,
                    implementationIdentity: "second-import"
                )
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .ownershipViolation)
            XCTAssertEqual(contractError?.domain, .import)
            XCTAssertEqual(registry.count, 1)
        }
    }

    func testDeterministicCompositionFromSameInputs() throws {
        let container = makeContainer()
        let registry = try makeCompleteRegistry(identityPrefix: "impl")

        let first = try GenerationEngine3Composition.assemble(
            container: container,
            registry: registry
        )
        let second = try GenerationEngine3Composition.assemble(
            container: container,
            registry: registry
        )

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.orderedDomains, GenerationEngine3DomainProgression.primary)
        XCTAssertEqual(
            first.orderedRegistrations.map(\.implementationIdentity),
            GenerationEngine3DomainProgression.primary.map { "impl-\($0.rawValue)" }
        )
        XCTAssertEqual(
            first.registration(for: .sceneUnderstanding)?.implementationIdentity,
            "impl-sceneUnderstanding"
        )
    }

    func testCompositionFailsWhenRequiredDependencyMissing() throws {
        var registry = GenerationEngine3SubsystemRegistry()
        // Register every primary domain except publication.
        for domain in GenerationEngine3DomainProgression.primary where domain != .publication {
            try registry.register(
                GenerationEngine3SubsystemRegistration(
                    domain: domain,
                    implementationIdentity: "stub-\(domain.rawValue)"
                )
            )
        }

        XCTAssertThrowsError(
            try GenerationEngine3Composition.assemble(
                container: makeContainer(),
                registry: registry
            )
        ) { error in
            let contractError = error as? GenerationEngine3ContractError
            XCTAssertEqual(contractError?.kind, .contractUnmet)
            XCTAssertEqual(contractError?.domain, .publication)
        }
    }

    func testCompositionUsesProvidedProgressionOnly() throws {
        var registry = GenerationEngine3SubsystemRegistry()
        try registry.register(
            GenerationEngine3SubsystemRegistration(
                domain: .import,
                implementationIdentity: "import-only"
            )
        )

        let composition = try GenerationEngine3Composition.assemble(
            container: makeContainer(),
            registry: registry,
            domainProgression: [.import]
        )

        XCTAssertEqual(composition.domainProgression, [.import])
        XCTAssertEqual(composition.orderedRegistrations.count, 1)
        XCTAssertEqual(composition.orderedDomains, [.import])
    }
}
