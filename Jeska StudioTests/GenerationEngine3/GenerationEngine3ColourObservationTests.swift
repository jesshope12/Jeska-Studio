//
//  GenerationEngine3ColourObservationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Colour Observation.
//  No palette generation, colour reduction, artistic interpretation,
//  Visual Evidence production, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ColourObservationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-colour",
        artworkID: String = "artwork-colour",
        configID: String = "config-colour"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-colour")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-colour-1"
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
                detail: "Test fixture admission failed for Colour Observation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeCollection(
        for run: GenerationEngine3Run,
        passID: String = "pass-colour-1"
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

    // MARK: - Colour observation creation

    func testColourObservationCreation() throws {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let framework = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("colour.distribution.raster.ref"),
            category: .colour,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "colour.distribution:raster:ref"
        )

        let colour = try GenerationEngine3ColourObservation(
            kind: .distribution,
            observation: framework
        )

        XCTAssertEqual(colour.kind, .distribution)
        XCTAssertEqual(colour.observation, framework)
        XCTAssertEqual(colour.confidence, .moderate)
        XCTAssertEqual(colour.context, context)
        XCTAssertEqual(
            GenerationEngine3ColourObservation.owningDomain,
            .sceneUnderstanding
        )
    }

    func testColourObservationRejectsNonColourCategory() {
        let context = GenerationEngine3ObservationContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-1")
        )
        let structural = GenerationEngine3Observation(
            identifier: GenerationEngine3ObservationIdentifier("not-colour"),
            category: .structural,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "structural-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3ColourObservation(kind: .transition, observation: structural)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .sceneUnderstanding)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testColourObservationKindCatalogue() {
        let expected: [GenerationEngine3ColourObservationKind] = [
            .distribution,
            .continuity,
            .transition,
            .neighbourhood,
            .relationship,
            .consistency,
            .variation,
        ]
        XCTAssertEqual(GenerationEngine3ColourObservationKind.allCases, expected)
    }

    // MARK: - Observation recording

    func testColourObserverRecordsObservationsIntoCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-colour-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful colour observation")
        }

        XCTAssertEqual(
            record.colourObservations.count,
            GenerationEngine3ColourObservationKind.allCases.count
        )
        XCTAssertEqual(collection.count, record.colourObservations.count)
        XCTAssertEqual(collection.observations(in: .colour).count, collection.count)
        XCTAssertEqual(record.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(record.runIdentity, run.runIdentity)
        XCTAssertEqual(record.observationPassIdentity, pass)

        // Descriptive only — CAM facets/lifecycle unchanged; no palette facet writes.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
    }

    func testColourObserverRecordsOnlyConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let policy = GenerationEngine3ColourObservationPolicy(
            kinds: [.distribution, .transition]
        )

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            policy: policy,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-colour-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful colour observation")
        }

        XCTAssertEqual(record.colourObservations.map(\.kind), [.distribution, .transition])
        XCTAssertEqual(collection.count, 2)
    }

    // MARK: - Deterministic ordering

    func testColourObservationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-colour-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful colour observation")
        }

        XCTAssertEqual(
            record.colourObservations.map(\.kind),
            GenerationEngine3ColourObservationKind.allCases
        )
        XCTAssertEqual(
            record.colourObservations.map(\.ordinal),
            Array(0..<UInt64(record.colourObservations.count))
        )
        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            record.observations.map(\.identifier)
        )
    }

    // MARK: - Observation context

    func testColourObservationPreservesContext() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-context")
        let expectedContext = collection.context

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-context"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .observed(record) = result else {
            return XCTFail("Expected successful colour observation")
        }

        for colour in record.colourObservations {
            XCTAssertEqual(colour.context, expectedContext)
            XCTAssertTrue(colour.context.isLinked(to: provider.sourceIdentity))
            XCTAssertTrue(colour.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                colour.context.belongs(
                    to: GenerationEngine3ObservationPassIdentity("pass-context")
                )
            )
        }
    }

    func testColourObserverRejectsMismatchedPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run, passID: "pass-a")

        let result = try GenerationEngine3ColourObserver.observe(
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

    func testColourObserverRejectsUnadmittedRun() throws {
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

        let result = try GenerationEngine3ColourObserver.observe(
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

    func testColourObserverRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count
        var collection = try makeCollection(for: run)

        _ = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-colour-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .sceneUnderstanding)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Colour observations recorded"))
        XCTAssertEqual(
            last.metadata.entries["colourCount"],
            String(GenerationEngine3ColourObservationKind.allCases.count)
        )
    }

    // MARK: - Repeatability

    func testColourObservationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var collectionA = try makeCollection(for: runA, passID: "pass-same")

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var collectionB = try makeCollection(for: runB, passID: "pass-same")

        let resultA = try GenerationEngine3ColourObserver.observe(
            provider: providerA,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runA,
            collection: &collectionA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3ColourObserver.observe(
            provider: providerB,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-same"),
            into: &runB,
            collection: &collectionB,
            diagnostics: &diagnosticsB
        )

        let recordA = try XCTUnwrap(resultA.record)
        let recordB = try XCTUnwrap(resultB.record)

        XCTAssertEqual(
            recordA.colourObservations.map(\.kind),
            recordB.colourObservations.map(\.kind)
        )
        XCTAssertEqual(
            recordA.colourObservations.map(\.identifier),
            recordB.colourObservations.map(\.identifier)
        )
        XCTAssertEqual(
            recordA.colourObservations.map(\.descriptor),
            recordB.colourObservations.map(\.descriptor)
        )
        XCTAssertEqual(
            recordA.colourObservations.map(\.confidence),
            recordB.colourObservations.map(\.confidence)
        )
        XCTAssertEqual(
            recordA.colourObservations.map(\.ordinal),
            recordB.colourObservations.map(\.ordinal)
        )
    }

    func testColourObservationPolicyProposalsAreDeterministic() {
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: GenerationEngine3SourceIdentity("rasterImage:fixture"),
            sourceReference: "fixture"
        )
        let policy = GenerationEngine3ColourObservationPolicy.default

        let first = policy.proposals(for: provider)
        let second = policy.proposals(for: provider)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3ColourObservationKind.allCases)
    }

    func testColourObservationFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)
        let pass = GenerationEngine3ObservationPassIdentity("pass-colour-1")

        let first = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isObserved)

        let countAfterFirst = collection.count
        let second = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate colour observation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Codable

    func testColourObservationRecordCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var collection = try makeCollection(for: run)

        let result = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("pass-colour-1"),
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.record)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
