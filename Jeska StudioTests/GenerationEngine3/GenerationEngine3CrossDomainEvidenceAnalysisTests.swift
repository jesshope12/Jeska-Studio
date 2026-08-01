//
//  GenerationEngine3CrossDomainEvidenceAnalysisTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Cross-domain Evidence Analysis.
//  No Visual Evidence Assembly, Artistic Interpretation, Artwork Planning,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3CrossDomainEvidenceAnalysisTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-cross-domain-evidence",
        artworkID: String = "artwork-cross-domain-evidence",
        configID: String = "config-cross-domain-evidence"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cross-domain-evidence")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-cross-domain-evidence-1"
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
                detail: "Test fixture admission failed for Cross-domain Evidence Analysis."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-cross-domain-1"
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
        observationPassID: String = "obs-pass-cross-domain-1",
        evidencePassID: String = "evidence-pass-cross-domain-1"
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

    private func populateDomainEvidence(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        observations: inout GenerationEngine3ObservationCollection,
        evidenceCollection: inout GenerationEngine3VisualEvidenceCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        observationPass: GenerationEngine3ObservationPassIdentity,
        evidencePass: GenerationEngine3VisualEvidencePassIdentity
    ) throws {
        let structuralObs = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(structuralObs.isObserved)

        let colourObs = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(colourObs.isObserved)

        let spatialObs = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(spatialObs.isObserved)

        let structuralEvidence = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(structuralEvidence.isAnalysed)

        let colourEvidence = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(colourEvidence.isAnalysed)

        let spatialEvidence = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(spatialEvidence.isAnalysed)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Cross-domain evidence creation

    func testCrossDomainEvidenceCreation() throws {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let framework = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("crossDomainEvidence.domainAgreement.structural+colour+spatial.3.moderate"),
            category: .integrity,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "crossDomainEvidence.domainAgreement:domains=structural+colour+spatial"
        )
        let sources = [
            GenerationEngine3VisualEvidenceIdentifier("evidence-structural-1"),
            GenerationEngine3VisualEvidenceIdentifier("evidence-colour-1"),
            GenerationEngine3VisualEvidenceIdentifier("evidence-spatial-1"),
        ]

        let crossDomain = try GenerationEngine3CrossDomainEvidence(
            kind: .domainAgreement,
            evidence: framework,
            sourceEvidenceIdentifiers: sources.reversed()
        )

        XCTAssertEqual(crossDomain.kind, .domainAgreement)
        XCTAssertEqual(crossDomain.evidence, framework)
        XCTAssertEqual(crossDomain.confidence, .moderate)
        XCTAssertEqual(crossDomain.context, context)
        XCTAssertEqual(crossDomain.sourceEvidenceIdentifiers, sources.sorted())
        XCTAssertEqual(
            GenerationEngine3CrossDomainEvidence.owningDomain,
            .visualAnalysis
        )
    }

    func testCrossDomainEvidenceRejectsNonIntegrityCategory() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let structural = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("not-integrity"),
            category: .structural,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "structural-mass"
        )

        XCTAssertThrowsError(
            try GenerationEngine3CrossDomainEvidence(
                kind: .domainAgreement,
                evidence: structural,
                sourceEvidenceIdentifiers: []
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testCrossDomainEvidenceKindCatalogue() {
        let expected: [GenerationEngine3CrossDomainEvidenceKind] = [
            .domainAgreement,
            .reinforcingEvidence,
            .complementaryEvidence,
            .evidenceConsistency,
            .evidenceCorrelation,
            .crossDomainSupport,
            .confidenceReinforcement,
        ]
        XCTAssertEqual(GenerationEngine3CrossDomainEvidenceKind.allCases, expected)
    }

    // MARK: - Evidence → evidence transformation

    func testCrossDomainEvidenceAnalyserTransformsDomainEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let countBefore = evidenceCollection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful cross-domain evidence analysis")
        }

        // All seven kinds: domain confidences are moderate and agree.
        XCTAssertEqual(analysis.count, GenerationEngine3CrossDomainEvidenceKind.allCases.count)
        XCTAssertEqual(evidenceCollection.count, countBefore + analysis.count)
        XCTAssertEqual(
            evidenceCollection.evidence(in: .integrity).count,
            analysis.count
        )
        XCTAssertEqual(analysis.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(analysis.runIdentity, run.runIdentity)
        XCTAssertEqual(analysis.observationPassIdentity, observationPass)
        XCTAssertEqual(analysis.evidencePassIdentity, evidencePass)
        XCTAssertEqual(analysis.kinds, GenerationEngine3CrossDomainEvidenceKind.allCases)

        // Descriptive only — CAM facets/lifecycle unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
    }

    func testCrossDomainEvidenceAnalyserRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let policy = GenerationEngine3CrossDomainEvidenceAnalysisPolicy(
            kinds: [.domainAgreement, .crossDomainSupport]
        )

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            policy: policy,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful cross-domain evidence analysis")
        }

        XCTAssertEqual(analysis.kinds, [.domainAgreement, .crossDomainSupport])
    }

    // MARK: - Source evidence lineage

    func testCrossDomainEvidencePreservesSourceEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-lineage")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-lineage")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let structuralIDs = Set(evidenceCollection.evidence(in: .structural).map(\.identifier))
        let colourIDs = Set(evidenceCollection.evidence(in: .colour).map(\.identifier))
        let spatialIDs = Set(evidenceCollection.evidence(in: .spatial).map(\.identifier))

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful cross-domain evidence analysis")
        }

        for item in analysis.crossDomainEvidence {
            XCTAssertEqual(item.sourceEvidenceIdentifiers.count, 3)
            XCTAssertEqual(
                item.sourceEvidenceIdentifiers,
                item.sourceEvidenceIdentifiers.sorted()
            )
            XCTAssertTrue(
                item.context.preservesObservationLineage(of: observationPass)
            )
            XCTAssertTrue(item.context.belongs(to: evidencePass))

            let sources = Set(item.sourceEvidenceIdentifiers)
            XCTAssertEqual(sources.intersection(structuralIDs).count, 1)
            XCTAssertEqual(sources.intersection(colourIDs).count, 1)
            XCTAssertEqual(sources.intersection(spatialIDs).count, 1)
        }
    }

    // MARK: - Deterministic ordering

    func testCrossDomainEvidenceOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let domainCountBefore = evidenceCollection.count

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .analysed(analysis) = result else {
            return XCTFail("Expected successful cross-domain evidence analysis")
        }

        XCTAssertEqual(
            analysis.crossDomainEvidence.map(\.ordinal),
            Array(
                UInt64(domainCountBefore) ..< UInt64(domainCountBefore + analysis.count)
            )
        )
        XCTAssertEqual(
            evidenceCollection.evidence(in: .integrity).map(\.identifier),
            analysis.evidence.map(\.identifier)
        )
        XCTAssertEqual(
            evidenceCollection.ordered,
            evidenceCollection.ordered.sorted()
        )
    }

    // MARK: - Diagnostics recording

    func testCrossDomainEvidenceAnalyserRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let diagnosticsBefore = run.diagnostics.count

        _ = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .visualAnalysis)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Cross-domain evidence analysed"))
        XCTAssertEqual(
            last.metadata.entries["crossDomainEvidenceCount"],
            String(GenerationEngine3CrossDomainEvidenceKind.allCases.count)
        )
    }

    func testCrossDomainEvidenceAnalyserRejectsMissingDomainEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        var evidenceCollection = try makeEvidenceCollection(for: run)

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing domain evidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(evidenceCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .visualAnalysis)
    }

    func testCrossDomainEvidenceAnalyserRejectsMismatchedEvidencePassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            evidencePassID: "evidence-pass-a"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-a")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let countBefore = evidenceCollection.count

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-b"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched evidence pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(evidenceCollection.count, countBefore)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    func testCrossDomainEvidenceAnalyserFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let first = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isAnalysed)

        let countAfterFirst = evidenceCollection.count
        let second = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate cross-domain evidence analysis")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(evidenceCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testCrossDomainEvidenceAnalysisIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var observationsA = try makeObservationCollection(for: runA, passID: "obs-pass-same")
        var evidenceA = try makeEvidenceCollection(
            for: runA,
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )
        try populateDomainEvidence(
            provider: providerA,
            into: &runA,
            observations: &observationsA,
            evidenceCollection: &evidenceA,
            diagnostics: &diagnosticsA,
            observationPass: GenerationEngine3ObservationPassIdentity("obs-pass-same"),
            evidencePass: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same")
        )

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let providerB = try admit(&runB, diagnostics: &diagnosticsB, reference: "same-source")
        var observationsB = try makeObservationCollection(for: runB, passID: "obs-pass-same")
        var evidenceB = try makeEvidenceCollection(
            for: runB,
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )
        try populateDomainEvidence(
            provider: providerB,
            into: &runB,
            observations: &observationsB,
            evidenceCollection: &evidenceB,
            diagnostics: &diagnosticsB,
            observationPass: GenerationEngine3ObservationPassIdentity("obs-pass-same"),
            evidencePass: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same")
        )

        let resultA = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runA,
            evidenceCollection: &evidenceA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runB,
            evidenceCollection: &evidenceB,
            diagnostics: &diagnosticsB
        )

        let analysisA = try XCTUnwrap(resultA.analysis)
        let analysisB = try XCTUnwrap(resultB.analysis)

        XCTAssertEqual(analysisA.kinds, analysisB.kinds)
        XCTAssertEqual(
            analysisA.crossDomainEvidence.map(\.identifier),
            analysisB.crossDomainEvidence.map(\.identifier)
        )
        XCTAssertEqual(
            analysisA.crossDomainEvidence.map(\.descriptor),
            analysisB.crossDomainEvidence.map(\.descriptor)
        )
        XCTAssertEqual(
            analysisA.crossDomainEvidence.map(\.confidence),
            analysisB.crossDomainEvidence.map(\.confidence)
        )
        XCTAssertEqual(
            analysisA.crossDomainEvidence.map(\.sourceEvidenceIdentifiers),
            analysisB.crossDomainEvidence.map(\.sourceEvidenceIdentifiers)
        )
    }

    func testCrossDomainEvidencePolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let policy = GenerationEngine3CrossDomainEvidenceAnalysisPolicy.default
        let first = policy.proposals(from: evidenceCollection)
        let second = policy.proposals(from: evidenceCollection)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3CrossDomainEvidenceKind.allCases)
    }

    // MARK: - Codable

    func testCrossDomainEvidenceAnalysisCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-cross-domain-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-cross-domain-1")

        try populateDomainEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.analysis)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
