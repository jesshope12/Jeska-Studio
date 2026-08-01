//
//  GenerationEngine3VisualEvidenceAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Visual Evidence Assembly.
//  No Artistic Interpretation, Artwork Planning, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3VisualEvidenceAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-visual-evidence-assembly",
        artworkID: String = "artwork-visual-evidence-assembly",
        configID: String = "config-visual-evidence-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-visual-evidence-assembly")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-visual-evidence-assembly-1"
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
                detail: "Test fixture admission failed for Visual Evidence Assembly."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-visual-evidence-assembly-1"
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
        observationPassID: String = "obs-pass-visual-evidence-assembly-1",
        evidencePassID: String = "evidence-pass-visual-assembly-1"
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

    private func populateVisualEvidence(
        provider: some GenerationEngine3SourceProvider,
        into run: inout GenerationEngine3Run,
        observations: inout GenerationEngine3ObservationCollection,
        evidenceCollection: inout GenerationEngine3VisualEvidenceCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        observationPass: GenerationEngine3ObservationPassIdentity,
        evidencePass: GenerationEngine3VisualEvidencePassIdentity
    ) throws {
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
        XCTAssertTrue(
            try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Visual Evidence assembly

    func testVisualEvidenceAssemblyOrganisesEvidenceCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let collectionBefore = evidenceCollection

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful visual evidence assembly")
        }

        XCTAssertEqual(assembly.groupCount, 4)
        XCTAssertEqual(
            assembly.categories,
            GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories
        )
        XCTAssertEqual(assembly.evidenceCount, evidenceCollection.count)
        XCTAssertEqual(assembly.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
        XCTAssertEqual(assembly.observationPassIdentity, observationPass)
        XCTAssertEqual(assembly.evidencePassIdentity, evidencePass)

        // Organisation only — no new evidence, CAM facets/lifecycle unchanged.
        XCTAssertEqual(evidenceCollection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
    }

    func testVisualEvidenceGroupRejectsMismatchedCategory() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1")
        )
        let colour = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("colour.item"),
            category: .colour,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "colour-item"
        )

        XCTAssertThrowsError(
            try GenerationEngine3VisualEvidenceGroup(
                category: .structural,
                evidence: [colour]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .visualAnalysis)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Evidence grouping

    func testVisualEvidenceAssemblyGroupsByCategory() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        for group in assembly.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertEqual(
                group.evidence.map(\.category),
                Array(repeating: group.category, count: group.count)
            )
            XCTAssertEqual(
                group.evidence,
                evidenceCollection.evidence(in: group.category)
            )
        }
    }

    func testVisualEvidenceAssemblyRespectsConfiguredCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let policy = GenerationEngine3VisualEvidenceAssemblyPolicy(
            includedCategories: [.structural, .integrity],
            requiredCategories: [.structural, .integrity]
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            policy: policy,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.categories, [.structural, .integrity])
        XCTAssertEqual(
            assembly.evidenceCount,
            evidenceCollection.evidence(in: .structural).count
                + evidenceCollection.evidence(in: .integrity).count
        )
    }

    // MARK: - Deterministic ordering

    func testVisualEvidenceAssemblyOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(
            assembly.categories,
            GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories
        )

        for group in assembly.groups {
            XCTAssertEqual(group.evidence, group.evidence.sorted())
            XCTAssertEqual(
                group.evidence,
                evidenceCollection.evidence(in: group.category)
            )
        }

        // Flattened order is group order, then within-group collection order.
        var expected: [GenerationEngine3VisualEvidence] = []
        for category in assembly.categories {
            expected.append(contentsOf: evidenceCollection.evidence(in: category))
        }
        XCTAssertEqual(assembly.orderedEvidence, expected)
    }

    // MARK: - Source-evidence lineage

    func testVisualEvidenceAssemblyPreservesSourceEvidenceLineage() throws {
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

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertTrue(
            assembly.context.preservesObservationLineage(of: observationPass)
        )
        XCTAssertTrue(assembly.context.belongs(to: evidencePass))
        XCTAssertEqual(assembly.context, evidenceCollection.context)

        for item in assembly.orderedEvidence {
            XCTAssertEqual(item.context, evidenceCollection.context)
            XCTAssertTrue(item.context.preservesObservationLineage(of: observationPass))
            XCTAssertTrue(item.context.belongs(to: evidencePass))
        }

        // Domain evidence retains observation lineage; integrity retains
        // cross-domain source-evidence correlation already recorded.
        let structuralWithObservationLineage = assembly.orderedEvidence.filter {
            $0.category == .structural && $0.sourceObservationIdentifier != nil
        }
        XCTAssertFalse(structuralWithObservationLineage.isEmpty)
        XCTAssertFalse(evidenceCollection.evidence(in: .integrity).isEmpty)
    }

    // MARK: - Provenance preservation

    func testVisualEvidenceAssemblyPreservesProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let provenanceBefore = run.provenance
        let identityBefore = run.canonicalArtwork.identity

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(assembly.sourceIdentity, provider.sourceIdentity)
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)
        XCTAssertTrue(assembly.context.isLinked(to: provider.sourceIdentity))
        XCTAssertTrue(assembly.context.isOwnedBy(runIdentity: run.runIdentity))
    }

    // MARK: - Diagnostics

    func testVisualEvidenceAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let diagnosticsBefore = run.diagnostics.count

        _ = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .visualAnalysis)
        XCTAssertEqual(last.severity, .info)
        XCTAssertTrue(last.detail.contains("Visual evidence assembled"))
        XCTAssertEqual(
            last.metadata.entries["evidenceCount"],
            String(evidenceCollection.count)
        )
        XCTAssertEqual(last.metadata.entries["groupCount"], "4")
    }

    func testVisualEvidenceAssemblerRejectsMissingRequiredCategory() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        // Structural + colour + spatial only — no cross-domain integrity evidence.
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

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing integrity evidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("integrity"))
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.domain, .visualAnalysis)
    }

    func testVisualEvidenceAssemblerRejectsMismatchedEvidencePassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            evidencePassID: "evidence-pass-a"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-a")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched evidence pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
    }

    // MARK: - Repeatability

    func testVisualEvidenceAssemblyIsRepeatableForSameInputs() throws {
        var runA = makeRun(runID: "run-a")
        var diagnosticsA = makeCollector(for: runA)
        let providerA = try admit(&runA, diagnostics: &diagnosticsA, reference: "same-source")
        var observationsA = try makeObservationCollection(for: runA, passID: "obs-pass-same")
        var evidenceA = try makeEvidenceCollection(
            for: runA,
            observationPassID: "obs-pass-same",
            evidencePassID: "evidence-pass-same"
        )
        try populateVisualEvidence(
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
        try populateVisualEvidence(
            provider: providerB,
            into: &runB,
            observations: &observationsB,
            evidenceCollection: &evidenceB,
            diagnostics: &diagnosticsB,
            observationPass: GenerationEngine3ObservationPassIdentity("obs-pass-same"),
            evidencePass: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same")
        )

        let resultA = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceA,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runA,
            diagnostics: &diagnosticsA
        )
        let resultB = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceB,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-same"),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        let assemblyA = try XCTUnwrap(resultA.assembly)
        let assemblyB = try XCTUnwrap(resultB.assembly)

        XCTAssertEqual(assemblyA.categories, assemblyB.categories)
        XCTAssertEqual(assemblyA.evidenceCount, assemblyB.evidenceCount)
        XCTAssertEqual(
            assemblyA.orderedEvidence.map(\.identifier),
            assemblyB.orderedEvidence.map(\.identifier)
        )
        XCTAssertEqual(
            assemblyA.orderedEvidence.map(\.descriptor),
            assemblyB.orderedEvidence.map(\.descriptor)
        )
        XCTAssertEqual(
            assemblyA.orderedEvidence.map(\.category),
            assemblyB.orderedEvidence.map(\.category)
        )
        XCTAssertEqual(
            assemblyA.orderedEvidence.map(\.sourceObservationIdentifier),
            assemblyB.orderedEvidence.map(\.sourceObservationIdentifier)
        )
    }

    func testVisualEvidenceAssemblyPolicyOrganiseIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let policy = GenerationEngine3VisualEvidenceAssemblyPolicy.default
        let first = try policy.organise(collection: evidenceCollection)
        let second = try policy.organise(collection: evidenceCollection)

        XCTAssertEqual(first, second)
        XCTAssertEqual(
            first.map(\.category),
            GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories
        )
    }

    // MARK: - Codable

    func testVisualEvidenceAssemblyCodableRoundTrip() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-visual-evidence-assembly-1")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-visual-assembly-1")

        try populateVisualEvidence(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        let result = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let original = try XCTUnwrap(result.assembly)

        XCTAssertEqual(try roundTrip(original), original)
    }
}
