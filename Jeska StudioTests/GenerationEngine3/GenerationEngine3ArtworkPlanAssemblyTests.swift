//
//  GenerationEngine3ArtworkPlanAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Artwork Plan Assembly.
//  No Artwork Authoring, Region Construction, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkPlanAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-artwork-plan-assembly",
        artworkID: String = "artwork-artwork-plan-assembly",
        configID: String = "config-artwork-plan-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-artwork-plan-assembly")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-artwork-plan-assembly-1"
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
                detail: "Test fixture admission failed for Artwork Plan Assembly."
            )
        }
        return try GenerationEngine3RasterSourceProvider(admittedRecord: record)
    }

    private func makeObservationCollection(
        for run: GenerationEngine3Run,
        passID: String = "obs-pass-artwork-plan-assembly-1"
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
        observationPassID: String = "obs-pass-artwork-plan-assembly-1",
        evidencePassID: String = "evidence-pass-artwork-plan-assembly-1"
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
        interpretationPassID: String = "interpretation-pass-artwork-plan-1"
    ) -> GenerationEngine3ArtisticFindingCollection {
        let context = GenerationEngine3ArtisticFindingContext(
            evidenceContext: evidence.context,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID)
        )
        return GenerationEngine3ArtisticFindingCollection(context: context)
    }

    private func makeDecisionCollection(
        for intent: GenerationEngine3ArtisticIntent,
        planningPassID: String = "planning-pass-artwork-plan-1"
    ) -> GenerationEngine3PlanningDecisionCollection {
        let context = GenerationEngine3PlanningDecisionContext(
            intentContext: intent.context,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
        return GenerationEngine3PlanningDecisionCollection(context: context)
    }

    private func preparePlannedDecisionCollection(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-artwork-plan-assembly-1",
        observationPassID: String = "obs-pass-artwork-plan-assembly-1",
        evidencePassID: String = "evidence-pass-artwork-plan-assembly-1",
        interpretationPassID: String = "interpretation-pass-artwork-plan-1",
        planningPassID: String = "planning-pass-artwork-plan-1"
    ) throws -> (
        intent: GenerationEngine3ArtisticIntent,
        collection: GenerationEngine3PlanningDecisionCollection
    ) {
        let provider = try admit(&run, diagnostics: &diagnostics, reference: reference)
        var observations = try makeObservationCollection(for: run, passID: observationPassID)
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

        let intentResult = try GenerationEngine3ArtisticIntentAssembler.assemble(
            collection: findings,
            interpretationPassIdentity: interpretationPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(intentAssembly) = intentResult else {
            throw GenerationEngine3ContractError(
                domain: .artisticInterpretation,
                kind: .contractUnmet,
                detail: "Test fixture Artistic Intent assembly failed for Artwork Plan Assembly."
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
                detail: "Test fixture Preservation Planning failed for Artwork Plan Assembly."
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
                detail: "Test fixture Simplification Planning failed for Artwork Plan Assembly."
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
                detail: "Test fixture Detail Planning failed for Artwork Plan Assembly."
            )
        }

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

        return (intent, decisionCollection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artwork Plan creation

    func testArtworkPlanCreationFromGroups() throws {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let preservationDecision = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-preservation"),
            category: .preservation,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "preservationPlanning.mandatoryPreservation:token",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )
        let group = try GenerationEngine3PlanningDecisionGroup(
            kind: .preservation,
            decisions: [preservationDecision]
        )
        let plan = try GenerationEngine3ArtworkPlan(
            context: context,
            groups: [group],
            planningConfidence: .strong
        )

        XCTAssertEqual(plan.groupCount, 1)
        XCTAssertEqual(plan.decisionCount, 1)
        XCTAssertEqual(plan.kinds, [.preservation])
        XCTAssertEqual(plan.planningConfidence, .strong)
        XCTAssertEqual(GenerationEngine3ArtworkPlan.owningDomain, .artworkPlanning)
    }

    func testArtworkPlanGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3ArtworkPlanGroupKind.allCases,
            [.preservation, .simplification, .detail, .regionDensity]
        )
        XCTAssertEqual(
            GenerationEngine3ArtworkPlanGroupKind.artworkPlanningDomainGroups,
            [.preservation, .simplification, .detail, .regionDensity]
        )
    }

    func testPlanningDecisionGroupRejectsMismatchedCategory() {
        let context = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1")
        )
        let detailDecision = GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-detail"),
            category: .detail,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "detailPlanning.detailEmphasis:token",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PlanningDecisionGroup(
                kind: .preservation,
                decisions: [detailDecision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Planning Decision grouping

    func testAssemblerOrganisesDecisionsIntoPlanGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        XCTAssertEqual(
            assembly.kinds,
            [.preservation, .simplification, .detail, .regionDensity]
        )
        XCTAssertEqual(assembly.groupCount, 4)
        XCTAssertEqual(assembly.decisionCount, prepared.collection.count)
        XCTAssertFalse(assembly.plan.isEmpty)

        for group in assembly.plan.groups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3ArtworkPlanGroupKind.classifying(decision),
                    group.kind
                )
            }
        }

        // Assembly only — CAM facets/lifecycle unchanged; no authoring.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testAssemblerDoesNotCreateNewPlanningDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let sourceIDs = Set(prepared.collection.ordered.map(\.identifier))

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.collection.decision(for: decision.identifier))
            XCTAssertEqual(decision.sourceFindingIdentifier, source.sourceFindingIdentifier)
            XCTAssertEqual(decision.descriptor, source.descriptor)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
        }
    }

    // MARK: - Deterministic ordering

    func testAssemblyOrderingIsDeterministicByGroupThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .preservation,
            .simplification,
            .detail,
            .regionDensity,
        ])

        for group in assembly.plan.groups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }

        // Group order is policy order; within-group order matches collection order for that category.
        for kind in assembly.kinds {
            let fromCollection = prepared.collection.ordered.filter {
                GenerationEngine3ArtworkPlanGroupKind.classifying($0) == kind
            }
            let fromPlan = assembly.plan.groups.first { $0.kind == kind }?.decisions ?? []
            XCTAssertEqual(fromPlan.map(\.identifier), fromCollection.map(\.identifier))
        }
    }

    // MARK: - Lineage preservation

    func testAssemblyPreservesPlanningDecisionAndArtisticIntentLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics,
            observationPassID: "obs-pass-lineage",
            evidencePassID: "evidence-pass-lineage",
            interpretationPassID: "interpretation-pass-lineage",
            planningPassID: "planning-pass-lineage"
        )

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        XCTAssertEqual(
            assembly.interpretationPassIdentity,
            GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
        )
        XCTAssertEqual(
            assembly.planningPassIdentity,
            GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        )
        XCTAssertTrue(
            assembly.plan.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
            )
        )
        XCTAssertTrue(
            assembly.plan.belongs(
                to: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
            )
        )

        for decision in assembly.orderedDecisions {
            XCTAssertNotNil(decision.sourceFindingIdentifier)
            XCTAssertTrue(
                decision.context.preservesArtisticIntentLineage(
                    of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
                )
            )
        }
    }

    // MARK: - Provenance preservation

    func testAssemblyPreservesProvenanceIdentities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        XCTAssertEqual(assembly.sourceIdentity, prepared.collection.context.sourceIdentity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(assembly.context, prepared.collection.context)
        XCTAssertEqual(
            assembly.sourceIdentity,
            try XCTUnwrap(run.provenance.sourceIdentity)
        )
        XCTAssertEqual(
            assembly.sourceIdentity,
            try XCTUnwrap(run.canonicalArtwork.identity.sourceIdentity)
        )
    }

    // MARK: - Diagnostics

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Artwork Plan Assembly")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.metadata.entries["decisionCount"], String(assembly.decisionCount))
        XCTAssertEqual(last.metadata.entries["groupCount"], String(assembly.groupCount))
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            assembly.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["planningConfidence"],
            assembly.planningConfidence.rawValue
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePlannedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: prepared.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-mismatch"),
            into: &run,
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

    func testAssemblerRejectsMissingRequiredGroup() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let intentContext = try GenerationEngine3ArtisticFindingContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-missing-group"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-missing-group")
        )
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-missing-group")
        )
        var collection = GenerationEngine3PlanningDecisionCollection(context: planningContext)
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-preservation-only"),
            category: .preservation,
            confidence: .strong,
            descriptor: "preservationPlanning.mandatoryPreservation:token",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-1")
        )

        let result = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: collection,
            planningPassIdentity: planningContext.planningPassIdentity,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when required groups are missing")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Repeatability

    func testArtworkPlanAssemblyIsRepeatable() throws {
        var runA = makeRun(runID: "run-assembly-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try preparePlannedDecisionCollection(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-artwork-plan-assembly-repeat"
        )
        let resultA = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: preparedA.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &runA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-assembly-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try preparePlannedDecisionCollection(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-artwork-plan-assembly-repeat"
        )
        let resultB = try GenerationEngine3ArtworkPlanAssembler.assemble(
            collection: preparedB.collection,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-artwork-plan-1"),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .assembled(assemblyA) = resultA,
            case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both Artwork Plan Assembly passes to succeed")
        }

        XCTAssertEqual(assemblyA.decisionCount, assemblyB.decisionCount)
        XCTAssertEqual(assemblyA.groupCount, assemblyB.groupCount)
        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.planningConfidence, assemblyB.planningConfidence)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.confidence),
            assemblyB.orderedDecisions.map(\.confidence)
        )
        XCTAssertEqual(try roundTrip(assemblyA.plan), assemblyA.plan)
    }

    func testPlanningConfidenceIsWeakestDecisionConfidence() throws {
        XCTAssertEqual(
            try GenerationEngine3ArtworkPlanAssemblyPolicy.planningConfidence(
                from: [
                    GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("a"),
                        category: .preservation,
                        confidence: .strong,
                        context: GenerationEngine3PlanningDecisionContext(
                            artworkIdentity: GenerationEngine3ArtworkIdentity("a"),
                            runIdentity: GenerationEngine3RunIdentity("r"),
                            sourceIdentity: GenerationEngine3SourceIdentity("s"),
                            configurationIdentity: GenerationEngine3ConfigurationIdentity("c"),
                            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("i"),
                            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("p")
                        ),
                        ordinal: 0,
                        descriptor: "a",
                        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("f1")
                    ),
                    GenerationEngine3PlanningDecision(
                        identifier: GenerationEngine3PlanningDecisionIdentifier("b"),
                        category: .detail,
                        confidence: .weak,
                        context: GenerationEngine3PlanningDecisionContext(
                            artworkIdentity: GenerationEngine3ArtworkIdentity("a"),
                            runIdentity: GenerationEngine3RunIdentity("r"),
                            sourceIdentity: GenerationEngine3SourceIdentity("s"),
                            configurationIdentity: GenerationEngine3ConfigurationIdentity("c"),
                            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("i"),
                            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("p")
                        ),
                        ordinal: 1,
                        descriptor: "b",
                        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("f2")
                    ),
                ]
            ),
            .weak
        )
    }
}
