//
//  GenerationEngine3VisualAnalysisDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.5.7 — Visual Analysis domain validation.
//
//  Proves the implemented Visual Analysis pipeline (I3.5.1–I3.5.6)
//  satisfies VISUAL_ANALYSIS_ARCHITECTURE.md and VISUAL_EVIDENCE_MODEL.md.
//  No Artistic Interpretation, Artwork Planning, or generation behaviour is
//  exercised. No new Visual Analysis functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3VisualAnalysisDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-va-domain",
        artworkID: String = "artwork-va-domain",
        configID: String = "config-va-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-va-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "va-domain-source"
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
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected admission success."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-va-domain"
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
        observationPassID: String = "obs-pass-va-domain",
        evidencePassID: String = "evidence-pass-va-domain"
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

    /// Full Visual Analysis pipeline through assembly (observations + evidence analysers).
    private func runSuccessfulVisualAnalysis(
        reference: String = "va-domain-source",
        observationPassID: String = "obs-pass-va-domain",
        evidencePassID: String = "evidence-pass-va-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        provider: GenerationEngine3RasterSourceProvider,
        observations: GenerationEngine3ObservationCollection,
        evidenceCollection: GenerationEngine3VisualEvidenceCollection,
        structural: GenerationEngine3StructuralEvidenceAnalysis,
        colour: GenerationEngine3ColourEvidenceAnalysis,
        spatial: GenerationEngine3SpatialEvidenceAnalysis,
        crossDomain: GenerationEngine3CrossDomainEvidenceAnalysis,
        assembly: GenerationEngine3VisualEvidenceAssembly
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

        let structuralObs = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        guard structuralObs.isObserved else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected structural observation success."
            )
        }

        let colourObs = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        guard colourObs.isObserved else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected colour observation success."
            )
        }

        let spatialObs = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            observationPassIdentity: observationPass,
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        guard spatialObs.isObserved else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected spatial observation success."
            )
        }

        let structuralResult = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        guard case let .analysed(structural) = structuralResult else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected structural evidence analysis success."
            )
        }

        let colourResult = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        guard case let .analysed(colour) = colourResult else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected colour evidence analysis success."
            )
        }

        let spatialResult = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        guard case let .analysed(spatial) = spatialResult else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected spatial evidence analysis success."
            )
        }

        let crossDomainResult = try GenerationEngine3CrossDomainEvidenceAnalyser.analyse(
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )
        guard case let .analysed(crossDomain) = crossDomainResult else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected cross-domain evidence analysis success."
            )
        }

        let assemblyResult = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .visualAnalysis,
                kind: .contractUnmet,
                detail: "Visual Analysis domain validation expected visual evidence assembly success."
            )
        }

        return (
            provider,
            observations,
            evidenceCollection,
            structural,
            colour,
            spatial,
            crossDomain,
            assembly
        )
    }

    private func assertAuthorshipFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let authorshipSlots: [GenerationEngine3FacetSlot] = [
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
        for slot in authorshipSlots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Visual Analysis.",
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

    // MARK: - Full Visual Analysis pipeline

    func testSuccessfulVisualAnalysisPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulVisualAnalysis(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertAuthorshipFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.structural.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.colour.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.spatial.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.crossDomain.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.provider.sourceIdentity)

        XCTAssertEqual(
            pipeline.evidenceCollection.count,
            pipeline.structural.count
                + pipeline.colour.count
                + pipeline.spatial.count
                + pipeline.crossDomain.count
        )
        XCTAssertEqual(pipeline.assembly.evidenceCount, pipeline.evidenceCollection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
        XCTAssertEqual(
            pipeline.assembly.categories,
            GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories
        )
    }

    // MARK: - Visual Evidence Framework integrity (I3.5.1)

    func testVisualEvidenceFrameworkInvariants() throws {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-fw"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3VisualEvidence.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3VisualEvidenceCollection.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3VisualEvidenceContext.owningDomain, .visualAnalysis)

        XCTAssertEqual(
            GenerationEngine3VisualEvidenceCategory.allCases,
            [
                .structural, .colour, .spatial, .boundary, .continuity, .texture,
                .gradient, .saliency, .similarity, .hierarchical, .scale,
                .confidence, .integrity,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )

        var collection = GenerationEngine3VisualEvidenceCollection(context: context)
        let first = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("ev.b"),
            category: .colour,
            confidence: .weak,
            descriptor: "colour-b"
        )
        let second = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("ev.a"),
            category: .structural,
            confidence: .strong,
            descriptor: "structural-a"
        )

        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(collection.ordered.map(\.ordinal), [0, 1])
        XCTAssertEqual(
            collection.evidence(in: .structural).map(\.identifier),
            [GenerationEngine3VisualEvidenceIdentifier("ev.a")]
        )
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-fw")))
        XCTAssertTrue(context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-fw")))
        XCTAssertTrue(
            context.belongs(to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-fw"))
        )
        XCTAssertTrue(
            context.preservesObservationLineage(
                of: GenerationEngine3ObservationPassIdentity("obs-pass-fw")
            )
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3VisualEvidenceIdentifier("ev.a"),
                category: .spatial,
                confidence: .moderate,
                descriptor: "dup"
            )
        )
    }

    func testVisualEvidenceIdentityAndOrderingInvariants() {
        let context = GenerationEngine3VisualEvidenceContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-id"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-id")
        )

        let earlier = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("z-id"),
            category: .structural,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "earlier"
        )
        let later = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("a-id"),
            category: .colour,
            confidence: .strong,
            context: context,
            ordinal: 1,
            descriptor: "later"
        )
        let sameOrdinalLowerID = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("a-id"),
            category: .spatial,
            confidence: .weak,
            context: context,
            ordinal: 2,
            descriptor: "tie-a"
        )
        let sameOrdinalHigherID = GenerationEngine3VisualEvidence(
            identifier: GenerationEngine3VisualEvidenceIdentifier("b-id"),
            category: .integrity,
            confidence: .ambiguous,
            context: context,
            ordinal: 2,
            descriptor: "tie-b"
        )

        XCTAssertTrue(earlier < later)
        XCTAssertTrue(sameOrdinalLowerID < sameOrdinalHigherID)
        XCTAssertEqual(
            GenerationEngine3VisualEvidenceIdentifier("same"),
            GenerationEngine3VisualEvidenceIdentifier("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3VisualEvidenceIdentifier("same"),
            GenerationEngine3VisualEvidenceIdentifier("other")
        )
    }

    // MARK: - Ownership boundaries

    func testVisualAnalysisOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3StructuralEvidenceAnalyser.domain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3ColourEvidenceAnalyser.domain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3SpatialEvidenceAnalyser.domain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3CrossDomainEvidenceAnalyser.domain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3VisualEvidenceAssembler.domain, .visualAnalysis)

        XCTAssertEqual(GenerationEngine3StructuralEvidence.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3ColourEvidence.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3SpatialEvidence.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3CrossDomainEvidence.owningDomain, .visualAnalysis)
        XCTAssertEqual(GenerationEngine3VisualEvidenceAssembly.owningDomain, .visualAnalysis)

        // Visual Analysis produces evidence under Scene Understanding facet ownership;
        // it must not write authorship facets.
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .sceneUnderstanding),
            [.sceneUnderstanding]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sceneUnderstanding,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artisticIntent,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artworkPlan,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .regionDesign,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paletteDesign,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sourceIdentity,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .labelPlan,
                by: .visualAnalysis
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .visualAnalysis
            )
        )
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProduceArtisticFindingsPlansOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-va-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-va-domain")

        try populateAfterAdmission(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )
        let assemblyResult = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(assemblyResult.assembly)

        // Assembly organises Visual Evidence only — not Artistic Findings or plans.
        XCTAssertFalse(assembly.groups.isEmpty)
        XCTAssertTrue(
            assembly.orderedEvidence.allSatisfy { evidence in
                GenerationEngine3VisualEvidenceCategory.allCases.contains(evidence.category)
            }
        )
        XCTAssertEqual(
            Set(assembly.categories),
            Set(GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories)
        )

        // Visual Analysis must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertAuthorshipFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        // Artwork Plan / Artistic Intent / Region / Publication slots remain absent.
        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.sceneUnderstanding.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    private func populateAfterAdmission(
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

    // MARK: - Provenance preservation

    func testVisualAnalysisPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulVisualAnalysis(
            reference: "prov-source",
            observationPassID: "obs-pass-prov",
            evidencePassID: "evidence-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.provider.sourceIdentity)

        let expectedContext = pipeline.evidenceCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        for evidence in pipeline.assembly.orderedEvidence {
            XCTAssertEqual(evidence.context, expectedContext)
            XCTAssertTrue(evidence.context.isLinked(to: pipeline.provider.sourceIdentity))
            XCTAssertTrue(evidence.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                evidence.context.belongs(
                    to: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-prov")
                )
            )
            XCTAssertTrue(
                evidence.context.preservesObservationLineage(
                    of: GenerationEngine3ObservationPassIdentity("obs-pass-prov")
                )
            )
        }
    }

    // MARK: - Evidence lineage

    func testVisualEvidencePreservesSourceObservationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulVisualAnalysis(into: &run, diagnostics: &diagnostics)

        for item in pipeline.structural.structuralEvidence {
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(pipeline.observations.contains(identifier: sourceID))
        }

        for item in pipeline.colour.colourEvidence {
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(pipeline.observations.contains(identifier: sourceID))
        }

        for item in pipeline.spatial.spatialEvidence {
            let sourceID = try XCTUnwrap(item.sourceObservationIdentifier)
            XCTAssertTrue(pipeline.observations.contains(identifier: sourceID))
        }

        // Cross-domain evidence preserves source-evidence identifiers into prior domain evidence.
        XCTAssertFalse(pipeline.crossDomain.crossDomainEvidence.isEmpty)
        XCTAssertTrue(
            pipeline.crossDomain.crossDomainEvidence.allSatisfy { $0.evidence.category == .integrity }
        )
        for item in pipeline.crossDomain.crossDomainEvidence {
            XCTAssertFalse(item.sourceEvidenceIdentifiers.isEmpty)
            for sourceEvidenceID in item.sourceEvidenceIdentifiers {
                XCTAssertTrue(pipeline.evidenceCollection.contains(identifier: sourceEvidenceID))
            }
        }
        XCTAssertEqual(
            pipeline.crossDomain.observationPassIdentity,
            GenerationEngine3ObservationPassIdentity("obs-pass-va-domain")
        )
    }

    // MARK: - Evidence grouping & assembly

    func testVisualEvidenceAssemblyGroupsAndOrdersEvidenceDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulVisualAnalysis(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.categories,
            [.structural, .colour, .spatial, .integrity]
        )

        for group in pipeline.assembly.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertEqual(
                Set(group.evidence.map(\.category)),
                [group.category]
            )
            XCTAssertEqual(
                group.evidence,
                pipeline.evidenceCollection.evidence(in: group.category)
            )
        }

        var expectedFlat: [GenerationEngine3VisualEvidence] = []
        for category in GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories {
            expectedFlat.append(contentsOf: pipeline.evidenceCollection.evidence(in: category))
        }
        XCTAssertEqual(
            pipeline.assembly.orderedEvidence.map(\.identifier),
            expectedFlat.map(\.identifier)
        )
    }

    // MARK: - Diagnostics consistency

    func testVisualAnalysisPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulVisualAnalysis(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let vaDiagnostics = run.diagnostics.filter { $0.domain == .visualAnalysis }
        XCTAssertGreaterThanOrEqual(vaDiagnostics.count, 5)

        XCTAssertTrue(vaDiagnostics.contains { $0.detail.contains("Structural evidence analysed") })
        XCTAssertTrue(vaDiagnostics.contains { $0.detail.contains("Colour evidence analysed") })
        XCTAssertTrue(vaDiagnostics.contains { $0.detail.contains("Spatial evidence analysed") })
        XCTAssertTrue(vaDiagnostics.contains { $0.detail.contains("Cross-domain evidence analysed") })
        XCTAssertTrue(vaDiagnostics.contains { $0.detail.contains("Visual evidence assembled") })
        XCTAssertTrue(vaDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(vaDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(vaDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Visual Analysis

    func testDeterministicVisualAnalysisPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-va", configID: "config-det-va")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulVisualAnalysis(
                reference: "deterministic-va",
                observationPassID: "obs-pass-det-va",
                evidencePassID: "evidence-pass-det-va",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return VisualAnalysisDeterminismSnapshot(
                structuralIdentifiers: pipeline.structural.evidence.map(\.identifier),
                colourIdentifiers: pipeline.colour.evidence.map(\.identifier),
                spatialIdentifiers: pipeline.spatial.evidence.map(\.identifier),
                crossDomainIdentifiers: pipeline.crossDomain.evidence.map(\.identifier),
                assemblyCategories: pipeline.assembly.categories,
                assemblyIdentifiers: pipeline.assembly.orderedEvidence.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedEvidence.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedEvidence.map(\.ordinal),
                collectionCount: pipeline.evidenceCollection.count,
                lifecycleStage: run.lifecycleStage,
                sceneUnderstandingPresence: run.canonicalArtwork.facetPresence(for: .sceneUnderstanding),
                artisticIntentPresence: run.canonicalArtwork.facetPresence(for: .artisticIntent)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Visual Analysis determinism checks.
    nonisolated private struct VisualAnalysisDeterminismSnapshot: Equatable, Sendable {
        let structuralIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
        let colourIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
        let spatialIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
        let crossDomainIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
        let assemblyCategories: [GenerationEngine3VisualEvidenceCategory]
        let assemblyIdentifiers: [GenerationEngine3VisualEvidenceIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let collectionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let sceneUnderstandingPresence: GenerationEngine3FacetPresence
        let artisticIntentPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testVisualAnalysisFailsClosedOnMismatchedEvidencePassIdentity() throws {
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

        XCTAssertTrue(
            try GenerationEngine3StructuralObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-b"),
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched evidence pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(evidenceCollection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    func testVisualEvidenceAssemblyFailsClosedWhenEvidenceDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-va-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-va-domain")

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

        let assembly = try GenerationEngine3VisualEvidenceAssembler.assemble(
            collection: evidenceCollection,
            evidencePassIdentity: evidencePass,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(assembly.isAssembled)
        XCTAssertEqual(assembly.error?.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.5.1 – I3.5.6

    func testRegressionI351VisualEvidenceFramework() throws {
        let context = try GenerationEngine3VisualEvidenceContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i351"),
                runIdentity: GenerationEngine3RunIdentity("run-i351"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i351"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i351")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i351"),
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-pass-i351"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i351")
        )
        var collection = GenerationEngine3VisualEvidenceCollection(context: context)
        let evidence = try collection.record(
            identifier: GenerationEngine3VisualEvidenceIdentifier("framework.structural"),
            category: .structural,
            confidence: .moderate,
            descriptor: "framework-structural",
            sourceObservationIdentifier: GenerationEngine3ObservationIdentifier("obs.structural")
        )

        XCTAssertEqual(evidence.category, .structural)
        XCTAssertEqual(evidence.confidence, .moderate)
        XCTAssertEqual(evidence.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, evidence.identifier)
        XCTAssertEqual(
            evidence.sourceObservationIdentifier,
            GenerationEngine3ObservationIdentifier("obs.structural")
        )
    }

    func testRegressionI352StructuralEvidenceAnalysis() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i352")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i352")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i352",
            evidencePassID: "evidence-pass-i352"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i352")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i352")

        XCTAssertTrue(
            try GenerationEngine3StructuralObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )

        let result = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        let analysis = try XCTUnwrap(result.analysis)
        XCTAssertFalse(analysis.isEmpty)
        XCTAssertTrue(analysis.structuralEvidence.allSatisfy { $0.evidence.category == .structural })
        XCTAssertEqual(
            evidenceCollection.evidence(in: .structural).count,
            analysis.structuralEvidence.count
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sceneUnderstanding), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artisticIntent), .absent)
    }

    func testRegressionI353ColourEvidenceAnalysis() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i353")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i353")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i353",
            evidencePassID: "evidence-pass-i353"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i353")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i353")

        XCTAssertTrue(
            try GenerationEngine3ColourObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )

        let result = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        let analysis = try XCTUnwrap(result.analysis)
        XCTAssertFalse(analysis.isEmpty)
        XCTAssertTrue(analysis.colourEvidence.allSatisfy { $0.evidence.category == .colour })
        XCTAssertEqual(
            evidenceCollection.evidence(in: .colour).count,
            analysis.colourEvidence.count
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI354SpatialEvidenceAnalysis() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i354")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i354")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i354",
            evidencePassID: "evidence-pass-i354"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i354")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i354")

        XCTAssertTrue(
            try GenerationEngine3SpatialObserver.observe(
                provider: provider,
                observationPassIdentity: observationPass,
                into: &run,
                collection: &observations,
                diagnostics: &diagnostics
            ).isObserved
        )

        let result = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: evidencePass,
            into: &run,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics
        )

        let analysis = try XCTUnwrap(result.analysis)
        XCTAssertFalse(analysis.isEmpty)
        XCTAssertTrue(analysis.spatialEvidence.allSatisfy { $0.evidence.category == .spatial })
        XCTAssertEqual(
            evidenceCollection.evidence(in: .spatial).count,
            analysis.spatialEvidence.count
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        assertLifecycleRemainsAdmitted(run)
    }

    func testRegressionI355CrossDomainEvidenceAnalysis() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics, reference: "i355")
        var observations = try makeObservationCollection(for: run, passID: "obs-pass-i355")
        var evidenceCollection = try makeEvidenceCollection(
            for: run,
            observationPassID: "obs-pass-i355",
            evidencePassID: "evidence-pass-i355"
        )
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-i355")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-i355")

        try populateAfterAdmission(
            provider: provider,
            into: &run,
            observations: &observations,
            evidenceCollection: &evidenceCollection,
            diagnostics: &diagnostics,
            observationPass: observationPass,
            evidencePass: evidencePass
        )

        XCTAssertFalse(evidenceCollection.evidence(in: .integrity).isEmpty)
        XCTAssertTrue(
            evidenceCollection.evidence(in: .integrity).allSatisfy { $0.category == .integrity }
        )
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    func testRegressionI356VisualEvidenceAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulVisualAnalysis(
            reference: "i356",
            observationPassID: "obs-pass-i356",
            evidencePassID: "evidence-pass-i356",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3VisualEvidenceAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
        XCTAssertEqual(
            pipeline.assembly.categories,
            GenerationEngine3VisualEvidenceAssemblyPolicy.visualEvidenceDomainCategories
        )
        assertLifecycleRemainsAdmitted(run)
        assertAuthorshipFacetsAbsent(on: run)
    }

    // MARK: - Evidence domain category bindings

    func testEvidenceDomainCategoryBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulVisualAnalysis(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.structural.evidence.allSatisfy { $0.category == .structural }
        )
        XCTAssertTrue(
            pipeline.colour.evidence.allSatisfy { $0.category == .colour }
        )
        XCTAssertTrue(
            pipeline.spatial.evidence.allSatisfy { $0.category == .spatial }
        )
        XCTAssertTrue(
            pipeline.crossDomain.evidence.allSatisfy { $0.category == .integrity }
        )
    }
}
