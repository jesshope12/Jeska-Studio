//
//  GenerationEngine3StructuralEvidenceAnalysisTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Structural Evidence Analysis.
//  No Colour / Spatial / Cross-domain evidence analysis, Artistic
//  Interpretation, Artwork Planning, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StructuralEvidenceAnalysisTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-structural-evidence",
        artworkID: String = "artwork-structural-evidence",
        configID: String = "config-structural-evidence"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-structural-evidence")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-structural-evidence-1"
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
                detail: "Test fixture admission failed for Structural Evidence Analysis."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-structural-evidence-1"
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
        observationPassID: String = "obs-pass-structural-evidence-1",
        evidencePassID: String = "evidence-pass-structural-1"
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

    private func recordStructuralObservations(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        pass: GenerationEngine3ObservationPassIdentity,
        policy: GenerationEngine3StructuralObservationPolicy = .default
    ) throws {
        let result = try GenerationEngine3StructuralObserver.observe(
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

    // MARK: - Structural evidence creation

    func testStructuralEvidenceCreation() throws {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let framework = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("structuralEvidence.boundary.0.structural.boundary:token"),
            category: .structural,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "structuralEvidence.boundary:structural.boundary:token",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("structural.boundary.raster.ref")
        )

        let structural = try GenerationEngine3StructuralEvidence(
            kind: .boundary,
            evidence: framework
        )

        XCTAssertEqual(structural.kind, .boundary)
        XCTAssertEqual(structural.evidence, framework)
        XCTAssertEqual(structural.confidence, .moderate)
        XCTAssertEqual(structural.context, context)
        XCTAssertEqual(
            structural.sourceObservationIdentifier,
            GenerationEngine3ObservationIdentifier("structural.boundary.raster.ref")
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidence.owningDomain,
            .visualAnalysis
        )
    }

    func testStructuralEvidenceRejectsNonStructuralCategory() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let colour = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("not-structural"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colour-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralEvidence(kind: .organisation, evidence: colour)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralEvidenceKindCatalogue() {
        let expected: [GenerationEngine3StructuralEvidenceKind] = [
            .continuity,
            .boundary,
            .organisation,
            .connectedRelationship,
            .consistency,
            .hierarchy,
        ]
        XCTAssertEqual(GenerationEngine3StructuralEvidenceKind.allCases, expected)
    }

    // MARK: - Observation → evidence transformation

    func testStructuralEvidenceAnalyserTransformsObservationsIntoEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful structural evidence analysis")
        }

        // Six mapped observation kinds + one derived consistency evidence.
        XCTAssertEqual(analysis.count, GenerationEngine3StructuralObservationKind.allCases.count + 1)
        XCTAssertEqual(evidenceCollection.count, analysis.count)
        XCTAssertTrue(evidenceCollection.evidence(in: .structural).count == evidenceCollection.count)
        XCTAssertEqual(analysis.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(analysis.runIdentity, run.runIdentity)
        XCTAssertEqual(analysis.observationPassIdentity, observationPass)
        XCTAssertEqual(analysis.evidencePassIdentity, evidencePass)

        XCTAssertEqual(
            analysis.kinds.filter { $0 != .consistency },
            [
                .boundary,
                .organisation,
                .connectedRelationship,
                .continuity,
                .continuity,
                .hierarchy,
            ]
        )
        XCTAssertEqual(analysis.kinds.last, .consistency)

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
    }

    func testStructuralEvidenceAnalyserRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let policy = GenerationEngine3StructuralEvidenceAnalysisPolicy(
            kinds: [.boundary, .connectedRelationship],
            deriveConsistencyEvidence: false
        )

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            policy: policy,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful structural evidence analysis")
        }

        XCTAssertEqual(analysis.kinds, [.boundary, .connectedRelationship])
        XCTAssertEqual(evidenceCollection.count, 2)
    }

    func testObservationKindToEvidenceKindMapping() {
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .boundary),
            .boundary
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .contour),
            .organisation
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .connectedStructure),
            .connectedRelationship
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .shapeContinuity),
            .continuity
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .structuralDiscontinuity),
            .continuity
        )
        XCTAssertEqual(
            GenerationEngine3StructuralEvidenceAnalysisPolicy.evidenceKind(for: .topologicalRelationship),
            .hierarchy
        )
    }

    // MARK: - Lineage preservation

    func testStructuralEvidencePreservesObservationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-lineage")
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-lineage")
        try recordStructuralObservations(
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

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful structural evidence analysis")
        }

        let structuralObservationIDs = Set(observations.observations(in: .structural).map(\.identifier))
        for item in analysis.structuralEvidence {
            XCTAssertTrue(
                item.context.preservesObservationLineage(of: observationPass)
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(structuralObservationIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testStructuralEvidenceOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful structural evidence analysis")
        }

        XCTAssertEqual(
            analysis.structuralEvidence.map(\.ordinal),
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

    func testStructuralEvidenceAnalyserRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        let diagnosticsBefore = run.diagnostics.count
        var evidenceCollection = try makeEvidenceCollection(for: run)

        _ = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .visualAnalysis)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Structural evidence analysed"))
        XCTAssertEqual(
            last.metadata.entries["structuralEvidenceCount"],
            String(evidenceCollection.count)
        )
    }

    func testStructuralEvidenceAnalyserRejectsMissingStructuralObservations() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty structural observations")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(evidenceCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .visualAnalysis)
    }

    func testStructuralEvidenceAnalyserRejectsMismatchedEvidencePassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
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

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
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

    func testStructuralEvidenceAnalyserFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1")

        let first = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isAnalysed)

        let countAfterFirst = evidenceCollection.count
        let second = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate structural evidence analysis")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(evidenceCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testStructuralEvidenceAnalysisIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var observationsA = try makeObservationCollection(for: runA, passID: "obs-pass-same")
        try recordStructuralObservations(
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
        try recordStructuralObservations(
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

        let resultA = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observationsA,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runA,
            evidenceCollection: &evidenceA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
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
            analysisA.structuralEvidence.map(\.identifier),
            analysisB.structuralEvidence.map(\.identifier)
        )
        XCTAssertEqual(
            analysisA.structuralEvidence.map(\.descriptor),
            analysisB.structuralEvidence.map(\.descriptor)
        )
        XCTAssertEqual(
            analysisA.structuralEvidence.map(\.confidence),
            analysisB.structuralEvidence.map(\.confidence)
        )
        XCTAssertEqual(
            analysisA.structuralEvidence.map(\.ordinal),
            analysisB.structuralEvidence.map(\.ordinal)
        )
        XCTAssertEqual(
            analysisA.structuralEvidence.map(\.sourceObservationIdentifier),
            analysisB.structuralEvidence.map(\.sourceObservationIdentifier)
        )
    }

    func testStructuralEvidencePolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        )

        let policy = GenerationEngine3StructuralEvidenceAnalysisPolicy.default
        let first = try policy.proposals(from: observations)
        let second = try policy.proposals(from: observations)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testStructuralEvidenceAnalysisCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordStructuralObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-structural-evidence-1")
        )
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.analysis)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
