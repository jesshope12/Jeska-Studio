//
//  GenerationEngine3ColourInterpretationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Colour Interpretation.
//  No Spatial Interpretation, Artistic Intent assembly, Artwork Planning,
//  palette generation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ColourInterpretationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-colour-interpretation",
        artworkID: String = "artwork-colour-interpretation",
        configID: String = "config-colour-interpretation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-colour-interpretation")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-colour-interpretation-1"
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
                detail: "Test fixture admission failed for Colour Interpretation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-colour-interpretation-1"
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
        observationPassID: String = "obs-pass-colour-interpretation-1",
        evidencePassID: String = "evidence-pass-colour-interpretation-1"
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
        interpretationPassID: String = "interpretation-pass-colour-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func prepareColourEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-colour-interpretation-1",
        observationPassID: String = "obs-pass-colour-interpretation-1",
        evidencePassID: String = "evidence-pass-colour-interpretation-1"
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
        let observationPass = GenerationEngine3ObservationPassIdentity(observationPassID)

        let observeResult = try GenerationEngine3ColourObserver.observe(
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
        let analyseResult = try GenerationEngine3ColourEvidenceAnalyser.analyse(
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

    // MARK: - Colour finding creation

    func testColourFindingCreation() throws {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let sourceEvidence = GenerationEngine3VisualEvidenceIdentifier("colourEvidence.continuity.0.token")
        let framework = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("colourFinding.colourContinuitySignificance.0"),
            category: .preservation,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "colourFinding.colourContinuitySignificance:colourEvidence.continuity:token",
            sourceEvidenceIdentifier: sourceEvidence
        )

        let colour = try GenerationEngine3ColourFinding(
            kind: .colourContinuitySignificance,
            finding: framework
        )

        XCTAssertEqual(colour.kind, .colourContinuitySignificance)
        XCTAssertEqual(colour.finding, framework)
        XCTAssertEqual(colour.confidence, .moderate)
        XCTAssertEqual(colour.context, context)
        XCTAssertEqual(colour.sourceEvidenceIdentifier, sourceEvidence)
        XCTAssertEqual(
            GenerationEngine3ColourFinding.owningDomain,
            .artisticInterpretation
        )
    }

    func testColourFindingRejectsMismatchedCategory() {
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
            descriptor: "not-colour",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ColourFinding(kind: .colourImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testColourFindingRequiresEvidenceLineage() {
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
            category: .significance,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colourFinding.colourImportance:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3ColourFinding(kind: .colourImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testColourFindingKindCatalogue() {
        let expected: [GenerationEngine3ColourFindingKind] = [
            .colourImportance,
            .colourHarmony,
            .colourContrastSignificance,
            .colourContinuitySignificance,
            .colourHierarchy,
            .colourRelationships,
            .colourCoherence,
        ]
        XCTAssertEqual(GenerationEngine3ColourFindingKind.allCases, expected)
    }

    // MARK: - Visual Evidence → Artistic Finding transformation

    func testColourInterpreterTransformsEvidenceIntoFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful colour interpretation")
        }

        // Distribution evidence expands to importance + hierarchy; remaining
        // evidence kinds map one-to-one (7 colour evidence → 9 findings).
        XCTAssertEqual(evidenceCollection.count, GenerationEngine3ColourObservationKind.allCases.count)
        XCTAssertEqual(interpretation.count, evidenceCollection.count + 2)
        XCTAssertEqual(findingCollection.count, interpretation.count)
        XCTAssertEqual(interpretation.sourceIdentity, evidenceCollection.context.sourceIdentity)
        XCTAssertEqual(interpretation.runIdentity, run.runIdentity)
        XCTAssertEqual(interpretation.evidencePassIdentity, evidenceCollection.context.evidencePassIdentity)
        XCTAssertEqual(interpretation.interpretationPassIdentity, interpretationPass)

        XCTAssertEqual(
            interpretation.kinds,
            [
                .colourImportance,
                .colourHierarchy,
                .colourContinuitySignificance,
                .colourContrastSignificance,
                .colourHarmony,
                .colourRelationships,
                .colourCoherence,
                .colourImportance,
                .colourHierarchy,
            ]
        )

        // Interpretive findings only — CAM facets/lifecycle unchanged; no Artistic Intent / palette.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
    }

    func testColourInterpreterRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let policy = GenerationEngine3ColourInterpretationPolicy(
            kinds: [.colourContinuitySignificance, .colourHarmony]
        )

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            policy: policy,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful colour interpretation")
        }

        XCTAssertEqual(interpretation.kinds, [.colourContinuitySignificance, .colourHarmony])
        XCTAssertEqual(findingCollection.count, 2)
    }

    func testEvidenceKindToFindingKindMapping() {
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKinds(for: .distribution),
            [.colourImportance, .colourHierarchy]
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKind(for: .continuity),
            .colourContinuitySignificance
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKind(for: .transition),
            .colourContrastSignificance
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKind(for: .neighbourhood),
            .colourHarmony
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKind(for: .relationship),
            .colourRelationships
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretationPolicy.findingKind(for: .consistency),
            .colourCoherence
        )
    }

    // MARK: - Evidence lineage preservation

    func testColourFindingsPreserveVisualEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage"
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-lineage"
        )

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful colour interpretation")
        }

        let colourEvidenceIDs = Set(evidenceCollection.evidence(in: .colour).map(\.identifier))
        for item in interpretation.colourFindings {
            XCTAssertTrue(
                item.context.preservesEvidenceLineage(
                    of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
                )
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(colourEvidenceIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testColourFindingOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful colour interpretation")
        }

        XCTAssertEqual(
            interpretation.colourFindings.map(\.ordinal),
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

    func testColourInterpreterRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let diagnosticsBefore = run.diagnostics.count

        _ = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artisticInterpretation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Colour interpretation complete"))
        XCTAssertEqual(
            last.metadata.entries["colourFindingCount"],
            String(findingCollection.count)
        )
    }

    func testColourInterpreterRejectsMissingColourEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let evidenceCollection = try makeEvidenceCollection(for: run)
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty colour evidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(findingCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .artisticInterpretation)
    }

    func testColourInterpreterRejectsMismatchedInterpretationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-a"
        )

        let result = try GenerationEngine3ColourInterpreter.interpret(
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

    func testColourInterpreterFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1")

        let first = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isInterpreted)

        let countAfterFirst = findingCollection.count
        let second = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate colour interpretation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(findingCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testColourInterpretationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let evidenceA = try prepareColourEvidence(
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
        let evidenceB = try prepareColourEvidence(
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

        let resultA = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceA,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runA,
            findingCollection: &findingsA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3ColourInterpreter.interpret(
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
            interpretationA.colourFindings.map(\.identifier),
            interpretationB.colourFindings.map(\.identifier)
        )
        XCTAssertEqual(
            interpretationA.colourFindings.map(\.descriptor),
            interpretationB.colourFindings.map(\.descriptor)
        )
        XCTAssertEqual(
            interpretationA.colourFindings.map(\.confidence),
            interpretationB.colourFindings.map(\.confidence)
        )
        XCTAssertEqual(
            interpretationA.colourFindings.map(\.ordinal),
            interpretationB.colourFindings.map(\.ordinal)
        )
        XCTAssertEqual(
            interpretationA.colourFindings.map(\.sourceEvidenceIdentifier),
            interpretationB.colourFindings.map(\.sourceEvidenceIdentifier)
        )
        XCTAssertEqual(
            interpretationA.colourFindings.map(\.category),
            interpretationB.colourFindings.map(\.category)
        )
    }

    func testColourInterpretationPolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )

        let policy = GenerationEngine3ColourInterpretationPolicy.default
        let first = try policy.proposals(from: evidenceCollection)
        let second = try policy.proposals(from: evidenceCollection)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testColourInterpretationCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareColourEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.interpretation)

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testColourInterpreterDomainOwnership() {
        XCTAssertEqual(
            GenerationEngine3ColourInterpreter.domain,
            .artisticInterpretation
        )
        XCTAssertEqual(
            GenerationEngine3ColourInterpretation.owningDomain,
            .artisticInterpretation
        )
    }
}
