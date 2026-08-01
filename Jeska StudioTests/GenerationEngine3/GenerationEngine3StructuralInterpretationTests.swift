//
//  GenerationEngine3StructuralInterpretationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Structural Interpretation.
//  No Colour / Spatial Interpretation, Artistic Intent assembly,
//  Artwork Planning, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StructuralInterpretationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-structural-interpretation",
        artworkID: String = "artwork-structural-interpretation",
        configID: String = "config-structural-interpretation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-structural-interpretation")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-structural-interpretation-1"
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
                detail: "Test fixture admission failed for Structural Interpretation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-structural-interpretation-1"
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
        observationPassID: String = "obs-pass-structural-interpretation-1",
        evidencePassID: String = "evidence-pass-structural-interpretation-1"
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

    private func makeFindingCollection(
        for evidence: GenerationEngine3VisualEvidenceCollection,
        interpretationPassID: String = "interpretation-pass-structural-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func prepareStructuralEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-structural-interpretation-1",
        observationPassID: String = "obs-pass-structural-interpretation-1",
        evidencePassID: String = "evidence-pass-structural-interpretation-1"
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
        let observationPass = GenerationEngine3ObservationPassIdentity(observationPassID)

        let observeResult = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            policy: .default,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(observeResult.isObserved)

        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: observationPassID,
            evidencePassID: evidencePassID
        )
        let analyseResult = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(analyseResult.isAnalysed)
        return evidenceCollection
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Structural finding creation

    func testStructuralFindingCreation() throws {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let sourceEvidence = GenerationEngine3VisualEvidenceIdentifier("structuralEvidence.boundary.0.token")
        let framework = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("structuralFinding.preservationPriority.0"),
            category: .preservation,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "structuralFinding.preservationPriority:structuralEvidence.boundary:token",
            sourceEvidenceIdentifier: sourceEvidence
        )

        let structural = try GenerationEngine3StructuralFinding(
            kind: .preservationPriority,
            finding: framework
        )

        XCTAssertEqual(structural.kind, .preservationPriority)
        XCTAssertEqual(structural.finding, framework)
        XCTAssertEqual(structural.confidence, .moderate)
        XCTAssertEqual(structural.context, context)
        XCTAssertEqual(structural.sourceEvidenceIdentifier, sourceEvidence)
        XCTAssertEqual(
            GenerationEngine3StructuralFinding.owningDomain,
            .artisticInterpretation
        )
    }

    func testStructuralFindingRejectsMismatchedCategory() {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let finding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-wrong-category"),
            category: .detail,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "not-structural",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralFinding(kind: .structuralImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralFindingRequiresEvidenceLineage() {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let finding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-no-lineage"),
            category: .structuralImportance,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "structuralFinding.structuralImportance:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralFinding(kind: .structuralImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralFindingKindCatalogue() {
        let expected: [GenerationEngine3StructuralFindingKind] = [
            .structuralImportance,
            .preservationPriority,
            .structuralHierarchy,
            .dominantStructuralForm,
            .supportingStructuralForm,
            .structuralCoherence,
        ]
        XCTAssertEqual(GenerationEngine3StructuralFindingKind.allCases, expected)
    }

    // MARK: - Visual Evidence → Artistic Finding transformation

    func testStructuralInterpreterTransformsEvidenceIntoFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful structural interpretation")
        }

        // One finding per structural evidence item (six mapped + consistency).
        XCTAssertEqual(interpretation.count, evidenceCollection.count)
        XCTAssertEqual(findingCollection.count, interpretation.count)
        XCTAssertEqual(interpretation.sourceIdentity, evidenceCollection.context.sourceIdentity)
        XCTAssertEqual(interpretation.runIdentity, run.runIdentity)
        XCTAssertEqual(interpretation.evidencePassIdentity, evidenceCollection.context.evidencePassIdentity)
        XCTAssertEqual(interpretation.interpretationPassIdentity, interpretationPass)

        XCTAssertEqual(
            interpretation.kinds,
            [
                .preservationPriority,
                .dominantStructuralForm,
                .supportingStructuralForm,
                .structuralImportance,
                .structuralImportance,
                .structuralHierarchy,
                .structuralCoherence,
            ]
        )

        // Interpretive findings only — CAM facets/lifecycle unchanged; no Artistic Intent.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testStructuralInterpreterRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let policy = GenerationEngine3StructuralInterpretationPolicy(
            kinds: [.preservationPriority, .dominantStructuralForm]
        )

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            policy: policy,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful structural interpretation")
        }

        XCTAssertEqual(interpretation.kinds, [.preservationPriority, .dominantStructuralForm])
        XCTAssertEqual(findingCollection.count, 2)
    }

    func testEvidenceKindToFindingKindMapping() {
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .continuity),
            .structuralImportance
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .boundary),
            .preservationPriority
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .organisation),
            .dominantStructuralForm
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .connectedRelationship),
            .supportingStructuralForm
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .consistency),
            .structuralCoherence
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretationPolicy.findingKind(for: .hierarchy),
            .structuralHierarchy
        )
    }

    // MARK: - Evidence lineage preservation

    func testStructuralFindingsPreserveVisualEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage"
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-lineage"
        )

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful structural interpretation")
        }

        let structuralEvidenceIDs = Set(evidenceCollection.evidence(in: .structural).map(\.identifier))
        for item in interpretation.structuralFindings {
            XCTAssertTrue(
                item.context.preservesEvidenceLineage(
                    of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
                )
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(structuralEvidenceIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testStructuralFindingOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful structural interpretation")
        }

        XCTAssertEqual(
            interpretation.structuralFindings.map(\.ordinal),
            Array(0..<UInt64(interpretation.count))
        )
        XCTAssertEqual(
            findingCollection.ordered.map(\.identifier),
            interpretation.findings.map(\.identifier)
        )
        XCTAssertEqual(
            findingCollection.ordered,
            findingCollection.ordered.sorted()
        )
    }

    // MARK: - Diagnostics recording

    func testStructuralInterpreterRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let diagnosticsBefore = run.diagnostics.count

        _ = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artisticInterpretation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Structural interpretation complete"))
        XCTAssertEqual(
            last.metadata.entries["structuralFindingCount"],
            String(findingCollection.count)
        )
    }

    func testStructuralInterpreterRejectsMissingStructuralEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let evidenceCollection = try makeEvidenceCollection(for: run)
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty structural evidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(findingCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .artisticInterpretation)
    }

    func testStructuralInterpreterRejectsMismatchedInterpretationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-a"
        )

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-b"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched interpretation pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(findingCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    func testStructuralInterpreterFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1")

        let first = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isInterpreted)

        let countAfterFirst = findingCollection.count
        let second = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate structural interpretation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(findingCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testStructuralInterpretationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let evidenceA = try prepareStructuralEvidence(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "same-source",
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )
        var findingsA = makeFindingCollection(
            for: evidenceA,
            interpretationPassID: "interpretation-pass-same"
        )

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let evidenceB = try prepareStructuralEvidence(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "same-source",
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )
        var findingsB = makeFindingCollection(
            for: evidenceB,
            interpretationPassID: "interpretation-pass-same"
        )

        let resultA = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceA,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runA,
            findingCollection: &findingsA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceB,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runB,
            findingCollection: &findingsB,
            diagnostics: &diagnosticsB
        )

        let interpretationA = try XCTUnwrap(resultA.interpretation)
        let interpretationB = try XCTUnwrap(resultB.interpretation)

        XCTAssertEqual(interpretationA.kinds, interpretationB.kinds)
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.identifier),
            interpretationB.structuralFindings.map(\.identifier)
        )
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.descriptor),
            interpretationB.structuralFindings.map(\.descriptor)
        )
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.confidence),
            interpretationB.structuralFindings.map(\.confidence)
        )
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.ordinal),
            interpretationB.structuralFindings.map(\.ordinal)
        )
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.sourceEvidenceIdentifier),
            interpretationB.structuralFindings.map(\.sourceEvidenceIdentifier)
        )
        XCTAssertEqual(
            interpretationA.structuralFindings.map(\.category),
            interpretationB.structuralFindings.map(\.category)
        )
    }

    func testStructuralInterpretationPolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )

        let policy = GenerationEngine3StructuralInterpretationPolicy.default
        let first = try policy.proposals(from: evidenceCollection)
        let second = try policy.proposals(from: evidenceCollection)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testStructuralInterpretationCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareStructuralEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.interpretation)

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testStructuralInterpreterDomainOwnership() {
        XCTAssertEqual(
            GenerationEngine3StructuralInterpreter.domain,
            .artisticInterpretation
        )
        XCTAssertEqual(
            GenerationEngine3StructuralInterpretation.owningDomain,
            .artisticInterpretation
        )
    }
}
