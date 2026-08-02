//
//  GenerationEngine3ArtworkPlanningDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.7.7 — Artwork Planning domain validation.
//
//  Proves the implemented Artwork Planning pipeline (I3.7.1–I3.7.6)
//  satisfies ARTWORK_PLANNING_ARCHITECTURE.md. No Artwork Authoring,
//  Region Construction, or generation behaviour is exercised. No new
//  Artwork Planning functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkPlanningDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-ap-domain",
        artworkID: String = "artwork-ap-domain",
        configID: String = "config-ap-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-ap-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "ap-domain-source"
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
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected admission success."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-ap-domain"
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
        observationPassID: String = "obs-pass-ap-domain",
        evidencePassID: String = "evidence-pass-ap-domain"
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
        interpretationPassID: String = "interpretation-pass-ap-domain"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-ap-domain"
    ) -> GenerationEngine3PlanningDecisionCollection {
        let context = GenerationEngine3PlanningDecisionContext(
            intentContext: intent.context,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
        return GenerationEngine3PlanningDecisionCollection(context: context)
    }

    /// Full Artwork Planning pipeline through plan assembly.
    private func runSuccessfulArtworkPlanning(
        reference: String = "ap-domain-source",
        observationPassID: String = "obs-pass-ap-domain",
        evidencePassID: String = "evidence-pass-ap-domain",
        interpretationPassID: String = "interpretation-pass-ap-domain",
        planningPassID: String = "planning-pass-ap-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        provider: GenerationEngine3RasterSourceProvider,
        intent: GenerationEngine3ArtisticIntent,
        decisionCollection: GenerationEngine3PlanningDecisionCollection,
        preservation: GenerationEngine3PreservationPlanning,
        simplification: GenerationEngine3SimplificationPlanning,
        detail: GenerationEngine3DetailPlanning,
        regionDensity: GenerationEngine3RegionDensityPlanning,
        assembly: GenerationEngine3ArtworkPlanAssembly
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
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)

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

        let intentResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(intentAssembly) = intentResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Artistic Intent assembly success."
            )
        }
        let intent = intentAssembly.intent

        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: planningPassID
        )

        let preservationResult = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(preservation) = preservationResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Preservation Planning success."
            )
        }

        let simplificationResult = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(simplification) = simplificationResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Simplification Planning success."
            )
        }

        let detailResult = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: simplification,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(detail) = detailResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Detail Planning success."
            )
        }

        let densityResult = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: simplification,
            detailPlanning: detail,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(regionDensity) = densityResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Region Density Planning success."
            )
        }

        let assemblyResult = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: decisionCollection,
            planningPassIdentity: planningPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Artwork Planning domain validation expected Artwork Plan Assembly success."
            )
        }

        return (
            provider,
            intent,
            decisionCollection,
            preservation,
            simplification,
            detail,
            regionDensity,
            assembly
        )
    }

    private func assertPostPlanningFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // Artwork Plan Assembly organises Planning Decisions into plan values
        // without writing CAM facets or advancing lifecycle (I3.7.6 contract).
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
                "Facet \(slot.rawValue) must remain absent after Artwork Planning.",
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

    // MARK: - Full Artwork Planning pipeline

    func testSuccessfulArtworkPlanningPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulArtworkPlanning(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostPlanningFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.preservation.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.simplification.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.detail.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.regionDensity.sourceIdentity, pipeline.provider.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.provider.sourceIdentity)

        XCTAssertEqual(
            pipeline.decisionCollection.count,
            pipeline.preservation.count
                + pipeline.simplification.count
                + pipeline.detail.count
                + pipeline.regionDensity.count
        )
        XCTAssertEqual(pipeline.assembly.decisionCount, pipeline.decisionCollection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups
        )
    }

    // MARK: - Artwork Plan Framework integrity (I3.7.1)

    func testArtworkPlanFrameworkInvariants() throws {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-fw"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3PlanningDecision.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3PlanningDecisionCollection.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3PlanningDecisionContext.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3ArtworkPlan.owningDomain, .artworkPlanning)

        XCTAssertEqual(
            GenerationEngine3PlanningDecisionCategory.allCases,
            [
                .detail,
                .simplification,
                .preservation,
                .regionDensity,
                .executionPriority,
                .palette,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3PlanningConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )

        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        let first = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision.b"),
            category: .preservation,
            confidence: .weak,
            descriptor: "preservationPlanning.mandatoryPreservation:token-b",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-b")
        )
        let second = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision.a"),
            category: .detail,
            confidence: .strong,
            descriptor: "detailPlanning.detailEmphasis:token-a",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-a")
        )

        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(collection.ordered.map(\.ordinal), [0, 1])
        XCTAssertEqual(
            collection.decisions(in: .detail).map(\.identifier),
            [GenerationEngine3PlanningDecisionIdentifier("decision.a")]
        )
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-fw")))
        XCTAssertTrue(context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-fw")))
        XCTAssertTrue(
            context.belongs(to: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-fw"))
        )
        XCTAssertTrue(
            context.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-fw")
            )
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3PlanningDecisionIdentifier("decision.a"),
                category: .simplification,
                confidence: .moderate,
                descriptor: "dup"
            )
        )
    }

    func testPlanningDecisionIdentityCategoriesContextAndConfidence() {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-id"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-id")
        )

        let earlier = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("z-id"),
            category: .preservation,
            confidence: .moderate,
            context: context,
            ordinal: 0,
            descriptor: "earlier"
        )
        let later = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("a-id"),
            category: .simplification,
            confidence: .strong,
            context: context,
            ordinal: 1,
            descriptor: "later"
        )
        let sameOrdinalLowerID = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("a-id"),
            category: .detail,
            confidence: .weak,
            context: context,
            ordinal: 2,
            descriptor: "tie-a"
        )
        let sameOrdinalHigherID = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("b-id"),
            category: .regionDensity,
            confidence: .ambiguous,
            context: context,
            ordinal: 2,
            descriptor: "tie-b"
        )

        XCTAssertTrue(earlier < later)
        XCTAssertTrue(sameOrdinalLowerID < sameOrdinalHigherID)
        XCTAssertEqual(
            GenerationEngine3PlanningDecisionIdentifier("same"),
            GenerationEngine3PlanningDecisionIdentifier("same")
        )
        XCTAssertNotEqual(
            GenerationEngine3PlanningDecisionIdentifier("same"),
            GenerationEngine3PlanningDecisionIdentifier("other")
        )
        XCTAssertEqual(earlier.context, context)
        XCTAssertEqual(earlier.confidence, .moderate)
        XCTAssertEqual(later.category, .simplification)
    }

    func testPlanningDecisionCollectionOrdersDeterministically() throws {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-ord"),
            runIdentity: GenerationEngine3RunIdentity("run-ord"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-ord"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-ord"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-ord"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-ord")
        )

        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3PlanningDecision(
                identifier: GenerationEngine3PlanningDecisionIdentifier("decision-b"),
                category: .detail,
                confidence: .strong,
                context: context,
                ordinal: 1,
                descriptor: "later"
            )
        )
        try collection.append(
            GenerationEngine3PlanningDecision(
                identifier: GenerationEngine3PlanningDecisionIdentifier("decision-a"),
                category: .preservation,
                confidence: .moderate,
                context: context,
                ordinal: 0,
                descriptor: "earlier"
            )
        )

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3PlanningDecisionIdentifier("decision-a"),
                GenerationEngine3PlanningDecisionIdentifier("decision-b"),
            ]
        )
        XCTAssertEqual(collection.ordered, collection.ordered.sorted())
    }

    // MARK: - Ownership boundaries

    func testArtworkPlanningOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3PreservationPlanner.domain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3SimplificationPlanner.domain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3DetailPlanner.domain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3RegionDensityPlanner.domain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3ArtworkPlanAssembler.domain, .artworkPlanning)

        XCTAssertEqual(GenerationEngine3PreservationPlanning.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3SimplificationPlanning.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3DetailPlanning.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3RegionDensityPlanning.owningDomain, .artworkPlanning)
        XCTAssertEqual(GenerationEngine3ArtworkPlanAssembly.owningDomain, .artworkPlanning)

        // Artwork Planning owns Artwork Plan; must not write later/non-owned facets.
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .artworkPlan),
            [.artworkPlanning]
        )
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artworkPlan,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .artisticIntent,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .regionDesign,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .geometry,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paintabilityFindings,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .labelPlan,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sourceIdentity,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .sceneUnderstanding,
                by: .artworkPlanning
            )
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .qualityRecord,
                by: .artworkPlanning
            )
        )
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProduceAuthoringRegionsGeometryOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-ap-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-ap-domain")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-ap-domain")
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-ap-domain")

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

        let intentResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        let intent = try XCTUnwrap(intentResult.assembly?.intent)

        var decisionCollection = makeDecisionCollection(for: intent)
        let preservation = try XCTUnwrap(
            try GenerationEngine3PreservationPlanner.plan(
                intent: intent,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisionCollection,
                diagnostics: &diagnostics
            ).planning
        )
        let simplification = try XCTUnwrap(
            try GenerationEngine3SimplificationPlanner.plan(
                intent: intent,
                preservationPlanning: preservation,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisionCollection,
                diagnostics: &diagnostics
            ).planning
        )
        let detail = try XCTUnwrap(
            try GenerationEngine3DetailPlanner.plan(
                intent: intent,
                preservationPlanning: preservation,
                simplificationPlanning: simplification,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisionCollection,
                diagnostics: &diagnostics
            ).planning
        )
        XCTAssertTrue(
            try GenerationEngine3RegionDensityPlanner.plan(
                intent: intent,
                preservationPlanning: preservation,
                simplificationPlanning: simplification,
                detailPlanning: detail,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisionCollection,
                diagnostics: &diagnostics
            ).isPlanned
        )

        let assemblyResult = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: decisionCollection,
            planningPassIdentity: planningPass,
            into: &run,
            diagnostics: &diagnostics
        )
        let assembly = try XCTUnwrap(assemblyResult.assembly)

        // Assembly organises Planning Decisions into a plan — not regions or authoring.
        XCTAssertFalse(assembly.plan.groups.isEmpty)
        XCTAssertTrue(
            assembly.orderedDecisions.allSatisfy { decision in
                GenerationEngine3PlanningDecisionCategory.allCases.contains(decision.category)
            }
        )
        XCTAssertEqual(
            Set(assembly.kinds),
            Set(GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups)
        )

        // Artwork Planning must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostPlanningFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    // MARK: - Provenance preservation

    func testArtworkPlanningPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "prov-source",
            observationPassID: "obs-pass-prov",
            evidencePassID: "evidence-pass-prov",
            interpretationPassID: "interpretation-pass-prov",
            planningPassID: "planning-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.provider.sourceIdentity)

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.plan.context, expectedContext)
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.provider.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                decision.context.belongs(
                    to: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-prov")
                )
            )
            XCTAssertTrue(
                decision.context.preservesArtisticIntentLineage(
                    of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-prov")
                )
            )
        }
    }

    // MARK: - Planning Decision lineage

    func testPlanningDecisionsPreserveArtisticFindingLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(into: &run, diagnostics: &diagnostics)

        let findingIDs = Set(pipeline.intent.orderedFindings.map(\.identifier))
        XCTAssertFalse(findingIDs.isEmpty)

        for item in pipeline.preservation.preservationDecisions {
            let sourceID = try XCTUnwrap(item.decision.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceID))
        }
        for item in pipeline.simplification.simplificationDecisions {
            let sourceID = try XCTUnwrap(item.decision.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceID))
        }
        for item in pipeline.detail.detailDecisions {
            let sourceID = try XCTUnwrap(item.decision.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceID))
        }
        for item in pipeline.regionDensity.densityDecisions {
            let sourceID = try XCTUnwrap(item.decision.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceID))
        }

        for decision in pipeline.assembly.orderedDecisions {
            let sourceID = try XCTUnwrap(decision.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceID))
            XCTAssertTrue(
                decision.context.preservesArtisticIntentLineage(
                    of: pipeline.intent.context.interpretationPassIdentity
                )
            )
        }
    }

    // MARK: - Artwork Plan integrity & grouping

    func testArtworkPlanAssemblyGroupsAndOrdersPlanningDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [.preservation, .simplification, .detail, .regionDensity]
        )

        for group in pipeline.assembly.plan.groups {
            XCTAssertFalse(group.isEmpty)
            XCTAssertTrue(
                group.decisions.allSatisfy {
                    GenerationEngine3ArtworkPlanGroupKind.classifying($0) == group.kind
                }
            )
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }

        let preservation = pipeline.decisionCollection.ordered.filter {
            GenerationEngine3ArtworkPlanGroupKind.classifying($0) == .preservation
        }
        let simplification = pipeline.decisionCollection.ordered.filter {
            GenerationEngine3ArtworkPlanGroupKind.classifying($0) == .simplification
        }
        let detail = pipeline.decisionCollection.ordered.filter {
            GenerationEngine3ArtworkPlanGroupKind.classifying($0) == .detail
        }
        let regionDensity = pipeline.decisionCollection.ordered.filter {
            GenerationEngine3ArtworkPlanGroupKind.classifying($0) == .regionDensity
        }
        XCTAssertEqual(
            pipeline.assembly.orderedDecisions.map(\.identifier),
            (preservation + simplification + detail + regionDensity).map(\.identifier)
        )
        XCTAssertEqual(pipeline.assembly.decisionCount, pipeline.decisionCollection.count)
    }

    func testAggregatePlanningConfidenceIsWeakestDecisionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(into: &run, diagnostics: &diagnostics)

        let confidences = pipeline.assembly.orderedDecisions.map(\.confidence)
        XCTAssertFalse(confidences.isEmpty)

        let expected = try GenerationEngine3ArtworkPlanAssemblyPolicy.planningConfidence(
            from: pipeline.assembly.orderedDecisions
        )
        XCTAssertEqual(pipeline.assembly.planningConfidence, expected)
        XCTAssertEqual(pipeline.assembly.plan.planningConfidence, expected)

        // Weakest-wins: assembled confidence is never stronger than any member.
        let ranks: [GenerationEngine3PlanningConfidence: Int] = [
            .strong: 0, .moderate: 1, .weak: 2, .ambiguous: 3, .conflicting: 4,
        ]
        let assembledRank = try XCTUnwrap(ranks[pipeline.assembly.planningConfidence])
        for confidence in confidences {
            let memberRank = try XCTUnwrap(ranks[confidence])
            XCTAssertGreaterThanOrEqual(assembledRank, memberRank)
        }
    }

    // MARK: - Diagnostics consistency

    func testArtworkPlanningPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulArtworkPlanning(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let apDiagnostics = run.diagnostics.filter { $0.domain == .artworkPlanning }
        XCTAssertGreaterThanOrEqual(apDiagnostics.count, 5)

        XCTAssertTrue(apDiagnostics.contains { $0.detail.contains("Preservation Planning complete") })
        XCTAssertTrue(apDiagnostics.contains { $0.detail.contains("Simplification Planning complete") })
        XCTAssertTrue(apDiagnostics.contains { $0.detail.contains("Detail Planning complete") })
        XCTAssertTrue(apDiagnostics.contains { $0.detail.contains("Region Density Planning complete") })
        XCTAssertTrue(apDiagnostics.contains { $0.detail.contains("Artwork plan assembled") })
        XCTAssertTrue(apDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(apDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(apDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Artwork Planning

    func testDeterministicArtworkPlanningPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-ap", configID: "config-det-ap")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulArtworkPlanning(
                reference: "deterministic-ap",
                observationPassID: "obs-pass-det-ap",
                evidencePassID: "evidence-pass-det-ap",
                interpretationPassID: "interpretation-pass-det-ap",
                planningPassID: "planning-pass-det-ap",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return ArtworkPlanningDeterminismSnapshot(
                preservationIdentifiers: pipeline.preservation.decisions.map(\.identifier),
                simplificationIdentifiers: pipeline.simplification.decisions.map(\.identifier),
                detailIdentifiers: pipeline.detail.decisions.map(\.identifier),
                densityIdentifiers: pipeline.regionDensity.decisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                planningConfidence: pipeline.assembly.planningConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                artworkPlanPresence: run.canonicalArtwork.facetPresence(for: .artworkPlan),
                regionDesignPresence: run.canonicalArtwork.facetPresence(for: .regionDesign),
                geometryPresence: run.canonicalArtwork.facetPresence(for: .geometry),
                paintabilityPresence: run.canonicalArtwork.facetPresence(for: .paintabilityFindings)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Artwork Planning determinism checks.
    nonisolated private struct ArtworkPlanningDeterminismSnapshot: Equatable, Sendable {
        let preservationIdentifiers: [GenerationEngine3PlanningDecisionIdentifier]
        let simplificationIdentifiers: [GenerationEngine3PlanningDecisionIdentifier]
        let detailIdentifiers: [GenerationEngine3PlanningDecisionIdentifier]
        let densityIdentifiers: [GenerationEngine3PlanningDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3ArtworkPlanGroupKind]
        let assemblyIdentifiers: [GenerationEngine3PlanningDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3PlanningDecisionCategory]
        let planningConfidence: GenerationEngine3PlanningConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let artworkPlanPresence: GenerationEngine3FacetPresence
        let regionDesignPresence: GenerationEngine3FacetPresence
        let geometryPresence: GenerationEngine3FacetPresence
        let paintabilityPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testArtworkPlanningFailsClosedOnMismatchedPlanningPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            planningPassID: "planning-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        // Re-run assembly with a mismatched pass against an already-planned collection.
        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: pipeline.decisionCollection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched planning pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        assertLifecycleRemainsAdmitted(run)
        assertPostPlanningFacetsAbsent(on: run)
    }

    func testArtworkPlanAssemblyFailsClosedWhenPlanningDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let provider = try admit(&run, diagnostics: &diagnostics)
        var observations = try makeObservationCollection(for: run)
        var evidenceCollection = try makeEvidenceCollection(for: run)
        let observationPass = GenerationEngine3ObservationPassIdentity("obs-pass-ap-domain")
        let evidencePass = GenerationEngine3VisualEvidencePassIdentity("evidence-pass-ap-domain")
        let interpretationPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-ap-domain")
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-ap-domain")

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

        let intentResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        let intent = try XCTUnwrap(intentResult.assembly?.intent)

        var decisionCollection = makeDecisionCollection(for: intent)
        XCTAssertTrue(
            try GenerationEngine3PreservationPlanner.plan(
                intent: intent,
                planningPassIdentity: planningPass,
                into: &run,
                decisionCollection: &decisionCollection,
                diagnostics: &diagnostics
            ).isPlanned
        )

        // Only Preservation Planning present — assembly must fail closed.
        let assembly = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: decisionCollection,
            planningPassIdentity: planningPass,
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(assembly.isAssembled)
        XCTAssertEqual(assembly.error?.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostPlanningFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.7.1 – I3.7.6

    func testRegressionI371ArtworkPlanFramework() throws {
        let context = try GenerationEngine3PlanningDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i371"),
                runIdentity: GenerationEngine3RunIdentity("run-i371"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i371"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i371")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i371"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i371"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-i371")
        )
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("framework.preservation"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "preservationPlanning.mandatoryPreservation:framework",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding.preservation")
        )

        let plan = try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: collection,
            planningConfidence: .moderate
        )

        XCTAssertEqual(decision.category, .preservation)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(
            decision.sourceFindingIdentifier,
            GenerationEngine3ArtisticFindingIdentifier("finding.preservation")
        )
        XCTAssertEqual(plan.decisionCount, 1)
        XCTAssertEqual(plan.kinds, [.preservation])
        XCTAssertTrue(
            plan.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-i371")
            )
        )
    }

    func testRegressionI372PreservationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "i372",
            observationPassID: "obs-pass-i372",
            evidencePassID: "evidence-pass-i372",
            interpretationPassID: "interpretation-pass-i372",
            planningPassID: "planning-pass-i372",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.preservation.isEmpty)
        XCTAssertTrue(
            pipeline.preservation.preservationDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("preservationPlanning.")
            }
        )
        XCTAssertTrue(
            pipeline.preservation.preservationDecisions.allSatisfy {
                $0.decision.category == .preservation
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
    }

    func testRegressionI373SimplificationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "i373",
            observationPassID: "obs-pass-i373",
            evidencePassID: "evidence-pass-i373",
            interpretationPassID: "interpretation-pass-i373",
            planningPassID: "planning-pass-i373",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.simplification.isEmpty)
        XCTAssertTrue(
            pipeline.simplification.simplificationDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("simplificationPlanning.")
            }
        )
        XCTAssertTrue(
            pipeline.simplification.simplificationDecisions.allSatisfy {
                $0.decision.category == .simplification
            }
        )
        // Simplification respects Preservation — both remain in the collection.
        XCTAssertFalse(pipeline.preservation.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
    }

    func testRegressionI374DetailPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "i374",
            observationPassID: "obs-pass-i374",
            evidencePassID: "evidence-pass-i374",
            interpretationPassID: "interpretation-pass-i374",
            planningPassID: "planning-pass-i374",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.detail.isEmpty)
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("detailPlanning.")
            }
        )
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy {
                $0.decision.category == .detail
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
    }

    func testRegressionI375RegionDensityPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "i375",
            observationPassID: "obs-pass-i375",
            evidencePassID: "evidence-pass-i375",
            interpretationPassID: "interpretation-pass-i375",
            planningPassID: "planning-pass-i375",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.regionDensity.isEmpty)
        XCTAssertTrue(
            pipeline.regionDensity.densityDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("regionDensityPlanning.")
            }
        )
        XCTAssertTrue(
            pipeline.regionDensity.densityDecisions.allSatisfy {
                $0.decision.category == .regionDensity
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
    }

    func testRegressionI376ArtworkPlanAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(
            reference: "i376",
            observationPassID: "obs-pass-i376",
            evidencePassID: "evidence-pass-i376",
            interpretationPassID: "interpretation-pass-i376",
            planningPassID: "planning-pass-i376",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3ArtworkPlanAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 4)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups
        )
        XCTAssertFalse(pipeline.assembly.plan.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.planningConfidence,
            pipeline.assembly.plan.planningConfidence
        )
        // Assembly does not create decisions — same identifiers as the collection.
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostPlanningFacetsAbsent(on: run)
    }

    // MARK: - Planning domain bindings

    func testPlanningDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkPlanning(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.preservation.preservationDecisions.allSatisfy {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0.decision) == .preservation
            }
        )
        XCTAssertTrue(
            pipeline.simplification.simplificationDecisions.allSatisfy {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0.decision) == .simplification
            }
        )
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0.decision) == .detail
            }
        )
        XCTAssertTrue(
            pipeline.regionDensity.densityDecisions.allSatisfy {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0.decision) == .regionDensity
            }
        )
    }
}
