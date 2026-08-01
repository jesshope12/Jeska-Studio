//
//  GenerationEngine3StructuralObservationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Structural Observation.
//  No colour analysis, artistic interpretation, region generation,
//  Visual Evidence production, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StructuralObservationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-structural",
        artworkID: String = "artwork-structural",
        configID: String = "config-structural"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-structural")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-structural-1"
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
                detail: "Test fixture admission failed for Structural Observation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-structural-1"
    ) throws -> GenerationEngine3ObservationCollection {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
        return GenerationEngine3ObservationCollection(context: context)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Structural observation creation

    func testStructuralObservationCreation() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let framework = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("structural.boundary.raster.ref"),
            category: .structural,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "structural.boundary:raster:ref"
        )

        let structural = try GenerationEngine3StructuralObservation(
            kind: .boundary,
            observation: framework
        )

        XCTAssertEqual(structural.kind, .boundary)
        XCTAssertEqual(structural.observation, framework)
        XCTAssertEqual(structural.confidence, .moderate)
        XCTAssertEqual(structural.context, context)
        XCTAssertEqual(
            GenerationEngine3StructuralObservation.owningDomain,
            .sceneUnderstanding
        )
    }

    func testStructuralObservationRejectsNonStructuralCategory() {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let colour = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("not-structural"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colour-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralObservation(kind: .contour, observation: colour)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralObservationKindCatalogue() {
        let expected: [GenerationEngine3StructuralObservationKind] = [
            .boundary,
            .contour,
            .connectedStructure,
            .shapeContinuity,
            .structuralDiscontinuity,
            .topologicalRelationship,
        ]
        XCTAssertEqual(GenerationEngine3StructuralObservationKind.allCases, expected)
    }

    // MARK: - Observation recording

    func testStructuralObserverRecordsObservationsIntoCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-structural-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful structural observation")
        }

        XCTAssertEqual(
            record.structuralObservations.count,
            GenerationEngine3StructuralObservationKind.allCases.count
        )
        XCTAssertEqual(collection.count, record.structuralObservations.count)
        XCTAssertTrue(collection.observations(in: .structural).count == collection.count)
        XCTAssertEqual(record.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.observationPassIdentity, pass)

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testStructuralObserverRecordsOnlyConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let policy = GenerationEngine3StructuralObservationPolicy(
            kinds: [.boundary, .connectedStructure]
        )

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            policy: policy,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-structural-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful structural observation")
        }

        XCTAssertEqual(record.structuralObservations.map(\.kind), [.boundary, .connectedStructure])
        XCTAssertEqual(collection.count, 2)
    }

    // MARK: - Deterministic observation ordering

    func testStructuralObservationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-structural-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful structural observation")
        }

        XCTAssertEqual(
            record.structuralObservations.map(\.kind),
            GenerationEngine3StructuralObservationKind.allCases
        )
        XCTAssertEqual(
            record.structuralObservations.map(\.ordinal),
            Array(0..<UInt64(record.structuralObservations.count))
        )
        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            record.observations.map(\.identifier)
        )
    }

    // MARK: - Observation context

    func testStructuralObservationPreservesContext() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-context")
        let expectedContext = collection.context

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-context"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful structural observation")
        }

        for structural in record.structuralObservations {
            XCTAssertEqual(structural.context, expectedContext)
            XCTAssertTrue(structural.context.isLinked(to: provider.sourceIdentity))
            XCTAssertTrue(structural.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                structural.context.belongs(
                    to: GenerationEngine3ObservationPassIdentity("pass-context")
                )
            )
        }
    }

    func testStructuralObserverRejectsMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-b"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    func testStructuralObserverRejectsUnadmittedRun() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:orphan"),
            sourceReference: "orphan"
        )
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: provider.sourceIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-unadmitted")
        )
        var collection = GenerationEngine3ObservationCollection(context: context)

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-unadmitted"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for unadmitted run")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(collection.isEmpty)
    }

    // MARK: - Diagnostics recording

    func testStructuralObserverRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count
        var collection = try makeCollection(for: run)

        _ = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-structural-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .sceneUnderstanding)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Structural observations recorded"))
        XCTAssertEqual(
            last.metadata.entries["structuralCount"],
            String(GenerationEngine3StructuralObservationKind.allCases.count)
        )
    }

    // MARK: - Repeatability

    func testStructuralObservationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var collectionA = try makeCollection(for: runA, passID: "pass-same")

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var collectionB = try makeCollection(for: runB, passID: "pass-same")

        let resultA = try GenerationEngine3StructuralObserver.observe(
            provider: providerA,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runA,
            collection: &collectionA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3StructuralObserver.observe(
            provider: providerB,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runB,
            collection: &collectionB,
            diagnostics: &diagnosticsB
        )

        let recordA = try XCTUnwrap(resultA.record)
        let recordB = try XCTUnwrap(resultB.record)

        XCTAssertEqual(
            recordA.structuralObservations.map(\.kind),
            recordB.structuralObservations.map(\.kind)
        )
        XCTAssertEqual(
            recordA.structuralObservations.map(\.identifier),
            recordB.structuralObservations.map(\.identifier)
        )
        XCTAssertEqual(
            recordA.structuralObservations.map(\.descriptor),
            recordB.structuralObservations.map(\.descriptor)
        )
        XCTAssertEqual(
            recordA.structuralObservations.map(\.confidence),
            recordB.structuralObservations.map(\.confidence)
        )
        XCTAssertEqual(
            recordA.structuralObservations.map(\.ordinal),
            recordB.structuralObservations.map(\.ordinal)
        )
    }

    func testStructuralObservationPolicyProposalsAreDeterministic() {
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:fixture"),
            sourceReference: "fixture"
        )
        let policy = GenerationEngine3StructuralObservationPolicy.default

        let first = policy.proposals(for: provider)
        let second = policy.proposals(for: provider)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3StructuralObservationKind.allCases)
    }

    func testStructuralObservationFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-structural-1")

        let first = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isObserved)

        let countAfterFirst = collection.count
        let second = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate structural observation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Codable

    func testStructuralObservationRecordCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-structural-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.record)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
