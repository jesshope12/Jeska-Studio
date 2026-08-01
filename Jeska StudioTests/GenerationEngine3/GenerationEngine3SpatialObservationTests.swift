//
//  GenerationEngine3SpatialObservationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Spatial Observation.
//  No artistic interpretation, Visual Evidence production, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SpatialObservationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-spatial",
        artworkID: String = "artwork-spatial",
        configID: String = "config-spatial"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-spatial")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-spatial-1"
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
                detail: "Test fixture admission failed for Spatial Observation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-spatial-1"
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

    // MARK: - Spatial observation creation

    func testSpatialObservationCreation() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let framework = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("spatial.relativePosition.raster.ref"),
            category: .spatial,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "spatial.relativePosition:raster:ref"
        )

        let spatial = try GenerationEngine3SpatialObservation(
            kind: .relativePosition,
            observation: framework
        )

        XCTAssertEqual(spatial.kind, .relativePosition)
        XCTAssertEqual(spatial.observation, framework)
        XCTAssertEqual(spatial.confidence, .moderate)
        XCTAssertEqual(spatial.context, context)
        XCTAssertEqual(
            GenerationEngine3SpatialObservation.owningDomain,
            .sceneUnderstanding
        )
    }

    func testSpatialObservationRejectsNonSpatialCategory() {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let colour = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("not-spatial"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colour-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SpatialObservation(kind: .alignment, observation: colour)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSpatialObservationKindCatalogue() {
        let expected: [GenerationEngine3SpatialObservationKind] = [
            .relativePosition,
            .distance,
            .orientation,
            .alignment,
            .distribution,
            .density,
            .neighbourhood,
            .continuity,
            .separation,
        ]
        XCTAssertEqual(GenerationEngine3SpatialObservationKind.allCases, expected)
    }

    // MARK: - Observation recording

    func testSpatialObserverRecordsObservationsIntoCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-spatial-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful spatial observation")
        }

        XCTAssertEqual(
            record.spatialObservations.count,
            GenerationEngine3SpatialObservationKind.allCases.count
        )
        XCTAssertEqual(collection.count, record.spatialObservations.count)
        XCTAssertEqual(collection.observations(in: .spatial).count, collection.count)
        XCTAssertEqual(record.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.observationPassIdentity, pass)

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testSpatialObserverRecordsOnlyConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let policy = GenerationEngine3SpatialObservationPolicy(
            kinds: [.relativePosition, .separation]
        )

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            policy: policy,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-spatial-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful spatial observation")
        }

        XCTAssertEqual(record.spatialObservations.map(\.kind), [.relativePosition, .separation])
        XCTAssertEqual(collection.count, 2)
    }

    // MARK: - Deterministic ordering

    func testSpatialObservationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-spatial-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful spatial observation")
        }

        XCTAssertEqual(
            record.spatialObservations.map(\.kind),
            GenerationEngine3SpatialObservationKind.allCases
        )
        XCTAssertEqual(
            record.spatialObservations.map(\.ordinal),
            Array(0..<UInt64(record.spatialObservations.count))
        )
        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            record.observations.map(\.identifier)
        )
    }

    // MARK: - Observation context

    func testSpatialObservationPreservesContext() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-context")
        let expectedContext = collection.context

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-context"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful spatial observation")
        }

        for spatial in record.spatialObservations {
            XCTAssertEqual(spatial.context, expectedContext)
            XCTAssertTrue(spatial.context.isLinked(to: provider.sourceIdentity))
            XCTAssertTrue(spatial.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                spatial.context.belongs(
                    to: GenerationEngine3ObservationPassIdentity("pass-context")
                )
            )
        }
    }

    func testSpatialObserverRejectsMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")

        let result = try GenerationEngine3SpatialObserver.observe(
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

    func testSpatialObserverRejectsUnadmittedRun() throws {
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

        let result = try GenerationEngine3SpatialObserver.observe(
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

    func testSpatialObserverRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count
        var collection = try makeCollection(for: run)

        _ = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-spatial-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .sceneUnderstanding)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Spatial observations recorded"))
        XCTAssertEqual(
            last.metadata.entries["spatialCount"],
            String(GenerationEngine3SpatialObservationKind.allCases.count)
        )
    }

    // MARK: - Repeatability

    func testSpatialObservationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var collectionA = try makeCollection(for: runA, passID: "pass-same")

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var collectionB = try makeCollection(for: runB, passID: "pass-same")

        let resultA = try GenerationEngine3SpatialObserver.observe(
            provider: providerA,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runA,
            collection: &collectionA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3SpatialObserver.observe(
            provider: providerB,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runB,
            collection: &collectionB,
            diagnostics: &diagnosticsB
        )

        let recordA = try XCTUnwrap(resultA.record)
        let recordB = try XCTUnwrap(resultB.record)

        XCTAssertEqual(
            recordA.spatialObservations.map(\.kind),
            recordB.spatialObservations.map(\.kind)
        )
        XCTAssertEqual(
            recordA.spatialObservations.map(\.identifier),
            recordB.spatialObservations.map(\.identifier)
        )
        XCTAssertEqual(
            recordA.spatialObservations.map(\.descriptor),
            recordB.spatialObservations.map(\.descriptor)
        )
        XCTAssertEqual(
            recordA.spatialObservations.map(\.confidence),
            recordB.spatialObservations.map(\.confidence)
        )
        XCTAssertEqual(
            recordA.spatialObservations.map(\.ordinal),
            recordB.spatialObservations.map(\.ordinal)
        )
    }

    func testSpatialObservationPolicyProposalsAreDeterministic() {
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:fixture"),
            sourceReference: "fixture"
        )
        let policy = GenerationEngine3SpatialObservationPolicy.default

        let first = policy.proposals(for: provider)
        let second = policy.proposals(for: provider)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3SpatialObservationKind.allCases)
    }

    func testSpatialObservationFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-spatial-1")

        let first = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isObserved)

        let countAfterFirst = collection.count
        let second = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate spatial observation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Codable

    func testSpatialObservationRecordCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-spatial-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.record)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
