//
//  GenerationEngine3ArtisticIntentAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Artistic Intent Assembly.
//  No Artwork Planning, Region Construction, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtisticIntentAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-artistic-intent-assembly",
        artworkID: String = "artwork-artistic-intent-assembly",
        configID: String = "config-artistic-intent-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-artistic-intent-assembly")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-artistic-intent-assembly-1"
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
                detail: "Test fixture admission failed for Artistic Intent Assembly."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-artistic-intent-assembly-1"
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
        observationPassID: String = "obs-pass-artistic-intent-assembly-1",
        evidencePassID: String = "evidence-pass-artistic-intent-assembly-1"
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
        interpretationPassID: String = "interpretation-pass-artistic-intent-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func prepareInterpretedFindings(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-artistic-intent-assembly-1",
        observationPassID: String = "obs-pass-artistic-intent-assembly-1",
        evidencePassID: String = "evidence-pass-artistic-intent-assembly-1",
        interpretationPassID: String = "interpretation-pass-artistic-intent-1"
    ) throws -> (
        evidence: GenerationEngine3VisualEvidenceCollection,
        findings: GenerationEngine3ArtisticFindingCollection
    ) {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
        let observationPass = GenerationEngine3ObservationPassIdentity(observationPassID)
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity(evidencePassID)
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)

        XCTAssertTrue(
            try GenerationEngine3StructuralObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )
        XCTAssertTrue(
            try GenerationEngine3ColourObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )
        XCTAssertTrue(
            try GenerationEngine3SpatialObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )

        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: observationPassID,
            evidencePassID: evidencePassID
        )
        XCTAssertTrue(
            try GenerationEngine3StructuralEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )
        XCTAssertTrue(
            try GenerationEngine3ColourEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )
        XCTAssertTrue(
            try GenerationEngine3SpatialEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )

        var findings = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: interpretationPassID
        )
        XCTAssertTrue(
            try GenerationEngine3StructuralInterpreter.interpret(
                evidence: evidenceCollection,
                interpretationPassIdentity: interpretationPass,
                into: &run,
                findingCollection: &findings,
                diagnostics: &diagnostics
            ).isInterpreted
        )
        XCTAssertTrue(
            try GenerationEngine3ColourInterpreter.interpret(
                evidence: evidenceCollection,
                interpretationPassIdentity: interpretationPass,
                into: &run,
                findingCollection: &findings,
                diagnostics: &diagnostics
            ).isInterpreted
        )
        XCTAssertTrue(
            try GenerationEngine3SpatialInterpreter.interpret(
                evidence: evidenceCollection,
                interpretationPassIdentity: interpretationPass,
                into: &run,
                findingCollection: &findings,
                diagnostics: &diagnostics
            ).isInterpreted
        )

        return (evidenceCollection, findings)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artistic Intent creation

    func testArtisticIntentCreation() throws {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let finding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("structuralFinding.structuralImportance.0"),
            category: .structuralImportance,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "structuralFinding.structuralImportance:token",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-1")
        )
        let group = try GenerationEngine3ArtisticFindingGroup(
            kind: .structural,
            findings: [finding]
        )
        let intent = GenerationEngine3ArtisticIntent(
            context: context,
            groups: [group],
            interpretationConfidence: .moderate
        )

        XCTAssertEqual(intent.context, context)
        XCTAssertEqual(intent.groupCount, 1)
        XCTAssertEqual(intent.findingCount, 1)
        XCTAssertEqual(intent.interpretationConfidence, .moderate)
        XCTAssertEqual(intent.kinds, [.structural])
        XCTAssertEqual(
            GenerationEngine3ArtisticIntent.owningDomain,
            .artisticInterpretation
        )
    }

    func testArtisticIntentGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3ArtisticIntentGroupKind.allCases,
            [.structural, .colour, .spatial]
        )
    }

    func testArtisticFindingGroupRejectsMismatchedLineage() {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1")
        )
        let colourFinding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("colourFinding.colourImportance.0"),
            category: .significance,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "colourFinding.colourImportance:token",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-colour")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ArtisticFindingGroup(kind: .structural, findings: [colourFinding])
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Artistic Finding grouping

    func testArtisticIntentAssemblerOrganisesFindingsIntoIntent() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)
        let findings = prepared.findings
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let provenanceBefore = run.provenance

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful artistic intent assembly")
        }

        XCTAssertEqual(assembly.findingCount, findings.count)
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.kinds, [.structural, .colour, .spatial])
        XCTAssertEqual(assembly.sourceIdentity, findings.context.sourceIdentity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
        XCTAssertEqual(assembly.evidencePassIdentity, findings.context.evidencePassIdentity)
        XCTAssertEqual(assembly.interpretationPassIdentity, interpretationPass)
        XCTAssertEqual(assembly.intent.context, findings.context)
        XCTAssertFalse(assembly.intent.isEmpty)

        let structuralCount = findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .structural
        }.count
        let colourCount = findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .colour
        }.count
        let spatialCount = findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .spatial
        }.count
        XCTAssertEqual(assembly.intent.groups[0].count, structuralCount)
        XCTAssertEqual(assembly.intent.groups[1].count, colourCount)
        XCTAssertEqual(assembly.intent.groups[2].count, spatialCount)

        // Organised intent only — CAM facets/lifecycle/provenance unchanged.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
    }

    func testArtisticIntentAssemblerRespectsConfiguredGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3ArtisticIntentAssemblyPolicy(
            includedGroups: [.colour, .spatial],
            requiredGroups: [.colour, .spatial]
        )

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            policy: policy,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful artistic intent assembly for configured groups")
        }

        XCTAssertEqual(assembly.kinds, [.colour, .spatial])
        XCTAssertEqual(assembly.groupCount, 2)
        XCTAssertTrue(
            assembly.orderedFindings.allSatisfy {
                let kind = GenerationEngine3ArtisticIntentGroupKind.classifying($0)
                return kind == .colour || kind == .spatial
            }
        )
    }

    // MARK: - Deterministic ordering

    func testArtisticIntentOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful artistic intent assembly")
        }

        XCTAssertEqual(assembly.kinds, [.structural, .colour, .spatial])
        for group in assembly.intent.groups {
            XCTAssertEqual(group.findings, group.findings.sorted())
        }

        let structural = prepared.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .structural
        }
        let colour = prepared.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .colour
        }
        let spatial = prepared.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .spatial
        }
        XCTAssertEqual(
            assembly.orderedFindings.map(\.identifier),
            (structural + colour + spatial).map(\.identifier)
        )
    }

    // MARK: - Lineage preservation

    func testArtisticIntentPreservesFindingAndEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage",
            interpretationPassID: "interpretation-pass-lineage"
        )

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful artistic intent assembly")
        }

        XCTAssertTrue(
            assembly.context.preservesEvidenceLineage(
                of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-lineage")
            )
        )
        XCTAssertTrue(
            assembly.context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            )
        )

        let sourceEvidenceIDs = Set(prepared.evidence.ordered.map(\.identifier))
        for finding in assembly.orderedFindings {
            XCTAssertEqual(finding.context, prepared.findings.context)
            let sourceID = try XCTUnwrap(finding.sourceEvidenceIdentifier)
            XCTAssertTrue(sourceEvidenceIDs.contains(sourceID))
        }
    }

    // MARK: - Provenance preservation

    func testArtisticIntentAssemblyPreservesProvenanceIdentities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful artistic intent assembly")
        }

        XCTAssertEqual(assembly.sourceIdentity, run.provenance.sourceIdentity)
        XCTAssertEqual(assembly.sourceIdentity, run.canonicalArtwork.identity.sourceIdentity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(assembly.context.artworkIdentity, run.provenance.artworkIdentity)
        XCTAssertEqual(run.provenance.sourceIdentity, prepared.findings.context.sourceIdentity)
    }

    // MARK: - Diagnostics

    func testArtisticIntentAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artisticInterpretation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Artistic intent assembled"))
        XCTAssertEqual(last.metadata.entries["findingCount"], String(assembly.findingCount))
        XCTAssertEqual(last.metadata.entries["groupCount"], String(assembly.groupCount))
        XCTAssertEqual(
            last.metadata.entries["interpretationConfidence"],
            assembly.interpretationConfidence.rawValue
        )
    }

    func testArtisticIntentAssemblerRejectsEmptyFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let evidence = try makeEvidenceCollection(for: run)
        let findings = makeFindingCollection(for: evidence)

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty finding collection")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .artisticInterpretation)
    }

    func testArtisticIntentAssemblerRejectsMismatchedInterpretationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(
            into: &run,
            diagnostics: &diagnostics,
            interpretationPassID: "interpretation-pass-a"
        )

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched interpretation pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testArtisticIntentAssemblyIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareInterpretedFindings(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "same-source",
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same",
            interpretationPassID: "interpretation-pass-same"
        )

        var runB = makeRun(runID: "run-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareInterpretedFindings(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "same-source",
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same",
            interpretationPassID: "interpretation-pass-same"
        )

        let resultA = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: preparedA.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: preparedB.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-same"),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        let assemblyA = try XCTUnwrap(resultA.assembly)
        let assemblyB = try XCTUnwrap(resultB.assembly)

        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.groupCount, assemblyB.groupCount)
        XCTAssertEqual(assemblyA.findingCount, assemblyB.findingCount)
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.identifier),
            assemblyB.orderedFindings.map(\.identifier)
        )
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.descriptor),
            assemblyB.orderedFindings.map(\.descriptor)
        )
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.confidence),
            assemblyB.orderedFindings.map(\.confidence)
        )
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.ordinal),
            assemblyB.orderedFindings.map(\.ordinal)
        )
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.category),
            assemblyB.orderedFindings.map(\.category)
        )
        XCTAssertEqual(
            assemblyA.orderedFindings.map(\.sourceEvidenceIdentifier),
            assemblyB.orderedFindings.map(\.sourceEvidenceIdentifier)
        )
        XCTAssertEqual(assemblyA.interpretationConfidence, assemblyB.interpretationConfidence)
        XCTAssertEqual(
            assemblyA.intent.groups.map(\.kind),
            assemblyB.intent.groups.map(\.kind)
        )
        XCTAssertEqual(
            assemblyA.intent.groups.map(\.count),
            assemblyB.intent.groups.map(\.count)
        )
    }

    func testArtisticIntentAssemblyPolicyOrganiseIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)

        let policy = GenerationEngine3ArtisticIntentAssemblyPolicy.default
        let first = try policy.organise(collection: prepared.findings)
        let second = try policy.organise(collection: prepared.findings)

        XCTAssertEqual(first, second)
        XCTAssertFalse(first.isEmpty)
    }

    // MARK: - Codable

    func testArtisticIntentAssemblyCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareInterpretedFindings(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: prepared.findings,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-artistic-intent-1"),
            into: &run,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.assembly)

        XCTAssertEqual(try roundTrip(original), original)
        XCTAssertEqual(try roundTrip(original.intent), original.intent)
    }

    func testArtisticIntentAssemblerDomainOwnership() {
        XCTAssertEqual(
            GenerationEngine3ArtisticIntentAssembler.domain,
            .artisticInterpretation
        )
        XCTAssertEqual(
            GenerationEngine3ArtisticIntentAssembly.owningDomain,
            .artisticInterpretation
        )
        XCTAssertEqual(
            GenerationEngine3ArtisticIntent.owningDomain,
            .artisticInterpretation
        )
    }
}
