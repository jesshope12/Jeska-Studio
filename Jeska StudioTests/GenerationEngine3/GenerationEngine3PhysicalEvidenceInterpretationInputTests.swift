//
//  GenerationEngine3PhysicalEvidenceInterpretationInputTests.swift
//  Jeska StudioTests
//
//  E3.74L.5A — read-only colour-addressed evidence index at Artistic Interpretation.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PhysicalEvidenceInterpretationInputTests: XCTestCase {
    func testRegistryRemainsThreeVerifiedRegionFeatures() {
        let entries = GenerationEngine3ColourAddressedFeatureRegistry.entries
        XCTAssertEqual(
            entries.map(\.feature.featureIdentifier),
            ["regionPixelCount", "regionBoundingBoxWidth", "regionBoundingBoxHeight"]
        )
        XCTAssertEqual(entries.count, 3)
        for entry in entries {
            XCTAssertEqual(entry.permittedScopes, [.region])
            XCTAssertEqual(entry.certainty, .verified)
        }
    }

    func testEmptyRecordsProduceAValidEvidenceIndex() throws {
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: GenerationEngine3RunIdentity("empty-index-run"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("empty-index-config"),
            sourceIdentity: GenerationEngine3SourceIdentity("empty-index-source")
        )
        XCTAssertTrue(index.isEmpty)
        XCTAssertEqual(index.count, 0)
        XCTAssertEqual(index.records, [])
        XCTAssertEqual(index.context.runIdentity, GenerationEngine3RunIdentity("empty-index-run"))
    }

    func testSemanticCompositionOmittingTheIndexMatchesAnEmptyMatchingIndex() throws {
        let omitted = try GenerationEngine3RuntimeComposer.compose(
            descriptor: semanticDescriptor,
            provider: semanticProvider,
            run: semanticRun,
            passIdentities: semanticPasses
        )
        let explicitNil = try GenerationEngine3RuntimeComposer.compose(
            descriptor: semanticDescriptor,
            provider: semanticProvider,
            run: semanticRun,
            passIdentities: semanticPasses,
            colourAddressedEvidence: nil
        )
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: semanticRun.runIdentity,
            configurationIdentity: semanticRun.configuration.identity,
            sourceIdentity: semanticDescriptor.derivedSourceIdentity
        )
        XCTAssertTrue(index.isEmpty)
        let supplied = try GenerationEngine3RuntimeComposer.compose(
            descriptor: semanticDescriptor,
            provider: semanticProvider,
            run: semanticRun,
            passIdentities: semanticPasses,
            colourAddressedEvidence: index
        )

        XCTAssertEqual(omitted.artisticIntent, explicitNil.artisticIntent)
        XCTAssertEqual(omitted.artisticIntent, supplied.artisticIntent)
        XCTAssertEqual(omitted.publicationExportContract, explicitNil.publicationExportContract)
        XCTAssertEqual(omitted.publicationExportContract, supplied.publicationExportContract)
        XCTAssertNil(supplied.physicalPublicationPayload)
        XCTAssertEqual(supplied.run.canonicalArtwork.sceneUnderstanding.citations, [])
        XCTAssertFalse(supplied.run.canonicalArtwork.sceneUnderstanding.isCitationIndex)
        XCTAssertEqual(
            supplied.run.canonicalArtwork.facets.sceneUnderstanding,
            omitted.run.canonicalArtwork.facets.sceneUnderstanding
        )
    }

    func testMismatchedEvidenceIndexFailsCompositionBeforeFindings() throws {
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: GenerationEngine3RunIdentity("other-run"),
            configurationIdentity: semanticRun.configuration.identity,
            sourceIdentity: semanticDescriptor.derivedSourceIdentity
        )
        XCTAssertThrowsError(
            try GenerationEngine3RuntimeComposer.compose(
                descriptor: semanticDescriptor,
                provider: semanticProvider,
                run: semanticRun,
                passIdentities: semanticPasses,
                colourAddressedEvidence: index
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artisticInterpretation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
            XCTAssertEqual(
                contract?.detail,
                "Colour-addressed evidence run identity does not match Generation Run identity."
            )
        }
    }

    func testPhysicalPublicationAdmissionIsUnchangedWhenAnEmptyIndexIsSupplied() throws {
        let fileURL = try GenerationEngine3PhysicalEndToEndSupport.writeCompleteFixturePNG()
        defer { try? FileManager.default.removeItem(at: fileURL) }
        let reference = try GenerationEngine3SourceReference(localFileURL: fileURL)
        let descriptor = GenerationEngine3SourceDescriptor(sourceReference: reference)
        let authority = try GenerationEngine3PhysicalRasterTestSupport.makeAuthority(fileURL: fileURL)
        XCTAssertEqual(authority.sourceIdentity, descriptor.derivedSourceIdentity)

        let run = GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("physical-evidence-input-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("physical-evidence-input-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("physical-evidence-input-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("physical-evidence-input-posture")
            )
        )
        let passes = semanticPasses
        let identities = GenerationEngine3PhysicalEndToEndSupport.Identities(
            run: run.runIdentity,
            configuration: run.configuration.identity,
            artwork: run.provenance.artworkIdentity,
            palette: GenerationEngine3PhysicalPalettePassIdentity("physical-evidence-input-palette"),
            region: GenerationEngine3PhysicalRegionPassIdentity("physical-evidence-input-region"),
            geometry: GenerationEngine3PhysicalGeometryPassIdentity("physical-evidence-input-geometry"),
            annotation: GenerationEngine3PhysicalAnnotationPassIdentity("physical-evidence-input-annotation"),
            quality: GenerationEngine3PhysicalQualityPassIdentity("physical-evidence-input-quality"),
            publication: passes.publication
        )
        let chain = try GenerationEngine3PhysicalEndToEndSupport.materializePhysicalChain(
            from: authority,
            identities: identities
        )
        XCTAssertEqual(chain.quality.outcome, .valid)
        let request = GenerationEngine3PhysicalPublicationRequest(
            decodedSource: chain.decodedSource,
            physicalPalette: chain.palette,
            physicalRegions: chain.regions,
            physicalGeometries: chain.geometries,
            physicalAnnotations: chain.annotations,
            physicalQuality: chain.quality,
            publicationPassIdentity: passes.publication
        )
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: chain.palette,
            regions: chain.regions
        )
        let index = try GenerationEngine3ColourAddressedEvidenceBuilder.build(
            records: [],
            context: GenerationEngine3ColourAddressedEvidenceContext(
                analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                    "physical-evidence-input-analysis"
                ),
                sourceIdentity: chain.palette.rasterBinding.sourceIdentity,
                runIdentity: chain.palette.runIdentity,
                configurationIdentity: chain.palette.configurationIdentity,
                palettePassIdentity: chain.palette.passIdentity,
                regionPassIdentity: chain.regions.passIdentity
            ),
            raster: chain.decodedSource.raster,
            palette: chain.palette,
            regions: chain.regions,
            citationIndex: citationIndex
        )
        let provider = GenerationEngine3RasterSourceProvider(
            sourceIdentity: descriptor.derivedSourceIdentity,
            sourceReference: descriptor.sourceReference
        )

        let without = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes,
            physicalPublication: request
        )
        let with = try GenerationEngine3RuntimeComposer.compose(
            descriptor: descriptor,
            provider: provider,
            run: run,
            passIdentities: passes,
            physicalPublication: request,
            colourAddressedEvidence: index
        )

        XCTAssertEqual(without.publicationExportContract, with.publicationExportContract)
        XCTAssertEqual(without.artisticIntent, with.artisticIntent)
        XCTAssertEqual(without.physicalPublicationPayload, with.physicalPublicationPayload)
        XCTAssertNotNil(with.physicalPublicationPayload)
        XCTAssertEqual(with.run.canonicalArtwork.sceneUnderstanding.citations, [])
        XCTAssertFalse(with.run.canonicalArtwork.sceneUnderstanding.isCitationIndex)
    }

    func testInterpretersPreserveFindingsWhenGivenAMatchingEmptyIndex() throws {
        try assertColourFindingsUnchanged()
        try assertStructuralFindingsUnchanged()
        try assertSpatialFindingsUnchanged()
    }

    func testInterpretersRejectMismatchedLineageWithoutAppendingFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidence = try admitAndMakeEvidence(into: &run, diagnostics: &diagnostics)
        let source = try XCTUnwrap(run.provenance.sourceIdentity)
        let facetsBefore = run.canonicalArtwork.facets
        let identityBefore = run.canonicalArtwork.identity
        let mismatches: [(GenerationEngine3ColourAddressedEvidenceIndex, GenerationEngine3FailureKind, String)] = [
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: GenerationEngine3RunIdentity("other-run"),
                    configurationIdentity: run.configuration.identity,
                    sourceIdentity: source
                ),
                .ownershipViolation,
                "Colour-addressed evidence run identity does not match Generation Run identity."
            ),
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: run.runIdentity,
                    configurationIdentity: GenerationEngine3ConfigurationIdentity("other-config"),
                    sourceIdentity: source
                ),
                .ownershipViolation,
                "Colour-addressed evidence configuration identity does not match Generation Run configuration."
            ),
            (
                try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
                    runIdentity: run.runIdentity,
                    configurationIdentity: run.configuration.identity,
                    sourceIdentity: GenerationEngine3SourceIdentity("other-source")
                ),
                .ownershipViolation,
                "Colour-addressed evidence Source Identity does not match the Generation Run or Canonical Artwork Model."
            ),
        ]

        for mismatch in mismatches {
            try assertRejected(
                evidence: evidence,
                index: mismatch.0,
                run: &run,
                diagnostics: &diagnostics,
                kind: mismatch.1,
                detail: mismatch.2
            )
        }
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
    }

    func testInterpretersRejectAMissingSourceWithoutMutatingFacets() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let evidence = try makeEvidence(for: run, sourceIdentity: GenerationEngine3SourceIdentity("context-source"))
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            sourceIdentity: GenerationEngine3SourceIdentity("context-source")
        )
        let facetsBefore = run.canonicalArtwork.facets
        try assertRejected(
            evidence: evidence,
            index: index,
            run: &run,
            diagnostics: &diagnostics,
            kind: .missingRequiredFacet,
            detail: "Artistic interpretation of colour-addressed evidence requires admitted Source Identity on the Generation Run and Canonical Artwork Model."
        )
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertNil(run.provenance.sourceIdentity)
        XCTAssertNil(run.canonicalArtwork.identity.sourceIdentity)
    }

    // MARK: - Finding preservation

    private func assertColourFindingsUnchanged() throws {
        var run = makeRun(runID: "run-colour-evidence-input")
        var diagnostics = makeCollector(for: run)
        let evidence = try prepareColourEvidence(into: &run, diagnostics: &diagnostics)
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(matching: run)
        let pass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-colour-1")
        let facetsBefore = run.canonicalArtwork.facets
        var omitted = makeFindingCollection(for: evidence, pass: pass)
        var supplied = makeFindingCollection(for: evidence, pass: pass)

        let without = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidence,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &omitted,
            diagnostics: &diagnostics
        )
        let with = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &supplied,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(omittedInterpretation) = without,
              case let .interpreted(suppliedInterpretation) = with
        else {
            return XCTFail("Colour interpretation rejected a matching empty index.")
        }
        XCTAssertFalse(omittedInterpretation.colourFindings.isEmpty)
        XCTAssertEqual(omittedInterpretation.colourFindings, suppliedInterpretation.colourFindings)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
    }

    private func assertStructuralFindingsUnchanged() throws {
        var run = makeRun(runID: "run-structural-evidence-input")
        var diagnostics = makeCollector(for: run)
        let evidence = try prepareStructuralEvidence(into: &run, diagnostics: &diagnostics)
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(matching: run)
        let pass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-structural-1")
        let facetsBefore = run.canonicalArtwork.facets
        var omitted = makeFindingCollection(for: evidence, pass: pass)
        var supplied = makeFindingCollection(for: evidence, pass: pass)

        let without = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidence,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &omitted,
            diagnostics: &diagnostics
        )
        let with = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &supplied,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(omittedInterpretation) = without,
              case let .interpreted(suppliedInterpretation) = with
        else {
            return XCTFail("Structural interpretation rejected a matching empty index.")
        }
        XCTAssertFalse(omittedInterpretation.structuralFindings.isEmpty)
        XCTAssertEqual(
            omittedInterpretation.structuralFindings,
            suppliedInterpretation.structuralFindings
        )
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
    }

    private func assertSpatialFindingsUnchanged() throws {
        var run = makeRun(runID: "run-spatial-evidence-input")
        var diagnostics = makeCollector(for: run)
        let evidence = try prepareSpatialEvidence(into: &run, diagnostics: &diagnostics)
        let index = try GenerationEngine3PhysicalEvidenceInputFixtures.emptyIndex(matching: run)
        let pass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-spatial-1")
        let facetsBefore = run.canonicalArtwork.facets
        var omitted = makeFindingCollection(for: evidence, pass: pass)
        var supplied = makeFindingCollection(for: evidence, pass: pass)

        let without = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidence,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &omitted,
            diagnostics: &diagnostics
        )
        let with = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &supplied,
            diagnostics: &diagnostics
        )

        guard case let .interpreted(omittedInterpretation) = without,
              case let .interpreted(suppliedInterpretation) = with
        else {
            return XCTFail("Spatial interpretation rejected a matching empty index.")
        }
        XCTAssertFalse(omittedInterpretation.spatialFindings.isEmpty)
        XCTAssertEqual(omittedInterpretation.spatialFindings, suppliedInterpretation.spatialFindings)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
    }

    private func assertRejected(
        evidence: GenerationEngine3VisualEvidenceCollection,
        index: GenerationEngine3ColourAddressedEvidenceIndex,
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        kind: GenerationEngine3FailureKind,
        detail: String
    ) throws {
        let pass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-reject")
        var structural = makeFindingCollection(for: evidence, pass: pass)
        var colour = makeFindingCollection(for: evidence, pass: pass)
        var spatial = makeFindingCollection(for: evidence, pass: pass)

        let structuralResult = try GenerationEngine3StructuralInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &structural,
            diagnostics: &diagnostics
        )
        let colourResult = try GenerationEngine3ColourInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &colour,
            diagnostics: &diagnostics
        )
        let spatialResult = try GenerationEngine3SpatialInterpreter.interpret(
            evidence: evidence,
            colourAddressedEvidence: index,
            interpretationPassIdentity: pass,
            into: &run,
            findingCollection: &spatial,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(structuralResult.error?.kind, kind)
        XCTAssertEqual(structuralResult.error?.detail, detail)
        XCTAssertEqual(colourResult.error?.kind, kind)
        XCTAssertEqual(colourResult.error?.detail, detail)
        XCTAssertEqual(spatialResult.error?.kind, kind)
        XCTAssertEqual(spatialResult.error?.detail, detail)
        XCTAssertNil(structuralResult.interpretation)
        XCTAssertNil(colourResult.interpretation)
        XCTAssertNil(spatialResult.interpretation)
        XCTAssertEqual(structural.count, 0)
        XCTAssertEqual(colour.count, 0)
        XCTAssertEqual(spatial.count, 0)
    }

    // MARK: - Semantic fixtures

    private var semanticDescriptor: GenerationEngine3SourceDescriptor {
        GenerationEngine3SourceDescriptor(
            sourceReference: "runtime-composition-fixture",
            sourceKind: .rasterImage,
            suitability: .suitable
        )
    }

    private var semanticRun: GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("runtime-run"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("runtime-config")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("runtime-artwork"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("runtime-posture")
            )
        )
    }

    private var semanticProvider: GenerationEngine3RasterSourceProvider {
        GenerationEngine3RasterSourceProvider(
            sourceIdentity: semanticDescriptor.derivedSourceIdentity,
            sourceReference: semanticDescriptor.sourceReference
        )
    }

    private var semanticPasses: GenerationEngine3RuntimePassIdentities {
        GenerationEngine3RuntimePassIdentities(
            observation: GenerationEngine3ObservationPassIdentity("runtime-observe"),
            visualEvidence: GenerationEngine3VisualEvidencePassIdentity("runtime-visual"),
            artisticInterpretation: GenerationEngine3ArtisticInterpretationPassIdentity("runtime-interpret"),
            artworkPlanning: GenerationEngine3ArtworkPlanningPassIdentity("runtime-plan"),
            artworkAuthoring: GenerationEngine3ArtworkAuthoringPassIdentity("runtime-author"),
            regionConstruction: GenerationEngine3RegionConstructionPassIdentity("runtime-construct"),
            geometryRefinement: GenerationEngine3GeometryRefinementPassIdentity("runtime-refine"),
            paintabilityEvaluation: GenerationEngine3PaintabilityEvaluationPassIdentity("runtime-evaluate"),
            qualityValidation: GenerationEngine3QualityValidationPassIdentity("runtime-validate"),
            annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("runtime-annotate"),
            publication: GenerationEngine3PublicationPassIdentity("runtime-publish")
        )
    }

    private func makeRun(runID: String = "run-evidence-input") -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-evidence-input")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-evidence-input"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-evidence-input")
            )
        )
    }

    private func makeCollector(
        for run: GenerationEngine3Run
    ) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func makeFindingCollection(
        for evidence: GenerationEngine3VisualEvidenceCollection,
        pass: GenerationEngine3ArtisticInterpretationPassIdentity
    ) -> GenerationEngine3ArtisticFindingCollection {
        GenerationEngine3ArtisticFindingCollection(
            context: GenerationEngine3ArtisticFindingContext(
                evidenceContext: evidence.context,
                interpretationPassIdentity: pass
            )
        )
    }

    private func admitAndMakeEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: "fixture-evidence-input",
            sourceKind: .rasterImage
        )
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case .admitted = admission else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .admissionRejected,
                detail: "Test fixture admission failed."
            )
        }
        return try makeEvidence(for: run, sourceIdentity: descriptor.derivedSourceIdentity)
    }

    private func makeEvidence(
        for run: GenerationEngine3Run,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let observationContext = try GenerationEngine3ObservationContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: run.provenance.artworkIdentity,
                runIdentity: run.runIdentity,
                enginePostureIdentity: run.provenance.enginePostureIdentity,
                sourceIdentity: sourceIdentity
            ),
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-evidence-input")
        )
        let evidenceContext = GenerationEngine3VisualEvidenceContext(
            observationContext: observationContext,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-input")
        )
        return GenerationEngine3VisualEvidenceCollection(context: evidenceContext)
    }

    private func prepareColourEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admitProvider(into: &run, diagnostics: &diagnostics, reference: "fixture-colour-input")
        var observations = try observationCollection(for: run, passID: "obs-colour-input")
        let observed = try GenerationEngine3ColourObserver.observe(
            provider: provider,
            policy: .default,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-colour-input"),
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(observed.isObserved)
        var evidence = try evidenceCollection(
            for: run,
            observationPassID: "obs-colour-input",
            evidencePassID: "evidence-colour-input"
        )
        let analysed = try GenerationEngine3ColourEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-colour-input"),
            into: &run,
            evidenceCollection: &evidence,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(analysed.isAnalysed)
        return evidence
    }

    private func prepareStructuralEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admitProvider(into: &run, diagnostics: &diagnostics, reference: "fixture-structural-input")
        var observations = try observationCollection(for: run, passID: "obs-structural-input")
        let observed = try GenerationEngine3StructuralObserver.observe(
            provider: provider,
            policy: .default,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-structural-input"),
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(observed.isObserved)
        var evidence = try evidenceCollection(
            for: run,
            observationPassID: "obs-structural-input",
            evidencePassID: "evidence-structural-input"
        )
        let analysed = try GenerationEngine3StructuralEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-structural-input"),
            into: &run,
            evidenceCollection: &evidence,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(analysed.isAnalysed)
        return evidence
    }

    private func prepareSpatialEvidence(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let provider = try admitProvider(into: &run, diagnostics: &diagnostics, reference: "fixture-spatial-input")
        var observations = try observationCollection(for: run, passID: "obs-spatial-input")
        let observed = try GenerationEngine3SpatialObserver.observe(
            provider: provider,
            policy: .default,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity("obs-spatial-input"),
            into: &run,
            collection: &observations,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(observed.isObserved)
        var evidence = try evidenceCollection(
            for: run,
            observationPassID: "obs-spatial-input",
            evidencePassID: "evidence-spatial-input"
        )
        let analysed = try GenerationEngine3SpatialEvidenceAnalyser.analyse(
            observations: observations,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-spatial-input"),
            into: &run,
            evidenceCollection: &evidence,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(analysed.isAnalysed)
        return evidence
    }

    private func admitProvider(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String
    ) throws -> GenerationEngine3RasterSourceProvider {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let admission = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = admission else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .admissionRejected,
                detail: "Test fixture admission failed."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func observationCollection(
        for run: GenerationEngine3Run,
        passID: String
    ) throws -> GenerationEngine3ObservationCollection {
        let context = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(passID)
        )
        return GenerationEngine3ObservationCollection(context: context)
    }

    private func evidenceCollection(
        for run: GenerationEngine3Run,
        observationPassID: String,
        evidencePassID: String
    ) throws -> GenerationEngine3VisualEvidenceCollection {
        let observationContext = try GenerationEngine3ObservationContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            observationPassIdentity: GenerationEngine3ObservationPassIdentity(observationPassID)
        )
        return GenerationEngine3VisualEvidenceCollection(
            context: GenerationEngine3VisualEvidenceContext(
                observationContext: observationContext,
                evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity(evidencePassID)
            )
        )
    }
}

enum GenerationEngine3PhysicalEvidenceInputFixtures {
    struct Passes {
        let raster: GenerationEngine3PhysicalRaster
        let palette: GenerationEngine3PhysicalPalette
        let regions: GenerationEngine3PhysicalRegions
    }

    static func emptyIndex(
        matching run: GenerationEngine3Run
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        guard let sourceIdentity = run.provenance.sourceIdentity else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .missingRequiredFacet,
                detail: "Fixture run has no admitted source identity."
            )
        }
        return try emptyIndex(
            runIdentity: run.runIdentity,
            configurationIdentity: run.configuration.identity,
            sourceIdentity: sourceIdentity
        )
    }

    static func emptyIndex(
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> GenerationEngine3ColourAddressedEvidenceIndex {
        let passes = try passes(
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            sourceIdentity: sourceIdentity
        )
        let citationIndex = try GenerationEngine3PhysicalColourCitationBuilder.build(
            palette: passes.palette,
            regions: passes.regions
        )
        return try GenerationEngine3ColourAddressedEvidenceBuilder.build(
            records: [],
            context: GenerationEngine3ColourAddressedEvidenceContext(
                analysisPassIdentity: GenerationEngine3ColourAddressedAnalysisPassIdentity(
                    "pass-physical-evidence-input"
                ),
                sourceIdentity: passes.palette.rasterBinding.sourceIdentity,
                runIdentity: passes.palette.runIdentity,
                configurationIdentity: passes.palette.configurationIdentity,
                palettePassIdentity: passes.palette.passIdentity,
                regionPassIdentity: passes.regions.passIdentity
            ),
            raster: passes.raster,
            palette: passes.palette,
            regions: passes.regions,
            citationIndex: citationIndex
        )
    }

    static func passes(
        runIdentity: GenerationEngine3RunIdentity,
        configurationIdentity: GenerationEngine3ConfigurationIdentity,
        sourceIdentity: GenerationEngine3SourceIdentity
    ) throws -> Passes {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let pixels = [red, red, red, blue]
        let raster = try GenerationEngine3PhysicalRaster(width: 2, height: 2, pixels: pixels)
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let encodedBytes = try Data(contentsOf: url)
        let authority = try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: GenerationEngine3EncodedSourceSnapshot(
                sourceIdentity: sourceIdentity,
                sourceReference: reference,
                encodedBytes: encodedBytes,
                container: .png
            ),
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "physical-evidence-input-test",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: 2,
                decodedHeight: 2,
                decodedPixelCount: pixels.count,
                canonicalRasterBytes: pixels.count * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
        let palette = try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-palette-evidence-input")
        )
        let validated = try GenerationEngine3PhysicalRegionMaterializer.materialize(
            from: authority,
            physicalPalette: palette,
            runIdentity: runIdentity,
            configurationIdentity: configurationIdentity,
            passIdentity: GenerationEngine3PhysicalRegionPassIdentity("pass-region-evidence-input")
        )
        return Passes(raster: raster, palette: palette, regions: validated.regions)
    }
}
