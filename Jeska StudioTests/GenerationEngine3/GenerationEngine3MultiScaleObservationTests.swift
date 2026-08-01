//
//  GenerationEngine3MultiScaleObservationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Multi-scale Observation.
//  No artistic interpretation, Visual Evidence production, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3MultiScaleObservationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-multiscale",
        artworkID: String = "artwork-multiscale",
        configID: String = "config-multiscale"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-multiscale")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-multiscale-1"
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
                detail: "Test fixture admission failed for Multi-scale Observation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-multiscale-1"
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

    // MARK: - Multi-scale observation creation

    func testMultiScaleObservationCreation() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let framework = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("scale.localVersusGlobalStructure.raster.ref"),
            category: .scale,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "scale.localVersusGlobalStructure:raster:ref"
        )

        let multiScale = try GenerationEngine3MultiScaleObservation(
            kind: .localVersusGlobalStructure,
            observation: framework
        )

        XCTAssertEqual(multiScale.kind, .localVersusGlobalStructure)
        XCTAssertEqual(multiScale.observation, framework)
        XCTAssertEqual(multiScale.confidence, .moderate)
        XCTAssertEqual(multiScale.context, context)
        XCTAssertEqual(
            GenerationEngine3MultiScaleObservation.owningDomain,
            .sceneUnderstanding
        )
    }

    func testMultiScaleObservationRejectsNonScaleCategory() {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let colour = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("not-scale"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colour-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3MultiScaleObservation(
                kind: .patternRepetition,
                observation: colour
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testMultiScaleObservationKindCatalogue() {
        let expected: [GenerationEngine3MultiScaleObservationKind] = [
            .localVersusGlobalStructure,
            .fineVersusCoarseDetail,
            .crossScaleContinuity,
            .crossScaleDiscontinuity,
            .patternRepetition,
            .largeFormRelationship,
            .smallFeatureRelationship,
            .scaleDependentOrganisation,
        ]
        XCTAssertEqual(GenerationEngine3MultiScaleObservationKind.allCases, expected)
    }

    // MARK: - Observation recording

    func testMultiScaleObserverRecordsObservationsIntoCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-multiscale-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful multi-scale observation")
        }

        XCTAssertEqual(
            record.multiScaleObservations.count,
            GenerationEngine3MultiScaleObservationKind.allCases.count
        )
        XCTAssertEqual(collection.count, record.multiScaleObservations.count)
        XCTAssertEqual(collection.observations(in: .scale).count, collection.count)
        XCTAssertEqual(record.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.observationPassIdentity, pass)

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
    }

    func testMultiScaleObserverRecordsOnlyConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let policy = GenerationEngine3MultiScaleObservationPolicy(
            kinds: [.localVersusGlobalStructure, .patternRepetition]
        )

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            policy: policy,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-multiscale-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful multi-scale observation")
        }

        XCTAssertEqual(
            record.multiScaleObservations.map(\.kind),
            [.localVersusGlobalStructure, .patternRepetition]
        )
        XCTAssertEqual(collection.count, 2)
    }

    // MARK: - Deterministic ordering

    func testMultiScaleObservationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-multiscale-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful multi-scale observation")
        }

        XCTAssertEqual(
            record.multiScaleObservations.map(\.kind),
            GenerationEngine3MultiScaleObservationKind.allCases
        )
        XCTAssertEqual(
            record.multiScaleObservations.map(\.ordinal),
            Array(0..<UInt64(record.multiScaleObservations.count))
        )
        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            record.observations.map(\.identifier)
        )
    }

    // MARK: - Observation context

    func testMultiScaleObservationPreservesContext() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-context")
        let expectedContext = collection.context

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-context"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful multi-scale observation")
        }

        for multiScale in record.multiScaleObservations {
            XCTAssertEqual(multiScale.context, expectedContext)
            XCTAssertTrue(multiScale.context.isLinked(to: provider.sourceIdentity))
            XCTAssertTrue(multiScale.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                multiScale.context.belongs(
                    to: GenerationEngine3ObservationPassIdentity("pass-context")
                )
            )
        }
    }

    func testMultiScaleObserverRejectsMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")

        let result = try GenerationEngine3MultiScaleObserver.observe(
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

    func testMultiScaleObserverRejectsUnadmittedRun() throws {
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

        let result = try GenerationEngine3MultiScaleObserver.observe(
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

    func testMultiScaleObserverRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count
        var collection = try makeCollection(for: run)

        _ = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-multiscale-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .sceneUnderstanding)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Multi-scale observations recorded"))
        XCTAssertEqual(
            last.metadata.entries["multiScaleCount"],
            String(GenerationEngine3MultiScaleObservationKind.allCases.count)
        )
    }

    // MARK: - Repeatability

    func testMultiScaleObservationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var collectionA = try makeCollection(for: runA, passID: "pass-same")

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var collectionB = try makeCollection(for: runB, passID: "pass-same")

        let resultA = try GenerationEngine3MultiScaleObserver.observe(
            provider: providerA,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runA,
            collection: &collectionA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3MultiScaleObserver.observe(
            provider: providerB,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runB,
            collection: &collectionB,
            diagnostics: &diagnosticsB
        )

        let recordA = try XCTUnwrap(resultA.record)
        let recordB = try XCTUnwrap(resultB.record)

        XCTAssertEqual(
            recordA.multiScaleObservations.map(\.kind),
            recordB.multiScaleObservations.map(\.kind)
        )
        XCTAssertEqual(
            recordA.multiScaleObservations.map(\.identifier),
            recordB.multiScaleObservations.map(\.identifier)
        )
        XCTAssertEqual(
            recordA.multiScaleObservations.map(\.descriptor),
            recordB.multiScaleObservations.map(\.descriptor)
        )
        XCTAssertEqual(
            recordA.multiScaleObservations.map(\.confidence),
            recordB.multiScaleObservations.map(\.confidence)
        )
        XCTAssertEqual(
            recordA.multiScaleObservations.map(\.ordinal),
            recordB.multiScaleObservations.map(\.ordinal)
        )
    }

    func testMultiScaleObservationPolicyProposalsAreDeterministic() {
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:fixture"),
            sourceReference: "fixture"
        )
        let policy = GenerationEngine3MultiScaleObservationPolicy.default

        let first = policy.proposals(for: provider)
        let second = policy.proposals(for: provider)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3MultiScaleObservationKind.allCases)
    }

    func testMultiScaleObservationFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-multiscale-1")

        let first = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isObserved)

        let countAfterFirst = collection.count
        let second = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate multi-scale observation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Codable

    func testMultiScaleObservationRecordCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3MultiScaleObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-multiscale-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.record)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
