//
//  GenerationEngine3PreservationPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Preservation Planning.
//  No Simplification / Detail / Region Density Planning, Artwork Plan
//  Assembly, Artwork Authoring, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PreservationPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-preservation-planning",
        artworkID: String = "artwork-preservation-planning",
        configID: String = "config-preservation-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-preservation-planning")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-preservation-planning-1"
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
                detail: "Test fixture admission failed for Preservation Planning."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-preservation-planning-1"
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
        observationPassID: String = "obs-pass-preservation-planning-1",
        evidencePassID: String = "evidence-pass-preservation-planning-1"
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
        interpretationPassID: String = "interpretation-pass-preservation-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-preservation-1"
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
        reference: String = "fixture-preservation-planning-1",
        observationPassID: String = "obs-pass-preservation-planning-1",
        evidencePassID: String = "evidence-pass-preservation-planning-1",
        interpretationPassID: String = "interpretation-pass-preservation-1"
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
                detail: "Test fixture Artistic Intent assembly failed for Preservation Planning."
            )
        }
        return assembly.intent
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

    // MARK: - Preservation Planning Decision creation

    func testPreservationPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-preservation-1")
        let framework = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.mandatoryPreservation.0"),
            category: .preservation,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "preservationPlanning.mandatoryPreservation:structuralFinding.preservationPriority:token",
            sourceFindingIdentifier: sourceFinding
        )

        let preservation = try GenerationEngine3PreservationPlanningDecision(
            kind: .mandatoryPreservation,
            decision: framework
        )

        XCTAssertEqual(preservation.kind, .mandatoryPreservation)
        XCTAssertEqual(preservation.decision, framework)
        XCTAssertEqual(preservation.confidence, .moderate)
        XCTAssertEqual(preservation.context, planningContext)
        XCTAssertEqual(preservation.sourceFindingIdentifier, sourceFinding)
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningDecision.owningDomain,
            .artworkPlanning
        )
    }

    func testPreservationPlanningDecisionRejectsNonPreservationCategory() {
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
            category: .simplification,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-preservation",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PreservationPlanningDecision(
                kind: .mandatoryPreservation,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPreservationPlanningDecisionRequiresFindingLineage() {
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
            category: .preservation,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "preservationPlanning.mandatoryPreservation:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PreservationPlanningDecision(
                kind: .mandatoryPreservation,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPreservationPlanningKindCatalogue() {
        let expected: [GenerationEngine3PreservationPlanningKind] = [
            .criticalStructure,
            .essentialForm,
            .highPriorityFeature,
            .mandatoryPreservation,
            .preservationHierarchy,
            .preservationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PreservationPlanningKind.allCases, expected)
    }

    // MARK: - Artistic Intent → Planning Decision transformation

    func testPreservationPlannerTransformsIntentIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-preservation-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning")
        }

        XCTAssertFalse(planning.isEmpty)
        XCTAssertEqual(planning.count, decisionCollection.count)
        XCTAssertEqual(planning.count, intent.findingCount)
        XCTAssertEqual(planning.sourceIdentity, intent.context.sourceIdentity)
        XCTAssertEqual(planning.runIdentity, run.runIdentity)
        XCTAssertEqual(planning.interpretationPassIdentity, intent.context.interpretationPassIdentity)
        XCTAssertEqual(planning.planningPassIdentity, planningPass)

        for decision in planning.preservationDecisions {
            XCTAssertEqual(decision.category, .preservation)
            XCTAssertNotNil(decision.sourceFindingIdentifier)
        }

        // Planning decisions only — CAM facets/lifecycle unchanged; no Artwork Plan facet write.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(decisionCollection.decisions(in: .simplification).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .detail).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionDensity).count, 0)
    }

    func testPreservationPlannerRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let policy = GenerationEngine3PreservationPlanningPolicy(
            kinds: [.mandatoryPreservation, .criticalStructure]
        )

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            policy: policy,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-preservation-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning")
        }

        XCTAssertFalse(planning.kinds.contains(where: {
            $0 != .mandatoryPreservation && $0 != .criticalStructure
        }))
        XCTAssertEqual(
            Set(planning.kinds),
            Set(planning.kinds).intersection([.mandatoryPreservation, .criticalStructure])
        )
    }

    func testFindingKindToPreservationPlanningKindMapping() {
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .structuralImportance),
            .criticalStructure
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .preservationPriority),
            .mandatoryPreservation
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .dominantStructuralForm),
            .essentialForm
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .supportingStructuralForm),
            .essentialForm
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .structuralHierarchy),
            .preservationHierarchy
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forStructuralFinding: .structuralCoherence),
            .preservationConfidence
        )

        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forColourFinding: .colourContinuitySignificance),
            .mandatoryPreservation
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forColourFinding: .colourImportance),
            .highPriorityFeature
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forSpatialFinding: .spatialImportance),
            .criticalStructure
        )
        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forSpatialFinding: .spatialContinuity),
            .mandatoryPreservation
        )

        XCTAssertEqual(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forCategory: .preservation),
            .mandatoryPreservation
        )
        XCTAssertNil(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forCategory: .detail)
        )
        XCTAssertNil(
            GenerationEngine3PreservationPlanningPolicy.planningKind(forCategory: .simplification)
        )
    }

    func testManualIntentTransformsToPreservationDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-manual"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-manual")
        )
        let findings = [
            makeManualIntentFinding(
                id: "structuralFinding.preservationPriority.0",
                category: .preservation,
                descriptor: "structuralFinding.preservationPriority:boundary-a",
                ordinal: 0,
                context: intentContext
            ),
            makeManualIntentFinding(
                id: "structuralFinding.structuralImportance.1",
                category: .structuralImportance,
                descriptor: "structuralFinding.structuralImportance:mass-a",
                ordinal: 1,
                context: intentContext
            ),
            makeManualIntentFinding(
                id: "structuralFinding.dominantStructuralForm.2",
                category: .significance,
                descriptor: "structuralFinding.dominantStructuralForm:form-a",
                ordinal: 2,
                context: intentContext
            ),
        ]
        let group = try GenerationEngine3ArtisticFindingGroup(kind: .structural, findings: findings)
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-manual"
        )

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-manual"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning from manual Intent")
        }

        XCTAssertEqual(
            planning.kinds,
            [.mandatoryPreservation, .criticalStructure, .essentialForm]
        )
        XCTAssertEqual(planning.count, 3)
        XCTAssertEqual(
            planning.preservationDecisions.map(\.sourceFindingIdentifier),
            findings.map(\.identifier)
        )
    }

    // MARK: - Artistic Intent lineage preservation

    func testPreservationDecisionsPreserveArtisticIntentLineage() throws {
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

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning")
        }

        let findingIDs = Set(intent.orderedFindings.map(\.identifier))
        for item in planning.preservationDecisions {
            XCTAssertTrue(
                item.context.preservesArtisticIntentLineage(
                    of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
                )
            )
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
            ))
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

    func testPreservationDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-preservation-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning")
        }

        XCTAssertEqual(
            planning.preservationDecisions.map(\.ordinal),
            Array(0..<UInt64(planning.count))
        )
        XCTAssertEqual(
            decisionCollection.ordered.map(\.identifier),
            planning.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            decisionCollection.ordered,
            decisionCollection.ordered.sorted()
        )
    }

    // MARK: - Diagnostics recording

    func testPreservationPlannerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-preservation-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Preservation Planning")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["preservationDecisionCount"],
            String(planning.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            planning.kinds.map(\.rawValue).joined(separator: ",")
        )
    }

    func testPreservationPlannerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let emptyIntentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-empty"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-empty")
        )
        let emptyIntent = GenerationEngine3ArtisticIntent(
            context: emptyIntentContext,
            groups: [],
            interpretationConfidence: .ambiguous
        )
        var decisionCollection = makeDecisionCollection(
            for: emptyIntent,
            planningPassID: "planning-pass-empty"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: emptyIntent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Intent")
        }

        XCTAssertEqual(error.domain, .artworkPlanning)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testPreservationPlanningIsRepeatable() throws {
        var runA = makeRun(runID: "run-preservation-a")
        var diagnosticsA = makeCollector(for: runA)
        let intentA = try prepareArtisticIntent(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-preservation-repeat"
        )
        var decisionsA = makeDecisionCollection(for: intentA, planningPassID: "planning-pass-repeat")

        let resultA = try GenerationEngine3PreservationPlanner.plan(
            intent: intentA,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-preservation-b")
        var diagnosticsB = makeCollector(for: runB)
        let intentB = try prepareArtisticIntent(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-preservation-repeat"
        )
        // Align planning context identities that differ only by run — compare decision content shape.
        var decisionsB = makeDecisionCollection(for: intentB, planningPassID: "planning-pass-repeat")

        let resultB = try GenerationEngine3PreservationPlanner.plan(
            intent: intentB,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .planned(planningA) = resultA,
            case let .planned(planningB) = resultB
        else {
            return XCTFail("Expected both Preservation Planning passes to succeed")
        }

        XCTAssertEqual(planningA.count, planningB.count)
        XCTAssertEqual(planningA.kinds, planningB.kinds)
        XCTAssertEqual(
            planningA.preservationDecisions.map(\.descriptor),
            planningB.preservationDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            planningA.preservationDecisions.map(\.confidence),
            planningB.preservationDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(planningA.preservationDecisions.map(\.descriptor)),
            planningA.preservationDecisions.map(\.descriptor)
        )
    }

    func testPreservationPlannerRejectsMismatchedPlanningPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-a"
        )

        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched planning pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }
}
