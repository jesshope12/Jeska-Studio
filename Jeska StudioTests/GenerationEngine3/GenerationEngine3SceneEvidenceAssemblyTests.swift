//
//  GenerationEngine3SceneEvidenceAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Scene Evidence Assembly.
//  No artistic interpretation, Visual Evidence production, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SceneEvidenceAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-assembly",
        artworkID: String = "artwork-assembly",
        configID: String = "config-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-assembly")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-assembly-1"
    ) throws -> GenerationEngine3RasterSourceProvider {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .admissionRejected,
                detail: "Test fixture admission failed for Scene Evidence Assembly."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-assembly-1"
    ) throws -> GenerationEngine3ObservationCollection {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
        return GenerationEngine3ObservationCollection(context: context)
    }

    private func populateObservationDomains(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        pass: GenerationEngine3ObservationPassIdentity
    ) throws {
        let structural = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(structural.isObserved)

        let colour = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(colour.isObserved)

        let spatial = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(spatial.isObserved)

        let multiScale = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(multiScale.isObserved)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Evidence assembly

    func testSceneEvidenceAssemblyOrganisesObservationCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful scene evidence assembly")
        }

        XCTAssertEqual(assembly.groupCount, 4)
        XCTAssertEqual(
            assembly.categories,
            GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories
        )
        XCTAssertEqual(assembly.observationCount, collection.count)
        XCTAssertEqual(assembly.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
        XCTAssertEqual(assembly.observationPassIdentity, pass)

        // Organisation only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testSceneEvidenceGroupRejectsMismatchedCategory() {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let colour = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("colour.item"),
            category: .colour,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "colour-item"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SceneEvidenceGroup(
                category: .structural,
                observations: [colour]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Observation grouping

    func testSceneEvidenceAssemblyGroupsByCategory() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        for group in assembly.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertEqual(
                group.observations.map(\.category),
                Array(repeating: group.category, count: group.count)
            )
            XCTAssertEqual(
                group.observations,
                collection.observations(in: group.category)
            )
        }
    }

    func testSceneEvidenceAssemblyRespectsConfiguredCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let policy = GenerationEngine3SceneEvidenceAssemblyPolicy(
            includedCategories: [.structural, .scale],
            requiredCategories: [.structural, .scale]
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            policy: policy,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.categories, [.structural, .scale])
        XCTAssertEqual(
            assembly.observationCount,
            collection.observations(in: .structural).count
                + collection.observations(in: .scale).count
        )
    }

    func testSceneEvidenceAssemblerRejectsMissingRequiredCategory() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        // Only structural — colour/spatial/scale absent.
        let structural = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(structural.isObserved)

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing required categories")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("colour") || error.detail.contains("category"))
    }

    // MARK: - Deterministic ordering

    func testSceneEvidenceAssemblyOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(
            assembly.categories,
            GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories
        )

        for group in assembly.groups {
            let expected = collection.observations(in: group.category)
            XCTAssertEqual(group.observations.map(\.identifier), expected.map(\.identifier))
            XCTAssertEqual(group.observations.map(\.ordinal), expected.map(\.ordinal))
        }

        // Flattened order follows group policy order, then within-group ordinals.
        var expectedFlat: [GenerationEngine3Observation] = []
        for category in GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories {
            expectedFlat.append(contentsOf: collection.observations(in: category))
        }
        XCTAssertEqual(
            assembly.orderedObservations.map(\.identifier),
            expectedFlat.map(\.identifier)
        )
    }

    // MARK: - Provenance preservation

    func testSceneEvidenceAssemblyPreservesProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-provenance")
        let pass = GenerationEngine3ObservationPassIdentity("pass-provenance")
        let expectedContext = collection.context

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.context, expectedContext)
        XCTAssertTrue(assembly.context.isLinked(to: provider.sourceIdentity))
        XCTAssertTrue(assembly.context.isOwnedBy(runIdentity: run.runIdentity))
        XCTAssertTrue(assembly.context.belongs(to: pass))
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)

        for observation in assembly.orderedObservations {
            XCTAssertEqual(observation.context, expectedContext)
        }
    }

    func testSceneEvidenceAssemblerRejectsMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")
        let pass = GenerationEngine3ObservationPassIdentity("pass-a")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    func testSceneEvidenceAssemblerRejectsUnadmittedRun() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:orphan"),
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-unadmitted")
        )
        var collection = GenerationEngine3ObservationCollection(context: context)
        _ = try collection.record(
            identifier: GenerationEngine3ObservationIdentifier("structural.orphan"),
            category: .structural,
            confidence: .moderate,
            descriptor: "structural.orphan"
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            policy: GenerationEngine3SceneEvidenceAssemblyPolicy(
                includedCategories: [.structural],
                requiredCategories: [.structural]
            ),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-unadmitted"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for unadmitted run")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
    }

    // MARK: - Diagnostics

    func testSceneEvidenceAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .sceneUnderstanding)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Scene evidence assembled"))
        XCTAssertEqual(
            last.metadata.entries["observationCount"],
            String(assembly.observationCount)
        )
        XCTAssertEqual(
            last.metadata.entries["groupCount"],
            String(assembly.groupCount)
        )
    }

    // MARK: - Repeatability

    func testSceneEvidenceAssemblyIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var collectionA = try makeCollection(for: runA, passID: "pass-same")
        let pass = GenerationEngine3ObservationPassIdentity("pass-same")

        try populateObservationDomains(
            provider: providerA,
            into: &runA,
            collection: &collectionA,
            diagnostics: &diagnosticsA,
            pass: pass
        )

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var collectionB = try makeCollection(for: runB, passID: "pass-same")

        try populateObservationDomains(
            provider: providerB,
            into: &runB,
            collection: &collectionB,
            diagnostics: &diagnosticsB,
            pass: pass
        )

        let resultA = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collectionA,
            observationPassIdentity: pass,
            into: &runA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collectionB,
            observationPassIdentity: pass,
            into: &runB,
            diagnostics: &diagnosticsB
        )

        let assemblyA = try XCTUnwrap(resultA.assembly)
        let assemblyB = try XCTUnwrap(resultB.assembly)

        XCTAssertEqual(assemblyA.categories, assemblyB.categories)
        XCTAssertEqual(
            assemblyA.orderedObservations.map(\.identifier),
            assemblyB.orderedObservations.map(\.identifier)
        )
        XCTAssertEqual(
            assemblyA.orderedObservations.map(\.descriptor),
            assemblyB.orderedObservations.map(\.descriptor)
        )
        XCTAssertEqual(
            assemblyA.orderedObservations.map(\.ordinal),
            assemblyB.orderedObservations.map(\.ordinal)
        )
        XCTAssertEqual(
            assemblyA.groups.map(\.count),
            assemblyB.groups.map(\.count)
        )
    }

    func testSceneEvidenceAssemblyPolicyOrganisationIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let policy = GenerationEngine3SceneEvidenceAssemblyPolicy.default
        let first = try policy.organise(collection: collection)
        let second = try policy.organise(collection: collection)

        XCTAssertEqual(first, second)
        XCTAssertEqual(
            first.map(\.category),
            GenerationEngine3SceneEvidenceAssemblyPolicy.observationDomainCategories
        )
    }

    // MARK: - Codable

    func testSceneEvidenceAssemblyCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-assembly-1")

        try populateObservationDomains(
            provider: provider,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics,
            pass: pass
        )

        let result = try GenerationEngine3SceneEvidenceAssembler.assemble(
            collection: collection,
            observationPassIdentity: pass,
            into: &run,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.assembly)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
