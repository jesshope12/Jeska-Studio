//
//  GenerationEngine3SpatialEvidenceAnalysisTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Spatial Evidence Analysis.
//  No Cross-domain evidence analysis, Visual Evidence Assembly,
//  Artistic Interpretation, Artwork Planning, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SpatialEvidenceAnalysisTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-spatial-evidence",
        artworkID: String = "artwork-spatial-evidence",
        configID: String = "config-spatial-evidence"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-spatial-evidence")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-spatial-evidence-1"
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
                detail: "Test fixture admission failed for Spatial Evidence Analysis."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-spatial-evidence-1"
    ) throws -> GenerationEngine3ObservationCollection {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
        return GenerationEngine3ObservationCollection(context: context)
    }

    private func makeEvidenceCollection(
        for run: GenerationEngine3Run,
        observationPassID: String = "obs-pass-spatial-evidence-1",
        evidencePassID: String = "evidence-pass-spatial-1"
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let observationContext = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(observationPassID)
        )
        let evidenceContext = GenerationEngine3VisualEvidenceContext(
            observationContext: observationContext,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID)
        )
        return GenerationEngine3VisualEvidenceCollection(context: evidenceContext)
    }

    private func recordSpatialObservations(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        pass: GenerationEngine3ObservationPassIdentity,
        policy: GenerationEngine3SpatialObservationPolicy = .default
    ) throws {
        let result = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            policy: policy,
            observationPassIdentity: pass,
            into: &run,
            collection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(result.isObserved)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Spatial evidence creation

    func testSpatialEvidenceCreation() throws {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let framework = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("spatialEvidence.relativePositioning.0.spatial.relativePosition:token"),
            category: .spatial,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "spatialEvidence.relativePositioning:spatial.relativePosition:token",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("spatial.relativePosition.raster.ref")
        )

        let spatial = try GenerationEngine3SpatialEvidence(
            kind: .relativePositioning,
            evidence: framework
        )

        XCTAssertEqual(spatial.kind, .relativePositioning)
        XCTAssertEqual(spatial.evidence, framework)
        XCTAssertEqual(spatial.confidence, .moderate)
        XCTAssertEqual(spatial.context, context)
        XCTAssertEqual(
            spatial.sourceObservationIdentifier,
            GenerationEngine3ObservationIdentifier("spatial.relativePosition.raster.ref")
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidence.owningDomain,
            .visualAnalysis
        )
    }

    func testSpatialEvidenceRejectsNonSpatialCategory() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let colour = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("not-spatial"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colour-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SpatialEvidence(kind: .orientation, evidence: colour)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSpatialEvidenceKindCatalogue() {
        let expected: [GenerationEngine3SpatialEvidenceKind] = [
            .relativePositioning,
            .spatialRelationship,
            .orientation,
            .alignment,
            .distribution,
            .density,
            .neighbourhood,
            .continuity,
            .spatialOrganisation,
        ]
        XCTAssertEqual(GenerationEngine3SpatialEvidenceKind.allCases, expected)
    }

    // MARK: - Observation → evidence transformation

    func testSpatialEvidenceAnalyserTransformsObservationsIntoEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful spatial evidence analysis")
        }

        // One mapped evidence item per spatial observation (organisation already
        // mapped from separation — derived organisation is skipped).
        XCTAssertEqual(analysis.count, GenerationEngine3SpatialObservationKind.allCases.count)
        XCTAssertEqual(evidenceCollection.count, analysis.count)
        XCTAssertTrue(evidenceCollection.evidence(in: .spatial).count == evidenceCollection.count)
        XCTAssertEqual(analysis.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(analysis.runIdentity, run.runIdentity)
        XCTAssertEqual(analysis.observationPassIdentity, observationPass)
        XCTAssertEqual(analysis.evidencePassIdentity, evidencePass)

        XCTAssertEqual(
            analysis.kinds,
            [
                .relativePositioning,
                .spatialRelationship,
                .orientation,
                .alignment,
                .distribution,
                .density,
                .neighbourhood,
                .continuity,
                .spatialOrganisation,
            ]
        )

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
    }

    func testSpatialEvidenceAnalyserRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let policy = GenerationEngine3SpatialEvidenceAnalysisPolicy(
            kinds: [.orientation, .density],
            deriveOrganisationEvidence: false
        )

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            policy: policy,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful spatial evidence analysis")
        }

        XCTAssertEqual(analysis.kinds, [.orientation, .density])
        XCTAssertEqual(evidenceCollection.count, 2)
    }

    func testObservationKindToEvidenceKindMapping() {
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .relativePosition),
            .relativePositioning
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .distance),
            .spatialRelationship
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .orientation),
            .orientation
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .alignment),
            .alignment
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .distribution),
            .distribution
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .density),
            .density
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .neighbourhood),
            .neighbourhood
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .continuity),
            .continuity
        )
        XCTAssertEqual(
            GenerationEngine3SpatialEvidenceAnalysisPolicy.evidenceKind(for: .separation),
            .spatialOrganisation
        )
    }

    // MARK: - Lineage preservation

    func testSpatialEvidencePreservesObservationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-lineage")
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-lineage")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage"
        )

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful spatial evidence analysis")
        }

        let spatialObservationIDs = Set(observations.observations(in: .spatial).map(\.identifier))
        for item in analysis.spatialEvidence {
            XCTAssertTrue(
                item.context.preservesObservationLineage(of: observationPass)
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(spatialObservationIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testSpatialEvidenceOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful spatial evidence analysis")
        }

        XCTAssertEqual(
            analysis.spatialEvidence.map(\.ordinal),
            Array(0..<UInt64(analysis.count))
        )
        XCTAssertEqual(
            evidenceCollection.ordered.map(\.identifier),
            analysis.evidence.map(\.identifier)
        )
        XCTAssertEqual(
            evidenceCollection.ordered,
            evidenceCollection.ordered.sorted()
        )
    }

    // MARK: - Diagnostics recording

    func testSpatialEvidenceAnalyserRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        let diagnosticsBefore = run.diagnostics.count
        var evidenceCollection = try makeEvidenceCollection(for: run)

        _ = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .visualAnalysis)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Spatial evidence analysed"))
        XCTAssertEqual(
            last.metadata.entries["spatialEvidenceCount"],
            String(evidenceCollection.count)
        )
    }

    func testSpatialEvidenceAnalyserRejectsMissingSpatialObservations() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty spatial observations")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(evidenceCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .visualAnalysis)
    }

    func testSpatialEvidenceAnalyserRejectsMismatchedEvidencePassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            evidencePassID: "evidence-pass-a"
        )

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-b"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched evidence pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(evidenceCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    func testSpatialEvidenceAnalyserFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1")

        let first = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isAnalysed)

        let countAfterFirst = evidenceCollection.count
        let second = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate spatial evidence analysis")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(evidenceCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testSpatialEvidenceAnalysisIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var observationsA = try makeObservationCollection(for: runA, passID: "obs-pass-same")
        try recordSpatialObservations(
            provider: providerA,
            into: &runA,
            collection: &observationsA,
            diagnostics: &diagnosticsA,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-same")
        )
        var evidenceA = try makeEvidenceCollection(
            for: runA,
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var observationsB = try makeObservationCollection(for: runB, passID: "obs-pass-same")
        try recordSpatialObservations(
            provider: providerB,
            into: &runB,
            collection: &observationsB,
            diagnostics: &diagnosticsB,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-same")
        )
        var evidenceB = try makeEvidenceCollection(
            for: runB,
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )

        let resultA = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observationsA,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runA,
            evidenceCollection: &evidenceA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observationsB,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runB,
            evidenceCollection: &evidenceB,
            diagnostics: &diagnosticsB
        )

        let analysisA = try XCTUnwrap(resultA.analysis)
        let analysisB = try XCTUnwrap(resultB.analysis)

        XCTAssertEqual(analysisA.kinds, analysisB.kinds)
        XCTAssertEqual(
            analysisA.spatialEvidence.map(\.identifier),
            analysisB.spatialEvidence.map(\.identifier)
        )
        XCTAssertEqual(
            analysisA.spatialEvidence.map(\.descriptor),
            analysisB.spatialEvidence.map(\.descriptor)
        )
        XCTAssertEqual(
            analysisA.spatialEvidence.map(\.confidence),
            analysisB.spatialEvidence.map(\.confidence)
        )
        XCTAssertEqual(
            analysisA.spatialEvidence.map(\.ordinal),
            analysisB.spatialEvidence.map(\.ordinal)
        )
        XCTAssertEqual(
            analysisA.spatialEvidence.map(\.sourceObservationIdentifier),
            analysisB.spatialEvidence.map(\.sourceObservationIdentifier)
        )
    }

    func testSpatialEvidencePolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        )

        let policy = GenerationEngine3SpatialEvidenceAnalysisPolicy.default
        let first = try policy.proposals(from: observations)
        let second = try policy.proposals(from: observations)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testSpatialEvidenceAnalysisCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordSpatialObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-spatial-evidence-1")
        )
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-spatial-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.analysis)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
