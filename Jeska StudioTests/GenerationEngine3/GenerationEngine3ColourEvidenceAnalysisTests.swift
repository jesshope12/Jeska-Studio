//
//  GenerationEngine3ColourEvidenceAnalysisTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Colour Evidence Analysis.
//  No Spatial / Cross-domain evidence analysis, palette generation,
//  Artistic Interpretation, Artwork Planning, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ColourEvidenceAnalysisTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-colour-evidence",
        artworkID: String = "artwork-colour-evidence",
        configID: String = "config-colour-evidence"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-colour-evidence")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-colour-evidence-1"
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
                detail: "Test fixture admission failed for Colour Evidence Analysis."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-colour-evidence-1"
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
        observationPassID: String = "obs-pass-colour-evidence-1",
        evidencePassID: String = "evidence-pass-colour-1"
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

    private func recordColourObservations(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        collection: inout GenerationEngine3ObservationCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        pass: GenerationEngine3ObservationPassIdentity,
        policy: GenerationEngine3ColourObservationPolicy = .default
    ) throws {
        let result = try GenerationEngine3ColourObserver.observe(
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

    // MARK: - Colour evidence creation

    func testColourEvidenceCreation() throws {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let framework = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("colourEvidence.distribution.0.colour.distribution:token"),
            category: .colour,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "colourEvidence.distribution:colour.distribution:token",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("colour.distribution.raster.ref")
        )

        let colour = try GenerationEngine3ColourEvidence(
            kind: .distribution,
            evidence: framework
        )

        XCTAssertEqual(colour.kind, .distribution)
        XCTAssertEqual(colour.evidence, framework)
        XCTAssertEqual(colour.confidence, .moderate)
        XCTAssertEqual(colour.context, context)
        XCTAssertEqual(
            colour.sourceObservationIdentifier,
            GenerationEngine3ObservationIdentifier("colour.distribution.raster.ref")
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidence.owningDomain,
            .visualAnalysis
        )
    }

    func testColourEvidenceRejectsNonColourCategory() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let structural = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("not-colour"),
            category: .structural,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "structural-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3ColourEvidence(kind: .relationship, evidence: structural)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testColourEvidenceKindCatalogue() {
        let expected: [GenerationEngine3ColourEvidenceKind] = [
            .continuity,
            .relationship,
            .consistency,
            .transition,
            .neighbourhood,
            .distribution,
        ]
        XCTAssertEqual(GenerationEngine3ColourEvidenceKind.allCases, expected)
    }

    // MARK: - Observation → evidence transformation

    func testColourEvidenceAnalyserTransformsObservationsIntoEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful colour evidence analysis")
        }

        // One mapped evidence item per colour observation (consistency already
        // mapped from observation — derived consistency is skipped).
        XCTAssertEqual(analysis.count, GenerationEngine3ColourObservationKind.allCases.count)
        XCTAssertEqual(evidenceCollection.count, analysis.count)
        XCTAssertTrue(evidenceCollection.evidence(in: .colour).count == evidenceCollection.count)
        XCTAssertEqual(analysis.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(analysis.runIdentity, run.runIdentity)
        XCTAssertEqual(analysis.observationPassIdentity, observationPass)
        XCTAssertEqual(analysis.evidencePassIdentity, evidencePass)

        XCTAssertEqual(
            analysis.kinds,
            [
                .distribution,
                .continuity,
                .transition,
                .neighbourhood,
                .relationship,
                .consistency,
                .distribution,
            ]
        )

        // Descriptive only — CAM facets/lifecycle unchanged; no palette facet.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
    }

    func testColourEvidenceAnalyserRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let policy = GenerationEngine3ColourEvidenceAnalysisPolicy(
            kinds: [.continuity, .neighbourhood],
            deriveConsistencyEvidence: false
        )

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            policy: policy,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful colour evidence analysis")
        }

        XCTAssertEqual(analysis.kinds, [.continuity, .neighbourhood])
        XCTAssertEqual(evidenceCollection.count, 2)
    }

    func testObservationKindToEvidenceKindMapping() {
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .distribution),
            .distribution
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .continuity),
            .continuity
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .transition),
            .transition
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .neighbourhood),
            .neighbourhood
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .relationship),
            .relationship
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .consistency),
            .consistency
        )
        XCTAssertEqual(
            GenerationEngine3ColourEvidenceAnalysisPolicy.evidenceKind(for: .variation),
            .distribution
        )
    }

    // MARK: - Lineage preservation

    func testColourEvidencePreservesObservationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-lineage")
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-lineage")
        try recordColourObservations(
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

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful colour evidence analysis")
        }

        let colourObservationIDs = Set(observations.observations(in: .colour).map(\.identifier))
        for item in analysis.colourEvidence {
            XCTAssertTrue(
                item.context.preservesObservationLineage(of: observationPass)
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(colourObservationIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testColourEvidenceOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful colour evidence analysis")
        }

        XCTAssertEqual(
            analysis.colourEvidence.map(\.ordinal),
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

    func testColourEvidenceAnalyserRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        let diagnosticsBefore = run.diagnostics.count
        var evidenceCollection = try makeEvidenceCollection(for: run)

        _ = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .visualAnalysis)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Colour evidence analysed"))
        XCTAssertEqual(
            last.metadata.entries["colourEvidenceCount"],
            String(evidenceCollection.count)
        )
    }

    func testColourEvidenceAnalyserRejectsMissingColourObservations() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty colour observations")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(evidenceCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .visualAnalysis)
    }

    func testColourEvidenceAnalyserRejectsMismatchedEvidencePassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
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

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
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

    func testColourEvidenceAnalyserFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: observationPass
        )

        var evidenceCollection = try makeEvidenceCollection(for: run)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1")

        let first = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isAnalysed)

        let countAfterFirst = evidenceCollection.count
        let second = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate colour evidence analysis")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(evidenceCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testColourEvidenceAnalysisIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var observationsA = try makeObservationCollection(for: runA, passID: "obs-pass-same")
        try recordColourObservations(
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
        try recordColourObservations(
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

        let resultA = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observationsA,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runA,
            evidenceCollection: &evidenceA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3ColourEvidenceAnalyser.analyse(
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
            analysisA.colourEvidence.map(\.identifier),
            analysisB.colourEvidence.map(\.identifier)
        )
        XCTAssertEqual(
            analysisA.colourEvidence.map(\.descriptor),
            analysisB.colourEvidence.map(\.descriptor)
        )
        XCTAssertEqual(
            analysisA.colourEvidence.map(\.confidence),
            analysisB.colourEvidence.map(\.confidence)
        )
        XCTAssertEqual(
            analysisA.colourEvidence.map(\.ordinal),
            analysisB.colourEvidence.map(\.ordinal)
        )
        XCTAssertEqual(
            analysisA.colourEvidence.map(\.sourceObservationIdentifier),
            analysisB.colourEvidence.map(\.sourceObservationIdentifier)
        )
    }

    func testColourEvidencePolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        )

        let policy = GenerationEngine3ColourEvidenceAnalysisPolicy.default
        let first = try policy.proposals(from: observations)
        let second = try policy.proposals(from: observations)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testColourEvidenceAnalysisCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        try recordColourObservations(
            provider: provider,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics,
            pass: GenerationEngine3ObservationPassIdentity("obs-pass-colour-evidence-1")
        )
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-colour-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.analysis)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
