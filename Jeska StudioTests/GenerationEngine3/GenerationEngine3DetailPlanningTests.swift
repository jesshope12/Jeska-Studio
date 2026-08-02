//
//  GenerationEngine3DetailPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Detail Planning.
//  No Region Density Planning, Artwork Plan Assembly, Artwork Authoring,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3DetailPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-detail-planning",
        artworkID: String = "artwork-detail-planning",
        configID: String = "config-detail-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-detail-planning")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-detail-planning-1"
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
                detail: "Test fixture admission failed for Detail Planning."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-detail-planning-1"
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
        observationPassID: String = "obs-pass-detail-planning-1",
        evidencePassID: String = "evidence-pass-detail-planning-1"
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
        interpretationPassID: String = "interpretation-pass-detail-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-detail-1"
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
        reference: String = "fixture-detail-planning-1",
        observationPassID: String = "obs-pass-detail-planning-1",
        evidencePassID: String = "evidence-pass-detail-planning-1",
        interpretationPassID: String = "interpretation-pass-detail-1"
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
                detail: "Test fixture Artistic Intent assembly failed for Detail Planning."
            )
        }
        return assembly.intent
    }

    private func prepareUpstreamPlanning(
        intent: GenerationEngine3ArtisticIntent,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        planningPassID: String = "planning-pass-detail-1"
    ) throws -> (
        preservation: GenerationEngine3PreservationPlanning,
        simplification: GenerationEngine3SimplificationPlanning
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
                detail: "Test fixture Preservation Planning failed for Detail Planning."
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
                detail: "Test fixture Simplification Planning failed for Detail Planning."
            )
        }

        return (preservation, simplification)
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

    // MARK: - Detail Planning Decision creation

    func testDetailPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-detail-1")
        let framework = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("detailPlanning.detailEmphasis.0"),
            category: .detail,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "detailPlanning.detailEmphasis:structuralFinding.dominantStructuralForm:token",
            sourceFindingIdentifier: sourceFinding
        )

        let detail = try GenerationEngine3DetailPlanningDecision(
            kind: .detailEmphasis,
            decision: framework
        )

        XCTAssertEqual(detail.kind, .detailEmphasis)
        XCTAssertEqual(detail.decision, framework)
        XCTAssertEqual(detail.confidence, .moderate)
        XCTAssertEqual(detail.context, planningContext)
        XCTAssertEqual(detail.sourceFindingIdentifier, sourceFinding)
        XCTAssertEqual(GenerationEngine3DetailPlanningDecision.owningDomain, .artworkPlanning)
    }

    func testDetailPlanningDecisionRejectsNonDetailCategory() {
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
            category: .regionDensity,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-detail",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3DetailPlanningDecision(kind: .detailEmphasis, decision: decision)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testDetailPlanningDecisionRequiresFindingLineage() {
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
            category: .detail,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "detailPlanning.detailEmphasis:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3DetailPlanningDecision(kind: .detailEmphasis, decision: decision)
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testDetailPlanningKindCatalogue() {
        let expected: [GenerationEngine3DetailPlanningKind] = [
            .detailEmphasis,
            .detailAllocation,
            .detailHierarchy,
            .detailPriority,
            .detailDistribution,
            .detailConfidence,
        ]
        XCTAssertEqual(GenerationEngine3DetailPlanningKind.allCases, expected)
    }

    // MARK: - Artistic Intent → Detail Planning Decision transformation

    func testDetailPlannerTransformsIntentIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = "planning-pass-detail-1"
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPass),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Detail Planning")
        }

        XCTAssertFalse(planning.isEmpty)
        XCTAssertEqual(planning.count, decisionCollection.decisions(in: .detail).count)
        XCTAssertEqual(planning.sourceIdentity, intent.context.sourceIdentity)
        XCTAssertEqual(planning.runIdentity, run.runIdentity)
        XCTAssertEqual(planning.interpretationPassIdentity, intent.context.interpretationPassIdentity)

        for decision in planning.detailDecisions {
            XCTAssertEqual(decision.category, .detail)
            XCTAssertNotNil(decision.sourceFindingIdentifier)
        }

        XCTAssertEqual(decisionCollection.decisions(in: .preservation).count, preservationCountBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .simplification).count, simplificationCountBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .regionDensity).count, 0)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testFindingKindToDetailPlanningKindMapping() {
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forStructuralFinding: .dominantStructuralForm),
            .detailEmphasis
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forStructuralFinding: .supportingStructuralForm),
            .detailAllocation
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forStructuralFinding: .structuralImportance),
            .detailPriority
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forStructuralFinding: .structuralHierarchy),
            .detailHierarchy
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forColourFinding: .colourRelationships),
            .detailDistribution
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forSpatialFinding: .spatialEmphasis),
            .detailEmphasis
        )
        XCTAssertEqual(
            GenerationEngine3DetailPlanningPolicy.planningKind(forCategory: .detail),
            .detailAllocation
        )
        XCTAssertNil(
            GenerationEngine3DetailPlanningPolicy.planningKind(forCategory: .simplification)
        )
    }

    // MARK: - Preservation constraint enforcement

    func testDetailPlannerRejectsEmptyPreservationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-empty-preservation"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-empty-preservation")
        )
        let finding = makeManualIntentFinding(
            id: "structuralFinding.structuralHierarchy.0",
            category: .structuralImportance,
            descriptor: "structuralFinding.structuralHierarchy:token",
            context: intentContext
        )
        let group = try GenerationEngine3ArtisticFindingGroup(kind: .structural, findings: [finding])
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-empty-preservation"
        )
        let emptyPreservation = GenerationEngine3PreservationPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-empty-preservation"),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            preservationDecisions: []
        )
        let simplification = GenerationEngine3SimplificationPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-empty-preservation"),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            simplificationDecisions: [
                try GenerationEngine3SimplificationPlanningDecision(
                    kind: .simplificationHierarchy,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationHierarchy.0"),
                        category: .simplification,
                        confidence: .moderate,
                        context: decisionCollection.context,
                        ordinal: 0,
                        descriptor: "simplificationPlanning.simplificationHierarchy:token",
                        sourceFindingIdentifier: finding.identifier
                    )
                )
            ]
        )

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: emptyPreservation,
            simplificationPlanning: simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-empty-preservation"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Preservation Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    func testDetailPlannerRejectsContradictoryHardPreservationAndSimplificationAction() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-contradiction"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-contradiction")
        )
        let finding = makeManualIntentFinding(
            id: "structuralFinding.supportingStructuralForm.0",
            category: .significance,
            descriptor: "structuralFinding.supportingStructuralForm:support-a",
            context: intentContext
        )
        let group = try GenerationEngine3ArtisticFindingGroup(kind: .structural, findings: [finding])
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-contradiction")
        )
        var decisionCollection = GenerationEngine3PlanningDecisionCollection(context: planningContext)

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
                        descriptor: "preservationPlanning.essentialForm:token",
                        sourceFindingIdentifier: finding.identifier
                    )
                )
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
                    kind: .simplificationEligibility,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationEligibility.0"),
                        category: .simplification,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "simplificationPlanning.simplificationEligibility:token",
                        sourceFindingIdentifier: finding.identifier
                    )
                )
            ]
        )

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: simplification,
            planningPassIdentity: planningContext.planningPassIdentity,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for contradictory upstream planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.decisions(in: .detail).isEmpty)
    }

    // MARK: - Simplification constraint enforcement

    func testDetailPlannerNeverConcentratesDetailOnSimplificationActionFindings() throws {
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-detail-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Detail Planning")
        }

        let simplificationActionFindings = GenerationEngine3DetailPlanningPolicy
            .simplificationActionFindingIdentifiers(from: upstream.simplification)

        for decision in planning.detailDecisions {
            let findingID = try XCTUnwrap(decision.sourceFindingIdentifier)
            if simplificationActionFindings.contains(findingID) {
                XCTAssertFalse(
                    GenerationEngine3DetailPlanningPolicy.isDetailConcentrationKind(decision.kind),
                    "Simplification-action finding must not receive detail concentration kind \(decision.kind.rawValue)"
                )
            }
        }
    }

    func testDetailProposalsFilterSimplificationActionConcentration() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-filter"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-filter")
        )

        let simplifyFinding = makeManualIntentFinding(
            id: "structuralFinding.supportingStructuralForm.0",
            category: .significance,
            descriptor: "structuralFinding.supportingStructuralForm:support-a",
            ordinal: 0,
            context: intentContext
        )
        let hierarchyFinding = makeManualIntentFinding(
            id: "structuralFinding.structuralHierarchy.1",
            category: .structuralImportance,
            descriptor: "structuralFinding.structuralHierarchy:hierarchy-a",
            ordinal: 1,
            context: intentContext
        )
        let emphasisFinding = makeManualIntentFinding(
            id: "structuralFinding.dominantStructuralForm.2",
            category: .significance,
            descriptor: "structuralFinding.dominantStructuralForm:form-a",
            ordinal: 2,
            context: intentContext
        )
        let group = try GenerationEngine3ArtisticFindingGroup(
            kind: .structural,
            findings: [simplifyFinding, hierarchyFinding, emphasisFinding]
        )
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-filter")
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
                        identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.essentialForm.2"),
                        category: .preservation,
                        confidence: .strong,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "preservationPlanning.essentialForm:form-a",
                        sourceFindingIdentifier: emphasisFinding.identifier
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
                        sourceFindingIdentifier: hierarchyFinding.identifier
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
                    kind: .simplificationEligibility,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationEligibility.0"),
                        category: .simplification,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 0,
                        descriptor: "simplificationPlanning.simplificationEligibility:support-a",
                        sourceFindingIdentifier: simplifyFinding.identifier
                    )
                ),
                try GenerationEngine3SimplificationPlanningDecision(
                    kind: .simplificationHierarchy,
                    decision: GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationHierarchy.1"),
                        category: .simplification,
                        confidence: .moderate,
                        context: planningContext,
                        ordinal: 1,
                        descriptor: "simplificationPlanning.simplificationHierarchy:hierarchy-a",
                        sourceFindingIdentifier: hierarchyFinding.identifier
                    )
                ),
            ]
        )

        let proposals = try GenerationEngine3DetailPlanningPolicy.default.proposals(
            from: intent,
            respectingPreservation: preservation,
            respectingSimplification: simplification
        )

        XCTAssertFalse(
            proposals.contains {
                $0.sourceFindingIdentifier == simplifyFinding.identifier
                    && GenerationEngine3DetailPlanningPolicy.isDetailConcentrationKind($0.kind)
            }
        )
        XCTAssertTrue(
            proposals.contains {
                $0.sourceFindingIdentifier == emphasisFinding.identifier
                    && $0.kind == .detailEmphasis
            }
        )
        XCTAssertTrue(
            proposals.contains {
                $0.sourceFindingIdentifier == hierarchyFinding.identifier
                    && $0.kind == .detailHierarchy
            }
        )
    }

    func testDetailPlannerRejectsEmptySimplificationPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-detail-1")
        let preservationResult = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(preservation) = preservationResult else {
            return XCTFail("Expected Preservation Planning for empty-simplification test")
        }

        let emptySimplification = GenerationEngine3SimplificationPlanning(
            sourceIdentity: intent.context.sourceIdentity,
            interpretationPassIdentity: intent.context.interpretationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            simplificationDecisions: []
        )

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            simplificationPlanning: emptySimplification,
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

    // MARK: - Artistic Intent lineage preservation

    func testDetailDecisionsPreserveArtisticIntentLineage() throws {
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Detail Planning")
        }

        let findingIDs = Set(intent.orderedFindings.map(\.identifier))
        for item in planning.detailDecisions {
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

    func testDetailDecisionOrderingIsDeterministic() throws {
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-detail-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Detail Planning")
        }

        let detailOrdered = decisionCollection.decisions(in: .detail)
        XCTAssertEqual(detailOrdered.map(\.identifier), planning.decisions.map(\.identifier))
        XCTAssertEqual(detailOrdered, detailOrdered.sorted())
    }

    // MARK: - Diagnostics recording

    func testDetailPlannerRecordsSuccessDiagnostics() throws {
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-detail-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Detail Planning")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.metadata.entries["detailDecisionCount"], String(planning.count))
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            planning.kinds.map(\.rawValue).joined(separator: ",")
        )
    }

    func testDetailPlannerRecordsRejectionDiagnostics() throws {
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

        let result = try GenerationEngine3DetailPlanner.plan(
            intent: intent,
            preservationPlanning: upstream.preservation,
            simplificationPlanning: upstream.simplification,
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

    func testDetailPlanningIsRepeatable() throws {
        var runA = makeRun(runID: "run-detail-a")
        var diagnosticsA = makeCollector(for: runA)
        let intentA = try prepareArtisticIntent(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-detail-repeat"
        )
        var decisionsA = makeDecisionCollection(for: intentA, planningPassID: "planning-pass-repeat")
        let upstreamA = try prepareUpstreamPlanning(
            intent: intentA,
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA,
            planningPassID: "planning-pass-repeat"
        )
        let resultA = try GenerationEngine3DetailPlanner.plan(
            intent: intentA,
            preservationPlanning: upstreamA.preservation,
            simplificationPlanning: upstreamA.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-detail-b")
        var diagnosticsB = makeCollector(for: runB)
        let intentB = try prepareArtisticIntent(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-detail-repeat"
        )
        var decisionsB = makeDecisionCollection(for: intentB, planningPassID: "planning-pass-repeat")
        let upstreamB = try prepareUpstreamPlanning(
            intent: intentB,
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB,
            planningPassID: "planning-pass-repeat"
        )
        let resultB = try GenerationEngine3DetailPlanner.plan(
            intent: intentB,
            preservationPlanning: upstreamB.preservation,
            simplificationPlanning: upstreamB.simplification,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .planned(planningA) = resultA,
            case let .planned(planningB) = resultB
        else {
            return XCTFail("Expected both Detail Planning passes to succeed")
        }

        XCTAssertEqual(planningA.count, planningB.count)
        XCTAssertEqual(planningA.kinds, planningB.kinds)
        XCTAssertEqual(
            planningA.detailDecisions.map(\.descriptor),
            planningB.detailDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            planningA.detailDecisions.map(\.confidence),
            planningB.detailDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(planningA.detailDecisions.map(\.descriptor)),
            planningA.detailDecisions.map(\.descriptor)
        )
    }
}
