//
//  GenerationEngine3ArtisticInterpretationDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.6.6 — Artistic Interpretation domain validation.
//
//  Proves the implemented Artistic Interpretation pipeline (I3.6.1–I3.6.5)
//  satisfies ARTISTIC_INTERPRETATION_ARCHITECTURE.md. No Artwork Planning,
//  Artwork Authoring, or generation behaviour is exercised. No new Artistic
//  Interpretation functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtisticInterpretationDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-ai-domain",
        artworkID: String = "artwork-ai-domain",
        configID: String = "config-ai-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-ai-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "ai-domain-source"
    ) throws -> GenerationEngine3RasterSourceProvider {
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: GenerationEngine3SourceDescriptor(
                sourceReference: reference,
                sourceKind: .rasterImage
            ),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Interpretation domain validation expected admission success."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-ai-domain"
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
        observationPassID: String = "obs-pass-ai-domain",
        evidencePassID: String = "evidence-pass-ai-domain"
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
        interpretationPassID: String = "interpretation-pass-ai-domain"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    /// Full Artistic Interpretation pipeline through intent assembly.
    private func runSuccessfulArtisticInterpretation(
        reference: String = "ai-domain-source",
        observationPassID: String = "obs-pass-ai-domain",
        evidencePassID: String = "evidence-pass-ai-domain",
        interpretationPassID: String = "interpretation-pass-ai-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        provider: GenerationEngine3RasterSourceProvider,
        evidenceCollection: GenerationEngine3VisualEvidenceCollection,
        findings: GenerationEngine3ArtisticFindingCollection,
        structural: GenerationEngine3StructuralInterpretation,
        colour: GenerationEngine3ColourInterpretation,
        spatial: GenerationEngine3SpatialInterpretation,
        assembly: GenerationEngine3ArtisticIntentAssembly
    ) {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: observationPassID,
            evidencePassID: evidencePassID
        )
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

        let structuralResult = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )
        guard case let .interpreted(structural) = structuralResult else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Interpretation domain validation expected structural interpretation success."
            )
        }

        let colourResult = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )
        guard case let .interpreted(colour) = colourResult else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Interpretation domain validation expected colour interpretation success."
            )
        }

        let spatialResult = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )
        guard case let .interpreted(spatial) = spatialResult else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Interpretation domain validation expected spatial interpretation success."
            )
        }

        let assemblyResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Artistic Interpretation domain validation expected artistic intent assembly success."
            )
        }

        return (
            provider,
            evidenceCollection,
            findings,
            structural,
            colour,
            spatial,
            assembly
        )
    }

    private func assertPostInterpretationFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // Artistic Intent Assembly organises findings into Intent values without
        // writing CAM facets or advancing lifecycle (I3.6.5 contract).
        let slots: [GenerationEngine3FacetSlot] = [
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in slots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Artistic Interpretation.",
                file: file,
                line: line
            )
        }
    }

    private func assertLifecycleRemainsAdmitted(
        _ run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(run.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .understood, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .interpreted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .planned, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .constructed, file: file, line: line)
    }

    // MARK: - Full Artistic Interpretation pipeline

    func testSuccessfulArtisticInterpretationPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulArtisticInterpretation(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostInterpretationFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.structural.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.colour.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.spatial.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.provider.sourceIdentity)

        XCTAssertEqual(
            pipeline.findings.count,
            pipeline.structural.count + pipeline.colour.count + pipeline.spatial.count
        )
        XCTAssertEqual(pipeline.assembly.findingCount, pipeline.findings.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtisticIntentAssemblyPolicy.artisticInterpretationDomainGroups
        )
    }

    // MARK: - Artistic Findings Framework integrity (I3.6.1)

    func testArtisticFindingsFrameworkInvariants() throws {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-fw"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3ArtisticFinding.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticFindingCollection.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticFindingContext.owningDomain, .artisticInterpretation)

        XCTAssertEqual(
            GenerationEngine3ArtisticFindingCategory.allCases,
            [
                .significance, .preservation, .simplification, .detail,
                .structuralImportance, .emphasis, .fidelity, .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3ArtisticFindingConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )

        var collection = GenerationEngine3ArtisticFindingCollection(context: context)
        let first = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding.b"),
            category: .preservation,
            confidence: .weak,
            descriptor: "structuralFinding.preservationPriority:token-b",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-b")
        )
        let second = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding.a"),
            category: .significance,
            confidence: .strong,
            descriptor: "colourFinding.colourImportance:token-a",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-a")
        )

        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(collection.ordered.map(\.ordinal), [0, 1])
        XCTAssertEqual(
            collection.findings(in: .significance).map(\.identifier),
            [GenerationEngine3ArtisticFindingIdentifier("finding.a")]
        )
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-fw")))
        XCTAssertTrue(context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-fw")))
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-fw")
            )
        )
        XCTAssertTrue(
            context.preservesEvidenceLineage(
                of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-fw")
            )
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3ArtisticFindingIdentifier("finding.a"),
                category: .emphasis,
                confidence: .moderate,
                descriptor: "dup"
            )
        )
    }

    func testArtisticFindingIdentityCategoriesContextAndConfidence() {
        let context = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-id"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-id")
        )

        let earlier = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("z-id"),
            category: .significance,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "earlier"
        )
        let later = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("a-id"),
            category: .preservation,
            confidence: .strong,
            context: context,
            ordinal: 1,
            descriptor: "later"
        )
        let sameOrdinalLowerID = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("a-id"),
            category: .emphasis,
            confidence: .weak,
            context: context,
            ordinal: 2,
            descriptor: "tie-a"
        )
        let sameOrdinalHigherID = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("b-id"),
            category: .confidence,
            confidence: .ambiguous,
            context: context,
            ordinal: 2,
            descriptor: "tie-b"
        )

        XCTAssertTrue(earlier < later)
        XCTAssertTrue(sameOrdinalLowerID < sameOrdinalHigherID)
        XCTAssertEqual(
            GenerationEngine3ArtisticFindingIdentifier("same"),
            GenerationEngine3ArtisticFindingIdentifier("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtisticFindingIdentifier("same"),
            GenerationEngine3ArtisticFindingIdentifier("other")
        )
        XCTAssertEqual(earlier.context, context)
        XCTAssertEqual(earlier.confidence, .moderate)
        XCTAssertEqual(later.category, .preservation)
    }

    // MARK: - Ownership boundaries

    func testArtisticInterpretationOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3StructuralInterpreter.domain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ColourInterpreter.domain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3SpatialInterpreter.domain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticIntentAssembler.domain, .artisticInterpretation)

        XCTAssertEqual(GenerationEngine3StructuralFinding.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ColourFinding.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3SpatialFinding.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticIntent.owningDomain, .artisticInterpretation)
        XCTAssertEqual(GenerationEngine3ArtisticIntentAssembly.owningDomain, .artisticInterpretation)

        // Artistic Interpretation owns Artistic Intent; must not write later facets.
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .artisticIntent),
            [.artisticInterpretation]
        )
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artisticIntent,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artworkPlan,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .regionDesign,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .geometry,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paletteDesign,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paintabilityFindings,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .labelPlan,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sourceIdentity,
                by: .artisticInterpretation
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sceneUnderstanding,
                by: .artisticInterpretation
            )
        )
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProducePlansRegionsGeometryOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-ai-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-ai-domain")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-ai-domain")

        try populateEvidenceAfterAdmission(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        var findings = makeFindingCollection(for: evidenceCollection)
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
        let assemblyResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(assemblyResult.assembly)

        // Assembly organises Artistic Findings into Intent — not plans or regions.
        XCTAssertFalse(assembly.intent.groups.isEmpty)
        XCTAssertTrue(
            assembly.orderedFindings.allSatisfy { finding in
                GenerationEngine3ArtisticFindingCategory.allCases.contains(finding.category)
            }
        )
        XCTAssertEqual(
            Set(assembly.kinds),
            Set(GenerationEngine3ArtisticIntentAssemblyPolicy.artisticInterpretationDomainGroups)
        )

        // Artistic Interpretation must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostInterpretationFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    private func populateEvidenceAfterAdmission(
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
    }

    // MARK: - Provenance preservation

    func testArtisticInterpretationPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulArtisticInterpretation(
            reference: "prov-source",
            observationPassID: "obs-pass-prov",
            evidencePassID: "evidence-pass-prov",
            interpretationPassID: "interpretation-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.provider.sourceIdentity)

        let expectedContext = pipeline.findings.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.intent.context, expectedContext)
        for finding in pipeline.assembly.orderedFindings {
            XCTAssertEqual(finding.context, expectedContext)
            XCTAssertTrue(finding.context.isLinked(to: pipeline.provider.sourceIdentity))
            XCTAssertTrue(finding.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                finding.context.belongs(
                    to: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-prov")
                )
            )
            XCTAssertTrue(
                finding.context.preservesEvidenceLineage(
                    of: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-prov")
                )
            )
        }
    }

    // MARK: - Artistic Finding lineage

    func testArtisticFindingsPreserveVisualEvidenceLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtisticInterpretation(into: &run, diagnostics: &diagnostics)

        let evidenceIDs = Set(pipeline.evidenceCollection.ordered.map(\.identifier))

        for item in pipeline.structural.structuralFindings {
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(evidenceIDs.contains(sourceID))
            XCTAssertEqual(
                try XCTUnwrap(pipeline.evidenceCollection.evidence(for: sourceID)).category,
                .structural
            )
        }

        for item in pipeline.colour.colourFindings {
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(evidenceIDs.contains(sourceID))
            XCTAssertEqual(
                try XCTUnwrap(pipeline.evidenceCollection.evidence(for: sourceID)).category,
                .colour
            )
        }

        for item in pipeline.spatial.spatialFindings {
            let sourceID = try XCTUnwrap(item.sourceEvidenceIdentifier)
            XCTAssertTrue(evidenceIDs.contains(sourceID))
            XCTAssertEqual(
                try XCTUnwrap(pipeline.evidenceCollection.evidence(for: sourceID)).category,
                .spatial
            )
        }

        for finding in pipeline.assembly.orderedFindings {
            let sourceID = try XCTUnwrap(finding.sourceEvidenceIdentifier)
            XCTAssertTrue(evidenceIDs.contains(sourceID))
        }
    }

    // MARK: - Artistic Intent integrity & grouping

    func testArtisticIntentAssemblyGroupsAndOrdersInterpretationDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtisticInterpretation(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [.structural, .colour, .spatial]
        )

        for group in pipeline.assembly.intent.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertTrue(
                group.findings.allSatisfy {
                    GenerationEngine3ArtisticIntentGroupKind.classifying($0) == group.kind
                }
            )
            XCTAssertEqual(group.findings, group.findings.sorted())
        }

        let structural = pipeline.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .structural
        }
        let colour = pipeline.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .colour
        }
        let spatial = pipeline.findings.ordered.filter {
            GenerationEngine3ArtisticIntentGroupKind.classifying($0) == .spatial
        }
        XCTAssertEqual(
            pipeline.assembly.orderedFindings.map(\.identifier),
            (structural + colour + spatial).map(\.identifier)
        )
        XCTAssertEqual(pipeline.assembly.intent.findingCount, pipeline.findings.count)
    }

    func testAggregateInterpretationConfidenceIsWeakestFindingConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtisticInterpretation(into: &run, diagnostics: &diagnostics)

        let confidences = pipeline.assembly.orderedFindings.map(\.confidence)
        XCTAssertFalse(confidences.isEmpty)

        let expected = try GenerationEngine3ArtisticIntentAssemblyPolicy.interpretationConfidence(
            from: pipeline.assembly.orderedFindings
        )
        XCTAssertEqual(pipeline.assembly.interpretationConfidence, expected)
        XCTAssertEqual(pipeline.assembly.intent.interpretationConfidence, expected)

        // Weakest-wins: assembled confidence is never stronger than any member.
        let ranks: [GenerationEngine3ArtisticFindingConfidence: Int] = [
            .strong: 0, .moderate: 1, .weak: 2, .ambiguous: 3, .conflicting: 4,
        ]
        let assembledRank = try XCTUnwrap(ranks[pipeline.assembly.interpretationConfidence])
        for confidence in confidences {
            let memberRank = try XCTUnwrap(ranks[confidence])
            XCTAssertGreaterThanOrEqual(assembledRank, memberRank)
        }
    }

    // MARK: - Diagnostics consistency

    func testArtisticInterpretationPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulArtisticInterpretation(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let aiDiagnostics = run.diagnostics.filter { $0.domain == .artisticInterpretation }
        XCTAssertGreaterThanOrEqual(aiDiagnostics.count, 4)

        XCTAssertTrue(aiDiagnostics.contains { $0.detail.contains("Structural interpretation complete") })
        XCTAssertTrue(aiDiagnostics.contains { $0.detail.contains("Colour interpretation complete") })
        XCTAssertTrue(aiDiagnostics.contains { $0.detail.contains("Spatial interpretation complete") })
        XCTAssertTrue(aiDiagnostics.contains { $0.detail.contains("Artistic intent assembled") })
        XCTAssertTrue(aiDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(aiDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(aiDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Artistic Interpretation

    func testDeterministicArtisticInterpretationPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-ai", configID: "config-det-ai")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulArtisticInterpretation(
                reference: "deterministic-ai",
                observationPassID: "obs-pass-det-ai",
                evidencePassID: "evidence-pass-det-ai",
                interpretationPassID: "interpretation-pass-det-ai",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return ArtisticInterpretationDeterminismSnapshot(
                structuralIdentifiers: pipeline.structural.findings.map(\.identifier),
                colourIdentifiers: pipeline.colour.findings.map(\.identifier),
                spatialIdentifiers: pipeline.spatial.findings.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedFindings.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedFindings.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedFindings.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedFindings.map(\.category),
                interpretationConfidence: pipeline.assembly.interpretationConfidence,
                findingCount: pipeline.findings.count,
                lifecycleStage: run.lifecycleStage,
                artisticIntentPresence: run.canonicalArtwork.facetPresence(for: .artisticIntent),
                artworkPlanPresence: run.canonicalArtwork.facetPresence(for: .artworkPlan),
                regionDesignPresence: run.canonicalArtwork.facetPresence(for: .regionDesign)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Artistic Interpretation determinism checks.
    nonisolated private struct ArtisticInterpretationDeterminismSnapshot: Equatable, Sendable {
        let structuralIdentifiers: [GenerationEngine3ArtisticFindingIdentifier]
        let colourIdentifiers: [GenerationEngine3ArtisticFindingIdentifier]
        let spatialIdentifiers: [GenerationEngine3ArtisticFindingIdentifier]
        let assemblyKinds: [GenerationEngine3ArtisticIntentGroupKind]
        let assemblyIdentifiers: [GenerationEngine3ArtisticFindingIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3ArtisticFindingCategory]
        let interpretationConfidence: GenerationEngine3ArtisticFindingConfidence
        let findingCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let artisticIntentPresence: GenerationEngine3FacetPresence
        let artworkPlanPresence: GenerationEngine3FacetPresence
        let regionDesignPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testArtisticInterpretationFailsClosedOnMismatchedInterpretationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-a")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-a",
            evidencePassID: "evidence-pass-a"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-a")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-a")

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
            try GenerationEngine3StructuralEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )

        var findings = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-a"
        )
        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-b"),
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched interpretation pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(findings.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertPostInterpretationFacetsAbsent(on: run)
    }

    func testArtisticIntentAssemblyFailsClosedWhenInterpretationDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-ai-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-ai-domain")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-ai-domain")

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
            try GenerationEngine3StructuralEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )

        var findings = makeFindingCollection(for: evidenceCollection)
        XCTAssertTrue(
            try GenerationEngine3StructuralInterpreter.interpret(
                evidence: evidenceCollection,
                interpretationPassIdentity: interpretationPass,
                into: &run,
                findingCollection: &findings,
                diagnostics: &diagnostics
            ).isInterpreted
        )

        let assembly = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(assembly.isAssembled)
        XCTAssertEqual(assembly.error?.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostInterpretationFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.6.1 – I3.6.5

    func testRegressionI361ArtisticFindingsFramework() throws {
        let context = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i361"),
                runIdentity: GenerationEngine3RunIdentity("run-i361"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i361"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i361")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i361"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i361"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i361")
        )
        var collection = GenerationEngine3ArtisticFindingCollection(context: context)
        let finding = try collection.record(
            identifier: GenerationEngine3ArtisticFindingIdentifier("framework.preservation"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "structuralFinding.preservationPriority:framework",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence.structural")
        )

        XCTAssertEqual(finding.category, .preservation)
        XCTAssertEqual(finding.confidence, .moderate)
        XCTAssertEqual(finding.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, finding.identifier)
        XCTAssertEqual(
            finding.sourceEvidenceIdentifier,
            GenerationEngine3VisualEvidenceIdentifier("evidence.structural")
        )
    }

    func testRegressionI362StructuralInterpretation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i362")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i362")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i362",
            evidencePassID: "evidence-pass-i362"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i362")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i362")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i362")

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
            try GenerationEngine3StructuralEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )

        var findings = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-i362"
        )
        let result = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )

        let interpretation = try XCTUnwrap(result.interpretation)
        XCTAssertFalse(interpretation.isEmpty)
        XCTAssertTrue(
            interpretation.structuralFindings.allSatisfy {
                $0.finding.descriptor.hasPrefix("structuralFinding.")
            }
        )
        XCTAssertEqual(findings.count, interpretation.count)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testRegressionI363ColourInterpretation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i363")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i363")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i363",
            evidencePassID: "evidence-pass-i363"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i363")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i363")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i363")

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
            try GenerationEngine3ColourEvidenceAnalyser.analyse(
                observations: observations,
                evidencePassIdentity: evidencePass,
                into: &run,
                evidenceCollection: &evidenceCollection,
                diagnostics: &diagnostics
            ).isAnalysed
        )

        var findings = makeFindingCollection(
            for: evidenceCollection,
            interpretationPassID: "interpretation-pass-i363"
        )
        let result = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )

        let interpretation = try XCTUnwrap(result.interpretation)
        XCTAssertFalse(interpretation.isEmpty)
        XCTAssertTrue(
            interpretation.colourFindings.allSatisfy {
                $0.finding.descriptor.hasPrefix("colourFinding.")
            }
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI364SpatialInterpretation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i364")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i364")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i364",
            evidencePassID: "evidence-pass-i364"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i364")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i364")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i364")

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
            interpretationPassID: "interpretation-pass-i364"
        )
        let result = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidenceCollection,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            findingCollection: &findings,
            diagnostics: &diagnostics
        )

        let interpretation = try XCTUnwrap(result.interpretation)
        XCTAssertFalse(interpretation.isEmpty)
        XCTAssertTrue(
            interpretation.spatialFindings.allSatisfy {
                $0.finding.descriptor.hasPrefix("spatialFinding.")
            }
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI365ArtisticIntentAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtisticInterpretation(
            reference: "i365",
            observationPassID: "obs-pass-i365",
            evidencePassID: "evidence-pass-i365",
            interpretationPassID: "interpretation-pass-i365",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3ArtisticIntentAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtisticIntentAssemblyPolicy.artisticInterpretationDomainGroups
        )
        XCTAssertFalse(pipeline.assembly.intent.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.interpretationConfidence,
            pipeline.assembly.intent.interpretationConfidence
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostInterpretationFacetsAbsent(on: run)
    }

    // MARK: - Interpretation domain bindings

    func testInterpretationDomainFindingBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtisticInterpretation(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.structural.structuralFindings.allSatisfy {
                GenerationEngine3ArtisticIntentGroupKind.classifying($0.finding) == .structural
            }
        )
        XCTAssertTrue(
            pipeline.colour.colourFindings.allSatisfy {
                GenerationEngine3ArtisticIntentGroupKind.classifying($0.finding) == .colour
            }
        )
        XCTAssertTrue(
            pipeline.spatial.spatialFindings.allSatisfy {
                GenerationEngine3ArtisticIntentGroupKind.classifying($0.finding) == .spatial
            }
        )
        XCTAssertEqual(GenerationEngine3StructuralFindingKind.allCases.count, 6)
        XCTAssertEqual(GenerationEngine3ColourFindingKind.allCases.count, 7)
        XCTAssertEqual(GenerationEngine3SpatialFindingKind.allCases.count, 8)
    }
}
