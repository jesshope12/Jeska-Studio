//
//  GenerationEngine3SimplificationPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Simplification Planning.
//  No Detail / Region Density Planning, Artwork Plan Assembly,
//  Artwork Authoring, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SimplificationPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-simplification-planning",
        artworkID: String = "artwork-simplification-planning",
        configID: String = "config-simplification-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-simplification-planning")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-simplification-planning-1"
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
                detail: "Test fixture admission failed for Simplification Planning."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-simplification-planning-1"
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
        observationPassID: String = "obs-pass-simplification-planning-1",
        evidencePassID: String = "evidence-pass-simplification-planning-1"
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
        interpretationPassID: String = "interpretation-pass-simplification-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-simplification-1"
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
        reference: String = "fixture-simplification-planning-1",
        observationPassID: String = "obs-pass-simplification-planning-1",
        evidencePassID: String = "evidence-pass-simplification-planning-1",
        interpretationPassID: String = "interpretation-pass-simplification-1"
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
                detail: "Test fixture Artistic Intent assembly failed for Simplification Planning."
            )
        }
        return assembly.intent
    }

    private func preparePreservationPlanning(
        intent: GenerationEngine3ArtisticIntent,
        into run: inout GenerationEngine3Run,
        decisionCollection: inout GenerationEngine3PlanningDecisionCollection,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        planningPassID: String = "planning-pass-simplification-1"
    ) throws -> GenerationEngine3PreservationPlanning {
        let result = try GenerationEngine3PreservationPlanner.plan(
            intent: intent,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .planned(planning) = result else {
            throw GenerationEngine3ContractError(
                domain: .artworkPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Preservation Planning failed for Simplification Planning."
            )
        }
        return planning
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

    // MARK: - Simplification Planning Decision creation

    func testSimplificationPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-simplification-1")
        let framework = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("simplificationPlanning.simplificationEligibility.0"),
            category: .simplification,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "simplificationPlanning.simplificationEligibility:structuralFinding.supportingStructuralForm:token",
            sourceFindingIdentifier: sourceFinding
        )

        let simplification = try GenerationEngine3SimplificationPlanningDecision(
            kind: .simplificationEligibility,
            decision: framework
        )

        XCTAssertEqual(simplification.kind, .simplificationEligibility)
        XCTAssertEqual(simplification.decision, framework)
        XCTAssertEqual(simplification.confidence, .moderate)
        XCTAssertEqual(simplification.context, planningContext)
        XCTAssertEqual(simplification.sourceFindingIdentifier, sourceFinding)
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningDecision.owningDomain,
            .artworkPlanning
        )
    }

    func testSimplificationPlanningDecisionRejectsNonSimplificationCategory() {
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
            category: .detail,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-simplification",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3SimplificationPlanningDecision(
                kind: .simplificationEligibility,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSimplificationPlanningDecisionRequiresFindingLineage() {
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
            category: .simplification,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "simplificationPlanning.simplificationEligibility:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SimplificationPlanningDecision(
                kind: .simplificationEligibility,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSimplificationPlanningKindCatalogue() {
        let expected: [GenerationEngine3SimplificationPlanningKind] = [
            .simplificationEligibility,
            .simplificationPriority,
            .reductionTolerance,
            .structuralSimplificationLimit,
            .simplificationHierarchy,
            .simplificationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3SimplificationPlanningKind.allCases, expected)
    }

    // MARK: - Artistic Intent → Simplification Planning Decision transformation

    func testSimplificationPlannerTransformsIntentIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let planningPass = "planning-pass-simplification-1"
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: planningPass
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let preservationCountBefore = decisionCollection.decisions(in: .preservation).count

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPass),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Simplification Planning")
        }

        XCTAssertFalse(planning.isEmpty)
        XCTAssertEqual(planning.count, decisionCollection.decisions(in: .simplification).count)
        XCTAssertEqual(planning.sourceIdentity, intent.context.sourceIdentity)
        XCTAssertEqual(planning.runIdentity, run.runIdentity)
        XCTAssertEqual(planning.interpretationPassIdentity, intent.context.interpretationPassIdentity)
        XCTAssertEqual(
            planning.planningPassIdentity,
            GenerationEngine3ArtworkPlanningPassIdentity(planningPass)
        )

        for decision in planning.simplificationDecisions {
            XCTAssertEqual(decision.category, .simplification)
            XCTAssertNotNil(decision.sourceFindingIdentifier)
        }

        // Preservation decisions remain; no detail/density; CAM unchanged.
        XCTAssertEqual(decisionCollection.decisions(in: .preservation).count, preservationCountBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .detail).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionDensity).count, 0)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testFindingKindToSimplificationPlanningKindMapping() {
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forStructuralFinding: .supportingStructuralForm),
            .simplificationEligibility
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forStructuralFinding: .structuralImportance),
            .simplificationPriority
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forStructuralFinding: .preservationPriority),
            .structuralSimplificationLimit
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forStructuralFinding: .structuralHierarchy),
            .simplificationHierarchy
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forColourFinding: .colourHarmony),
            .reductionTolerance
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forSpatialFinding: .spatialRelationships),
            .simplificationEligibility
        )
        XCTAssertEqual(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forCategory: .simplification),
            .simplificationEligibility
        )
        XCTAssertNil(
            GenerationEngine3SimplificationPlanningPolicy.planningKind(forCategory: .detail)
        )
    }

    // MARK: - Preservation constraint enforcement

    func testSimplificationPlannerNeverContradictsHardPreservation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-simplification-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Simplification Planning")
        }

        let hardProtected = GenerationEngine3SimplificationPlanningPolicy
            .hardProtectedFindingIdentifiers(from: preservation)

        for decision in planning.simplificationDecisions {
            let findingID = try XCTUnwrap(decision.sourceFindingIdentifier)
            if hardProtected.contains(findingID) {
                XCTAssertFalse(
                    GenerationEngine3SimplificationPlanningPolicy.isSimplificationActionKind(decision.kind),
                    "Hard-protected finding \(findingID) must not receive simplification action kind \(decision.kind.rawValue)"
                )
            }
        }
    }

    func testSimplificationProposalsFilterHardProtectedActionKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-constraint"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-constraint")
        )

        let protectedFinding = makeManualIntentFinding(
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
        let group = try GenerationEngine3ArtisticFindingGroup(
            kind: .structural,
            findings: [protectedFinding, hierarchyFinding]
        )
        let intent = GenerationEngine3ArtisticIntent(
            context: intentContext,
            groups: [group],
            interpretationConfidence: .strong
        )

        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-constraint")
        )

        // Hard-protect the supporting form finding only.
        let preservationDecision = try GenerationEngine3PreservationPlanningDecision(
            kind: .essentialForm,
            decision: GenerationEngine3PlanningDecision(
                identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.essentialForm.0"),
                category: .preservation,
                confidence: .strong,
                context: planningContext,
                ordinal: 0,
                descriptor: "preservationPlanning.essentialForm:structuralFinding.supportingStructuralForm:support-a",
                sourceFindingIdentifier: protectedFinding.identifier
            )
        )
        let softPreservation = try GenerationEngine3PreservationPlanningDecision(
            kind: .preservationHierarchy,
            decision: GenerationEngine3PlanningDecision(
                identifier: GenerationEngine3PlanningDecisionIdentifier("preservationPlanning.preservationHierarchy.1"),
                category: .preservation,
                confidence: .moderate,
                context: planningContext,
                ordinal: 1,
                descriptor: "preservationPlanning.preservationHierarchy:structuralFinding.structuralHierarchy:hierarchy-a",
                sourceFindingIdentifier: hierarchyFinding.identifier
            )
        )
        let preservation = GenerationEngine3PreservationPlanning(
            sourceIdentity: intentContext.sourceIdentity,
            interpretationPassIdentity: intentContext.interpretationPassIdentity,
            planningPassIdentity: planningContext.planningPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            preservationDecisions: [preservationDecision, softPreservation]
        )

        let proposals = try GenerationEngine3SimplificationPlanningPolicy.default.proposals(
            from: intent,
            respecting: preservation
        )

        XCTAssertFalse(
            proposals.contains {
                $0.sourceFindingIdentifier == protectedFinding.identifier
                    && GenerationEngine3SimplificationPlanningPolicy.isSimplificationActionKind($0.kind)
            }
        )
        XCTAssertTrue(
            proposals.contains {
                $0.sourceFindingIdentifier == hierarchyFinding.identifier
                    && $0.kind == .simplificationHierarchy
            }
        )
    }

    func testSimplificationPlannerRejectsEmptyPreservationPlanning() throws {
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

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: emptyPreservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-empty-preservation"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Preservation Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Artistic Intent lineage preservation

    func testSimplificationDecisionsPreserveArtisticIntentLineage() throws {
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
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: "planning-pass-lineage"
        )

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Simplification Planning")
        }

        let findingIDs = Set(intent.orderedFindings.map(\.identifier))
        for item in planning.simplificationDecisions {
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

    func testSimplificationDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-simplification-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Simplification Planning")
        }

        let simplificationOrdered = decisionCollection.decisions(in: .simplification)
        XCTAssertEqual(
            simplificationOrdered.map(\.identifier),
            planning.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            simplificationOrdered,
            simplificationOrdered.sorted()
        )
    }

    // MARK: - Diagnostics recording

    func testSimplificationPlannerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(for: intent)
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-simplification-1"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .planned(planning) = result else {
            return XCTFail("Expected successful Simplification Planning")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["simplificationDecisionCount"],
            String(planning.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            planning.kinds.map(\.rawValue).joined(separator: ",")
        )
    }

    func testSimplificationPlannerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let intent = try prepareArtisticIntent(into: &run, diagnostics: &diagnostics)
        var decisionCollection = makeDecisionCollection(
            for: intent,
            planningPassID: "planning-pass-a"
        )
        let preservation = try preparePreservationPlanning(
            intent: intent,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics,
            planningPassID: "planning-pass-a"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SimplificationPlanner.plan(
            intent: intent,
            preservationPlanning: preservation,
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
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testSimplificationPlanningIsRepeatable() throws {
        var runA = makeRun(runID: "run-simplification-a")
        var diagnosticsA = makeCollector(for: runA)
        let intentA = try prepareArtisticIntent(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-simplification-repeat"
        )
        var decisionsA = makeDecisionCollection(for: intentA, planningPassID: "planning-pass-repeat")
        let preservationA = try preparePreservationPlanning(
            intent: intentA,
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA,
            planningPassID: "planning-pass-repeat"
        )
        let resultA = try GenerationEngine3SimplificationPlanner.plan(
            intent: intentA,
            preservationPlanning: preservationA,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-simplification-b")
        var diagnosticsB = makeCollector(for: runB)
        let intentB = try prepareArtisticIntent(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-simplification-repeat"
        )
        var decisionsB = makeDecisionCollection(for: intentB, planningPassID: "planning-pass-repeat")
        let preservationB = try preparePreservationPlanning(
            intent: intentB,
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB,
            planningPassID: "planning-pass-repeat"
        )
        let resultB = try GenerationEngine3SimplificationPlanner.plan(
            intent: intentB,
            preservationPlanning: preservationB,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .planned(planningA) = resultA,
            case let .planned(planningB) = resultB
        else {
            return XCTFail("Expected both Simplification Planning passes to succeed")
        }

        XCTAssertEqual(planningA.count, planningB.count)
        XCTAssertEqual(planningA.kinds, planningB.kinds)
        XCTAssertEqual(
            planningA.simplificationDecisions.map(\.descriptor),
            planningB.simplificationDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            planningA.simplificationDecisions.map(\.confidence),
            planningB.simplificationDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(planningA.simplificationDecisions.map(\.descriptor)),
            planningA.simplificationDecisions.map(\.descriptor)
        )
    }
}
