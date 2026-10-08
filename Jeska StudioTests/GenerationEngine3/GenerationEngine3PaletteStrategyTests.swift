//
//  GenerationEngine3PaletteStrategyTests.swift
//  Jeska StudioTests
//
//  E3.73 — Palette Design strategy authority.
//  Does not realise a paint palette, mutate physical contracts, or construct regions.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PaletteStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-palette-strategy",
        artworkID: String = "artwork-palette-strategy",
        configID: String = "config-palette-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-palette-strategy")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-palette-strategy-1"
    ) throws {
        let descriptor = GenerationEngine3SourceDescriptor(
            sourceReference: reference,
            sourceKind: .rasterImage
        )
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: descriptor,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case .admitted = result else {
            throw GenerationEngine3ContractError(
                domain: .import,
                kind: .admissionRejected,
                detail: "Test fixture admission failed for Palette Strategy."
            )
        }
    }

    private func makeIntent(
        for run: GenerationEngine3Run,
        findings: [(kind: GenerationEngine3ColourFindingKind, confidence: GenerationEngine3ArtisticFindingConfidence)]
    ) throws -> GenerationEngine3ArtisticIntent {
        let context = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-palette-strategy"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-palette-strategy"
            )
        )
        let records = findings.enumerated().map { offset, finding in
            GenerationEngine3ArtisticFinding(
                identifier: GenerationEngine3ArtisticFindingIdentifier("finding-\(finding.kind.rawValue)"),
                category: GenerationEngine3ColourFinding.artisticFindingCategory(for: finding.kind),
                confidence: finding.confidence,
                context: context,
                ordinal: UInt64(offset),
                descriptor: "colourFinding.\(finding.kind.rawValue):fixture",
                sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-\(finding.kind.rawValue)")
            )
        }
        let group = try GenerationEngine3ArtisticFindingGroup(kind: .colour, findings: records)
        return GenerationEngine3ArtisticIntent(
            context: context,
            groups: [group],
            interpretationConfidence: .strong
        )
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-palette-strategy"
    ) -> GenerationEngine3PlanningDecisionCollection {
        GenerationEngine3PlanningDecisionCollection(
            context: GenerationEngine3PlanningDecisionContext(
                intentContext: intent.context,
                planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
            )
        )
    }

    private func planDefault(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        strategy: GenerationEngine3PaletteStrategy,
        collection: GenerationEngine3PlanningDecisionCollection
    ) {
        try admit(&run, diagnostics: &diagnostics)
        let intent = try makeIntent(
            for: run,
            findings: [
                (.colourImportance, .strong),
                (.colourHarmony, .moderate),
                (.colourHierarchy, .weak),
            ]
        )
        var collection = makeDecisionCollection(for: intent)
        let result = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-palette-strategy"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        let strategy = try XCTUnwrap(result.strategy)
        return (strategy, collection)
    }

    // MARK: - Strategy recording

    func testPlanningFixtureRecordsPaletteStrategyDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let planned = try planDefault(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(planned.strategy.decisions.map(\.category), [.palette, .palette, .palette])
        XCTAssertEqual(planned.strategy.kinds, [.colourEconomy, .harmony, .numbering])
        XCTAssertEqual(planned.collection.decisions(in: .palette).count, 3)
        XCTAssertTrue(planned.collection.decisions.allSatisfy { $0.category == .palette })
    }

    func testStrategyStageBecomesPresentWithoutRealisation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let planned = try planDefault(into: &run, diagnostics: &diagnostics)

        let facet = run.canonicalArtwork.paletteDesign
        XCTAssertTrue(facet.isStrategyStage)
        XCTAssertEqual(facet.presence, .provisional)
        XCTAssertEqual(facet.strategyDecisions, planned.strategy.decisions)
        XCTAssertEqual(facet.strategyDecisions.map(\.category), Array(repeating: .palette, count: 3))
        XCTAssertTrue(facet.strategyDecisions.allSatisfy { $0.sourceFindingIdentifier != nil })
    }

    func testStrategyPreservesSourceConfigurationIntentAndPlanLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let planned = try planDefault(into: &run, diagnostics: &diagnostics)
        let decision = try XCTUnwrap(planned.strategy.decisions.first)
        let source = try XCTUnwrap(run.provenance.sourceIdentity)

        XCTAssertEqual(decision.context.sourceIdentity, source)
        XCTAssertEqual(decision.context.sourceIdentity, run.canonicalArtwork.identity.sourceIdentity)
        XCTAssertEqual(decision.context.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(decision.context.runIdentity, run.runIdentity)
        XCTAssertEqual(decision.context.artworkIdentity, run.provenance.artworkIdentity)
        XCTAssertEqual(
            decision.context.interpretationPassIdentity,
            GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-palette-strategy")
        )
        XCTAssertEqual(
            decision.context.planningPassIdentity,
            GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-palette-strategy")
        )
        XCTAssertEqual(planned.strategy.sourceIdentity, source)
        XCTAssertEqual(planned.strategy.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(planned.strategy.runIdentity, run.runIdentity)
        XCTAssertNotNil(decision.sourceFindingIdentifier)
    }

    func testStrategyDoesNotCreateRegionsGeometryOrRealisation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try planDefault(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertFalse(
            run.canonicalArtwork.paletteDesign.strategyDecisions.contains { $0.category != .palette }
        )
    }

    func testRepeatedExecutionIsDeterministic() throws {
        func execute() throws -> (
            decisions: [GenerationEngine3PlanningDecision],
            facet: GenerationEngine3PaletteDesignFacet
        ) {
            var run = makeRun()
            var diagnostics = makeCollector(for: run)
            let planned = try planDefault(into: &run, diagnostics: &diagnostics)
            return (planned.strategy.decisions, run.canonicalArtwork.paletteDesign)
        }

        let first = try execute()
        let second = try execute()
        XCTAssertEqual(first.decisions, second.decisions)
        XCTAssertEqual(first.facet, second.facet)
    }

    func testSecondExecutionOnSameCollectionFailsClosed() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let intent = try makeIntent(
            for: run,
            findings: [(.colourHarmony, .strong)]
        )
        var collection = makeDecisionCollection(for: intent)
        let pass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-palette-strategy")
        let first = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            planningPassIdentity: pass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(first.isPlanned)
        let facet = run.canonicalArtwork.paletteDesign
        let recorded = collection

        let second = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            planningPassIdentity: pass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .rejected(error) = second else {
            return XCTFail("Expected fail-closed rejection for a repeated strategy write.")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection, recorded)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign, facet)
    }

    // MARK: - Rejection

    func testStructuralIntentFailsClosedWithoutWritingStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let context = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-structural"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-structural"
            )
        )
        let finding = GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier("finding-structural"),
            category: .structuralImportance,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "structuralFinding.structuralImportance:fixture",
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-structural")
        )
        let group = try GenerationEngine3ArtisticFindingGroup(kind: .structural, findings: [finding])
        let intent = GenerationEngine3ArtisticIntent(
            context: context,
            groups: [group],
            interpretationConfidence: .strong
        )
        var collection = makeDecisionCollection(for: intent)
        let result = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-palette-strategy"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection when colour intent is absent.")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign.presence, .absent)
        XCTAssertTrue(run.canonicalArtwork.paletteDesign.strategyDecisions.isEmpty)
        XCTAssertFalse(run.canonicalArtwork.paletteDesign.isStrategyStage)
    }

    func testMismatchedPlanningPassFailsClosed() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let intent = try makeIntent(for: run, findings: [(.colourHarmony, .strong)])
        var collection = makeDecisionCollection(for: intent)
        let result = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("other-pass"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for a mismatched planning pass.")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign.presence, .absent)
    }

    func testPaletteStrategyDecisionRejectsNonPaletteCategory() throws {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-palette-strategy"),
            runIdentity: GenerationEngine3RunIdentity("run-palette-strategy"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-palette-strategy"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-palette-strategy"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass")
        )
        let framework = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("not-palette"),
            category: .preservation,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "preservationPlanning.mandatoryPreservation:fixture",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaletteStrategyDecision(kind: .harmony, decision: framework)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testEmptyPolicyKindsFailClosed() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let intent = try makeIntent(for: run, findings: [(.colourHarmony, .strong)])
        var collection = makeDecisionCollection(for: intent)
        let result = try GenerationEngine3PaletteStrategyPlanner.plan(
            intent: intent,
            policy: GenerationEngine3PaletteStrategyPolicy(kinds: []),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-palette-strategy"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for an empty Palette Strategy policy.")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(run.canonicalArtwork.paletteDesign.presence, .absent)
    }

    // MARK: - Physical contracts stay unchanged

    func testPhysicalRasterAndPaletteRemainUnchanged() throws {
        let red = try GenerationEngine3PhysicalRGB(red: 1, green: 0, blue: 0)
        let blue = try GenerationEngine3PhysicalRGB(red: 0, green: 0, blue: 1)
        let raster = try GenerationEngine3PhysicalRaster(
            width: 2,
            height: 2,
            pixels: [red, red, blue, blue]
        )
        let palette = try materializePalette(from: raster)
        let rasterBefore = raster
        let paletteBefore = palette

        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try planDefault(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(raster, rasterBefore)
        XCTAssertEqual(raster.pixels, rasterBefore.pixels)
        XCTAssertEqual(palette, paletteBefore)
        XCTAssertEqual(palette.policy, .physicalPaletteV1)
        XCTAssertEqual(palette.policy.identifier, "ge3.physical-palette.v1")
        XCTAssertEqual(palette.colourCount, 2)
        XCTAssertEqual(paletteBefore.colourCount, 2)
        XCTAssertFalse(run.canonicalArtwork.paletteDesign.strategyDecisions.isEmpty)
        XCTAssertTrue(
            run.canonicalArtwork.paletteDesign.strategyDecisions.allSatisfy {
                !$0.descriptor.contains("ge3.physical-palette")
                    && !$0.descriptor.contains("paintNumber")
            }
        )
    }

    private func materializePalette(
        from raster: GenerationEngine3PhysicalRaster
    ) throws -> GenerationEngine3PhysicalPalette {
        let sourceIdentity = GenerationEngine3SourceIdentity("source-palette-strategy-physical")
        let url = try GenerationEngine3PhysicalRasterTestSupport.writeUntaggedPNG(
            width: 1,
            height: 1,
            pixelsRGBA: [0, 0, 0, 255],
            hasAlpha: true
        )
        defer { try? FileManager.default.removeItem(at: url) }
        let reference = try GenerationEngine3SourceReference(localFileURL: url)
        let encodedBytes = try Data(contentsOf: url)
        let snapshot = GenerationEngine3EncodedSourceSnapshot(
            sourceIdentity: sourceIdentity,
            sourceReference: reference,
            encodedBytes: encodedBytes,
            container: .png
        )
        let authority = try GenerationEngine3DecodedSourceAuthority(
            sourceIdentity: sourceIdentity,
            encodedSourceSnapshot: snapshot,
            interpretationPolicy: .physicalRasterV1,
            sourceColourInterpretation: .untaggedSRGB,
            decoderImplementationIdentity: "palette-strategy-test",
            raster: raster,
            metrics: GenerationEngine3RasterInterpretationMetrics(
                encodedSourceBytes: encodedBytes.count,
                decodedWidth: raster.width,
                decodedHeight: raster.height,
                decodedPixelCount: raster.pixelCount,
                canonicalRasterBytes: raster.pixelCount * 12,
                decodeNanoseconds: 0,
                conversionNanoseconds: 0,
                compositingNanoseconds: 0,
                totalNanoseconds: 0
            )
        )
        return try GenerationEngine3PhysicalPaletteMaterializer.materialize(
            from: authority,
            runIdentity: GenerationEngine3RunIdentity("run-palette-strategy-physical"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-palette-strategy-physical"),
            passIdentity: GenerationEngine3PhysicalPalettePassIdentity("pass-palette-strategy-physical")
        )
    }
}
