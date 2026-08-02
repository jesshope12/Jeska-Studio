//
//  GenerationEngine3RegionDensityPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Region Density Planning.
//  No Artwork Plan Assembly, Artwork Authoring, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RegionDensityPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-region-density-planning",
        artworkID: String = "artwork-region-density-planning",
        configID: String = "config-region-density-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-region-density-planning")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-region-density-planning-1"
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
                detail: "Test fixture admission failed for Region Density Planning."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-region-density-planning-1"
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
        observationPassID: String = "obs-pass-region-density-planning-1",
        evidencePassID: String = "evidence-pass-region-density-planning-1"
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
        interpretationPassID: String = "interpretation-pass-region-density-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-region-density-1"
    ) -> GenerationEngine3PlanningDecisionCollection {
        let context = GenerationEngine3PlanningDecisionContext(
            intentContext: intent.context,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
        return GenerationEngine3PlanningDecisionCollection(context: context)
    }

    private func prepareArtisticIntent(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-region-density-planning-1",
        observationPassID: String = "obs-pass-region-density-planning-1",
        evidencePassID: String = "evidence-pass-region-density-planning-1",
        interpretationPassID: String = "interpretation-pass-region-density-1"
    ) throws -> GenerationEngine3ArtisticIntent {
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
                detail: "Test fixture Artistic Intent assembly failed for Region Density Planning."
            )
        }
        return assembly.intent
    }

    private func prepareUpstreamPlanning(
        intent: GenerationEngine3ArtisticIntent,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        planningPassID: String = "planning-pass-region-density-1"
    ) throws -> (
        preservation: GenerationEngine3PreservationPlanning,
        simplification: GenerationEngine3SimplificationPlanning,
        detail: GenerationEngine3DetailPlanning
    ) {
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)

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
                detail: "Test fixture Preservation Planning failed for Region Density Planning."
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
                detail: "Test fixture Simplification Planning failed for Region Density Planning."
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
                detail: "Test fixture Detail Planning failed for Region Density Planning."
            )
        }

        return (preservation, simplification, detail)
    }

    private func makeManualIntentFinding(
        id: String,
        category: GenerationEngine3ArtisticFindingCategory,
        descriptor: String,
        confidence: GenerationEngine3ArtisticFindingConfidence = .strong,
        ordinal: UInt64 = 0,
        context: GenerationEngine3ArtisticFindingContext
    ) -> GenerationEngine3ArtisticFinding {
        GenerationEngine3ArtisticFinding(
            identifier: GenerationEngine3ArtisticFindingIdentifier(id),
            category: category,
            confidence: confidence,
            context: context,
            ordinal: ordinal,
            descriptor: descriptor,
            sourceEvidenceIdentifier: GenerationEngine3VisualEvidenceIdentifier("evidence-\(id)")
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Region Density Planning Decision creation

    func testRegionDensityPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-density-1")
        let framework = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("regionDensityPlanning.densityConcentration.0"),
            category: .regionDensity,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "regionDensityPlanning.densityConcentration:structuralFinding.dominantStructuralForm:token",
            sourceFindingIdentifier: sourceFinding
        )

        let density = try GenerationEngine3RegionDensityPlanningDecision(
            kind: .densityConcentration,
            decision: framework
        )

        XCTAssertEqual(density.kind, .densityConcentration)
        XCTAssertEqual(density.decision, framework)
        XCTAssertEqual(density.confidence, .moderate)
        XCTAssertEqual(density.sourceFindingIdentifier, sourceFinding)
        XCTAssertEqual(GenerationEngine3RegionDensityPlanningDecision.owningDomain, .artworkPlanning)
    }

    func testRegionDensityPlanningDecisionRejectsNonRegionDensityCategory() {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let decision = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-wrong-category"),
            category: .palette,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-density",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3RegionDensityPlanningDecision(
                kind: .densityConcentration,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testRegionDensityPlanningDecisionRequiresFindingLineage() {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let decision = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-no-lineage"),
            category: .regionDensity,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "regionDensityPlanning.densityConcentration:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3RegionDensityPlanningDecision(
                kind: .densityConcentration,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testRegionDensityPlanningKindCatalogue() {
        let expected: [GenerationEngine3RegionDensityPlanningKind] = [
            .densityAllocation,
            .densityHierarchy,
            .densityPriority,
            .densityTransitions,
            .densityConcentration,
            .densityConfidence,
        ]
        XCTAssertEqual(GenerationEngine3RegionDensityPlanningKind.allCases, expected)
    }

    // MARK: - Artistic Intent → Region Density Planning Decision transformation

    func testRegionDensityPlannerTransformsIntentIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = "planning-pass-region-density-1"
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: planningPass
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let preservationCountBefore = decisionCollection.decisions(in: .preservation).count
        let simplificationCountBefore = decisionCollection.decisions(in: .simplification).count
        let detailCountBefore = decisionCollection.decisions(in: .detail).count

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPass),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        XCTAssertFalse(planning.isEmpty)
        XCTAssertEqual(planning.count, decisionCollection.decisions(in: .regionDensity).count)
        XCTAssertEqual(planning.sourceIdentity, intent.context.sourceIdentity)
        XCTAssertEqual(planning.runIdentity, run.runIdentity)

        for decision in planning.densityDecisions {
            XCTAssertEqual(decision.category, .regionDensity)
            XCTAssertNotNil(decision.sourceFindingIdentifier)
        }

        XCTAssertEqual(decisionCollection.decisions(in: .preservation).count, preservationCountBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .simplification).count, simplificationCountBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .detail).count, detailCountBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testFindingKindToRegionDensityPlanningKindMapping() {
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forStructuralFinding: .dominantStructuralForm),
            .densityConcentration
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forStructuralFinding: .supportingStructuralForm),
            .densityAllocation
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forStructuralFinding: .structuralImportance),
            .densityPriority
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forStructuralFinding: .structuralHierarchy),
            .densityHierarchy
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forColourFinding: .colourRelationships),
            .densityTransitions
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forSpatialFinding: .spatialEmphasis),
            .densityConcentration
        )
        XCTAssertEqual(
            GenerationEngine3RegionDensityPlanningPolicy.planningKind(forCategory: .detail),
            .densityConcentration
        )
    }

    // MARK: - Preservation constraint enforcement

    func testRegionDensityPlannerRejectsEmptyPreservationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1")

        // Build simplification + detail without using empty preservation in the real chain —
        // inject empty preservation into density planner only.
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let emptyPreservation = GenerationEngine3PreservationPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            preservationDecisions: []
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: emptyPreservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Preservation Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Simplification constraint enforcement

    func testRegionDensityPlannerNeverAppliesDensityActionOnSimplificationActionFindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        let simplificationActionFindings = GenerationEngine3DetailPlanningPolicy
            .simplificationActionFindingIdentifiers(from: upstream.simplification)

        for decision in planning.densityDecisions {
            let findingID = try XCTUnwrap(decision.sourceFindingIdentifier)
            if simplificationActionFindings.contains(findingID) {
                XCTAssertFalse(
                    GenerationEngine3RegionDensityPlanningPolicy.isDensityActionKind(decision.kind),
                    "Simplification-action finding must not receive density action kind \(decision.kind.rawValue)"
                )
            }
        }
    }

    func testRegionDensityPlannerRejectsEmptySimplificationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1")

        let preservationResult = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(preservation) = preservationResult else {
            return XCTFail("Expected Preservation Planning")
        }

        let emptySimplification = GenerationEngine3SimplificationPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            simplificationDecisions: []
        )
        let emptyDetail = GenerationEngine3DetailPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            detailDecisions: []
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: emptySimplification,
            detailPlanning: emptyDetail,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Simplification Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Detail constraint enforcement

    func testRegionDensityPlannerRespectsDetailConcentrationConstraint() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        let detailConcentration = GenerationEngine3RegionDensityPlanningPolicy
            .detailConcentrationFindingIdentifiers(from: upstream.detail)
        let hardProtected = GenerationEngine3SimplificationPlanningPolicy
            .hardProtectedFindingIdentifiers(from: upstream.preservation)

        for decision in planning.densityDecisions where GenerationEngine3RegionDensityPlanningPolicy.isDensityActionKind(decision.kind) {
            let findingID = try XCTUnwrap(decision.sourceFindingIdentifier)
            XCTAssertTrue(
                detailConcentration.contains(findingID) || hardProtected.contains(findingID),
                "Density action requires Detail concentration or hard Preservation"
            )
        }
    }

    func testRegionDensityProposalsFilterWithoutDetailOrHardPreservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-detail-filter"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-detail-filter")
        )

        let concentrationFinding = makeManualIntentFinding(
            id: "structuralFinding.dominantStructuralForm.0",
            category: .significance,
            descriptor: "structuralFinding.dominantStructuralForm:form-a",
            ordinal: 0,
            context: intentContext
        )
        let hierarchyOnlyFinding = makeManualIntentFinding(
            id: "structuralFinding.structuralHierarchy.1",
            category: .structuralImportance,
            descriptor: "structuralFinding.structuralHierarchy:hierarchy-a",
            ordinal: 1,
            context: intentContext
        )
        let group = try GenerationEngine3ArtisticFindingGroup(
            kind: .structural,
            findings: [concentrationFinding, hierarchyOnlyFinding]
        )
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-detail-filter")
        )

        let preservation = GenerationEngine3PreservationPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: planningContext.planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            preservationDecisions: [
                try GenerationEngine3PreservationPlanningDecision(
                    kind: .essentialForm,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.essentialForm.0"),
                        category: .preservation,
                        confidence: .strong,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "preservationPlanning.essentialForm:form-a",
                        sourceFindingIdentifier: concentrationFinding.identifier
                    )
                ),
                try GenerationEngine3PreservationPlanningDecision(
                    kind: .preservationHierarchy,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.preservationHierarchy.1"),
                        category: .preservation,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 1,
                        descriptor: "preservationPlanning.preservationHierarchy:hierarchy-a",
                        sourceFindingIdentifier: hierarchyOnlyFinding.identifier
                    )
                ),
            ]
        )
        let simplification = GenerationEngine3SimplificationPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: planningContext.planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            simplificationDecisions: [
                try GenerationEngine3SimplificationPlanningDecision(
                    kind: .simplificationHierarchy,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationHierarchy.1"),
                        category: .simplification,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "simplificationPlanning.simplificationHierarchy:hierarchy-a",
                        sourceFindingIdentifier: hierarchyOnlyFinding.identifier
                    )
                ),
            ]
        )
        let detail = GenerationEngine3DetailPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: planningContext.planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            detailDecisions: [
                try GenerationEngine3DetailPlanningDecision(
                    kind: .detailEmphasis,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("detailPlanning.detailEmphasis.0"),
                        category: .detail,
                        confidence: .strong,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "detailPlanning.detailEmphasis:form-a",
                        sourceFindingIdentifier: concentrationFinding.identifier
                    )
                ),
                try GenerationEngine3DetailPlanningDecision(
                    kind: .detailHierarchy,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("detailPlanning.detailHierarchy.1"),
                        category: .detail,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 1,
                        descriptor: "detailPlanning.detailHierarchy:hierarchy-a",
                        sourceFindingIdentifier: hierarchyOnlyFinding.identifier
                    )
                ),
            ]
        )

        let proposals = try GenerationEngine3RegionDensityPlanningPolicy.default.proposals(
            from: intent,
            respectingPreservation: preservation,
            respectingSimplification: simplification,
            respectingDetail: detail
        )

        XCTAssertTrue(
            proposals.contains {
                $0.sourceFindingIdentifier == concentrationFinding.identifier
                    && $0.kind == .densityConcentration
            }
        )
        // Hierarchy-only finding may receive densityHierarchy/confidence, not density action.
        XCTAssertFalse(
            proposals.contains {
                $0.sourceFindingIdentifier == hierarchyOnlyFinding.identifier
                    && GenerationEngine3RegionDensityPlanningPolicy.isDensityActionKind($0.kind)
            }
        )
        XCTAssertTrue(
            proposals.contains {
                $0.sourceFindingIdentifier == hierarchyOnlyFinding.identifier
                    && $0.kind == .densityHierarchy
            }
        )
    }

    func testRegionDensityPlannerRejectsEmptyDetailPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1")

        let preservationResult = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(preservation) = preservationResult else {
            return XCTFail("Expected Preservation Planning")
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
            return XCTFail("Expected Simplification Planning")
        }

        let emptyDetail = GenerationEngine3DetailPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            detailDecisions: []
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: simplification,
            detailPlanning: emptyDetail,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Detail Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Artistic Intent lineage preservation

    func testRegionDensityDecisionsPreserveArtisticIntentLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage",
            interpretationPassID: "interpretation-pass-lineage"
        )
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-lineage"
        )
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: "planning-pass-lineage"
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        let findingIDs = Set(intent.orderedFindings.map(\.identifier))
        for item in planning.densityDecisions {
            XCTAssertTrue(
                item.context.preservesArtisticIntentLineage(
                    of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
                )
            )
            let sourceFindingID = try XCTUnwrap(item.sourceFindingIdentifier)
            XCTAssertTrue(findingIDs.contains(sourceFindingID))
        }

        let plan = try GenerationEngine3ArtworkPlan(
            context: decisionCollection.context,
            decisions: decisionCollection,
            planningConfidence: .moderate
        )
        XCTAssertTrue(
            plan.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            )
        )
    }

    // MARK: - Deterministic ordering

    func testRegionDensityDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        let densityOrdered = decisionCollection.decisions(in: .regionDensity)
        XCTAssertEqual(densityOrdered.map(\.identifier), planning.decisions.map(\.identifier))
        XCTAssertEqual(densityOrdered, densityOrdered.sorted())
    }

    // MARK: - Diagnostics recording

    func testRegionDensityPlannerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-region-density-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Region Density Planning")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.metadata.entries["densityDecisionCount"], String(planning.count))
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            planning.kinds.map(\.rawValue).joined(separator: ",")
        )
    }

    func testRegionDensityPlannerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-a"
        )
        let upstream = try prepareUpstreamPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: "planning-pass-a"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            detailPlanning: upstream.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched planning pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        XCTAssertEqual(run.diagnostics.last?.severity, .error)
        XCTAssertEqual(run.diagnostics.last?.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testRegionDensityPlanningIsRepeatable() throws {
        var runA = makeRun(runID: "run-density-a")
        var diagnosticsA = makeCollector(for: runA)
        let intentA = try prepareArtisticIntent(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-region-density-repeat"
        )
        var decisionsA = makeDecisionCollection(for: intentA, planningPassID: "planning-pass-repeat")
        let upstreamA = try prepareUpstreamPlanning(
            intent: intentA,
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA,
            planningPassID: "planning-pass-repeat"
        )
        let resultA = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intentA,
            preservationPlanning: upstreamA.preservation,
            simplificationPlanning: upstreamA.simplification,
            detailPlanning: upstreamA.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-density-b")
        var diagnosticsB = makeCollector(for: runB)
        let intentB = try prepareArtisticIntent(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-region-density-repeat"
        )
        var decisionsB = makeDecisionCollection(for: intentB, planningPassID: "planning-pass-repeat")
        let upstreamB = try prepareUpstreamPlanning(
            intent: intentB,
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB,
            planningPassID: "planning-pass-repeat"
        )
        let resultB = try GenerationEngine3RegionDensityPlanner.plan(
            intent: intentB,
            preservationPlanning: upstreamB.preservation,
            simplificationPlanning: upstreamB.simplification,
            detailPlanning: upstreamB.detail,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .planned(planningA) = resultA,
            case let .planned(planningB) = resultB
        else {
            return XCTFail("Expected both Region Density Planning passes to succeed")
        }

        XCTAssertEqual(planningA.count, planningB.count)
        XCTAssertEqual(planningA.kinds, planningB.kinds)
        XCTAssertEqual(
            planningA.densityDecisions.map(\.descriptor),
            planningB.densityDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            planningA.densityDecisions.map(\.confidence),
            planningB.densityDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(planningA.densityDecisions.map(\.descriptor)),
            planningA.densityDecisions.map(\.descriptor)
        )
    }
}
