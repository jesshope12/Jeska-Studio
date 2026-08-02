//
//  GenerationEngine3SpatialInterpretationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Spatial Interpretation.
//  No Artistic Intent assembly, Artwork Planning, region construction,
//  geometry mutation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SpatialInterpretationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-spatial-interpretation",
        artworkID: String = "artwork-spatial-interpretation",
        configID: String = "config-spatial-interpretation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-spatial-interpretation")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-spatial-interpretation-1"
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
                detail: "Test fixture admission failed for Spatial Interpretation."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-spatial-interpretation-1"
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
        observationPassID: String = "obs-pass-spatial-interpretation-1",
        evidencePassID: String = "evidence-pass-spatial-interpretation-1"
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
        interpretationPassID: String = "interpretation-pass-spatial-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func prepareSpatialEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-spatial-interpretation-1",
        observationPassID: String = "obs-pass-spatial-interpretation-1",
        evidencePassID: String = "evidence-pass-spatial-interpretation-1"
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
        let observationPass = GenerationEngine3ObservationPassIdentity(observationPassID)

        let observeResult = try GenerationEngine3SpatialObserver.observe(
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
        let analyseResult = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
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

    // MARK: - Spatial finding creation

    func testSpatialFindingCreation() throws {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let sourceEvidence = GenerationEngine3VisualEvidenceIdentifier("spatialEvidence.continuity.0.token")
        let framework = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("spatialFinding.spatialContinuity.0"),
            category: .preservation,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "spatialFinding.spatialContinuity:spatialEvidence.continuity:token",
            sourceEvidenceIdentifier: sourceEvidence
        )

        let spatial = try GenerationEngine3SpatialFinding(
            kind: .spatialContinuity,
            finding: framework
        )

        XCTAssertEqual(spatial.kind, .spatialContinuity)
        XCTAssertEqual(spatial.finding, framework)
        XCTAssertEqual(spatial.confidence, .moderate)
        XCTAssertEqual(spatial.context, context)
        XCTAssertEqual(spatial.sourceEvidenceIdentifier, sourceEvidence)
        XCTAssertEqual(
            GenerationEngine3SpatialFinding.owningDomain,
            .artisticInterpretation
        )
    }

    func testSpatialFindingRejectsMismatchedCategory() {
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
            descriptor: "not-spatial",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3SpatialFinding(kind: .spatialImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSpatialFindingRequiresEvidenceLineage() {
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
            descriptor: "spatialFinding.spatialImportance:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SpatialFinding(kind: .spatialImportance, finding: finding)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSpatialFindingKindCatalogue() {
        let expected: [GenerationEngine3SpatialFindingKind] = [
            .spatialImportance,
            .spatialHierarchy,
            .spatialBalance,
            .spatialRelationships,
            .compositionalCoherence,
            .spatialContinuity,
            .spatialOrganisation,
            .spatialEmphasis,
        ]
        XCTAssertEqual(GenerationEngine3SpatialFindingKind.allCases, expected)
    }

    // MARK: - Visual Evidence → Artistic Finding transformation

    func testSpatialInterpreterTransformsEvidenceIntoFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful spatial interpretation")
        }

        // One finding per spatial evidence item.
        XCTAssertEqual(evidenceCollection.count, GenerationEngine3SpatialObservationKind.allCases.count)
        XCTAssertEqual(interpretation.count, evidenceCollection.count)
        XCTAssertEqual(findingCollection.count, interpretation.count)
        XCTAssertEqual(interpretation.sourceIdentity, evidenceCollection.context.sourceIdentity)
        XCTAssertEqual(interpretation.runIdentity, run.runIdentity)
        XCTAssertEqual(interpretation.evidencePassIdentity, evidenceCollection.context.evidencePassIdentity)
        XCTAssertEqual(interpretation.interpretationPassIdentity, interpretationPass)

        XCTAssertEqual(
            interpretation.kinds,
            [
                .spatialImportance,
                .spatialRelationships,
                .spatialEmphasis,
                .spatialBalance,
                .spatialHierarchy,
                .compositionalCoherence,
                .spatialRelationships,
                .spatialContinuity,
                .spatialOrganisation,
            ]
        )

        // Interpretive findings only — CAM facets/lifecycle unchanged; no Artistic Intent / plan / regions.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
    }

    func testSpatialInterpreterRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let policy = GenerationEngine3SpatialInterpretationPolicy(
            kinds: [.spatialContinuity, .spatialBalance]
        )

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            policy: policy,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful spatial interpretation")
        }

        XCTAssertEqual(interpretation.kinds, [.spatialBalance, .spatialContinuity])
        XCTAssertEqual(findingCollection.count, 2)
    }

    func testEvidenceKindToFindingKindMapping() {
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .relativePositioning),
            .spatialImportance
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .spatialRelationship),
            .spatialRelationships
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .orientation),
            .spatialEmphasis
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .alignment),
            .spatialBalance
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .distribution),
            .spatialHierarchy
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .density),
            .compositionalCoherence
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .neighbourhood),
            .spatialRelationships
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .continuity),
            .spatialContinuity
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretationPolicy.findingKind(for: .spatialOrganisation),
            .spatialOrganisation
        )
    }

    // MARK: - Evidence lineage preservation

    func testSpatialFindingsPreserveVisualEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage"
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-lineage"
        )

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful spatial interpretation")
        }

        let spatialEvidenceIDs = Set(evidenceCollection.evidence(in: .spatial).map(\.identifier))
        for item in interpretation.spatialFindings {
            XCTAssertTrue(
                item.context.preservesEvidenceLineage(
                    of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
                )
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            ))
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(spatialEvidenceIDs.contains(sourceID))
        }
    }

    // MARK: - Deterministic ordering

    func testSpatialFindingOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(interpretation) = result else {
            return XCTFail("Expected successful spatial interpretation")
        }

        XCTAssertEqual(
            interpretation.spatialFindings.map(\.ordinal),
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

    func testSpatialInterpreterRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let diagnosticsBefore = run.diagnostics.count

        _ = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artisticInterpretation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Spatial interpretation complete"))
        XCTAssertEqual(
            last.metadata.entries["spatialFindingCount"],
            String(findingCollection.count)
        )
    }

    func testSpatialInterpreterRejectsMissingSpatialEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let evidenceCollection = try makeEvidenceCollection(for: run)
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty spatial evidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(findingCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .artisticInterpretation)
    }

    func testSpatialInterpreterRejectsMismatchedInterpretationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-a"
        )

        let result = try GenerationEngine3SpatialInterpreter.interpret(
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

    func testSpatialInterpreterFailClosedOnDuplicateRecording() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1")

        let first = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isInterpreted)

        let countAfterFirst = findingCollection.count
        let second = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed duplicate spatial interpretation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(findingCollection.count, countAfterFirst)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testSpatialInterpretationIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let evidenceA = try prepareSpatialEvidence(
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
        let evidenceB = try prepareSpatialEvidence(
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

        let resultA = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceA,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runA,
            findingCollection: &findingsA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3SpatialInterpreter.interpret(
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
            interpretationA.spatialFindings.map(\.identifier),
            interpretationB.spatialFindings.map(\.identifier)
        )
        XCTAssertEqual(
            interpretationA.spatialFindings.map(\.descriptor),
            interpretationB.spatialFindings.map(\.descriptor)
        )
        XCTAssertEqual(
            interpretationA.spatialFindings.map(\.confidence),
            interpretationB.spatialFindings.map(\.confidence)
        )
        XCTAssertEqual(
            interpretationA.spatialFindings.map(\.ordinal),
            interpretationB.spatialFindings.map(\.ordinal)
        )
        XCTAssertEqual(
            interpretationA.spatialFindings.map(\.sourceEvidenceIdentifier),
            interpretationB.spatialFindings.map(\.sourceEvidenceIdentifier)
        )
        XCTAssertEqual(
            interpretationA.spatialFindings.map(\.category),
            interpretationB.spatialFindings.map(\.category)
        )
    }

    func testSpatialInterpretationPolicyProposalsAreDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )

        let policy = GenerationEngine3SpatialInterpretationPolicy.default
        let first = try policy.proposals(from: evidenceCollection)
        let second = try policy.proposals(from: evidenceCollection)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testSpatialInterpretationCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidenceCollection = try prepareSpatialEvidence(
            into: &run,
            diagnostics: &diagnostics
        )
        var findingCollection = makeFindingCollection(for: evidenceCollection)

        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1"),
            into: &run,
            findingCollection: &findingCollection,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.interpretation)

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testSpatialInterpreterDomainOwnership() {
        XCTAssertEqual(
            GenerationEngine3SpatialInterpreter.domain,
            .artisticInterpretation
        )
        XCTAssertEqual(
            GenerationEngine3SpatialInterpretation.owningDomain,
            .artisticInterpretation
        )
    }
}
