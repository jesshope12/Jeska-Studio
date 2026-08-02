//
//  GenerationEngine3RepresentationAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Representation Assembly.
//  No Region Construction, Geometry, Paintability, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RepresentationAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-representation-assembly",
        artworkID: String = "artwork-representation-assembly",
        configID: String = "config-representation-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-representation-assembly")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-representation-assembly-1"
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
                detail: "Test fixture admission failed for Representation Assembly."
            )
        }
    }

    private func makePlanningContext(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-representation-assembly-1"
    ) throws -> GenerationEngine3PlanningDecisionContext {
        try GenerationEngine3PlanningDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-representation-assembly-1"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makePlan(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-representation-assembly-1",
        planningConfidence: GenerationEngine3PlanningConfidence = .strong,
        categories: [GenerationEngine3PlanningDecisionCategory] = [
            .preservation,
            .simplification,
            .detail,
            .regionDensity,
        ]
    ) throws -> GenerationEngine3ArtworkPlan {
        let context = try makePlanningContext(for: run, planningPassID: planningPassID)
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)

        for (index, category) in categories.enumerated() {
            try collection.record(
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.\(category.rawValue).\(index)"
                ),
                category: category,
                confidence: index == 0 ? .strong : .moderate,
                descriptor: "planning.\(category.rawValue):token-\(index)",
                sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier(
                    "finding.\(category.rawValue).\(index)"
                )
            )
        }

        return try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: collection,
            planningConfidence: planningConfidence
        )
    }

    private func makeAuthoringCollection(
        for plan: GenerationEngine3ArtworkPlan,
        authoringPassID: String = "authoring-pass-representation-assembly-1"
    ) -> GenerationEngine3AuthoringDecisionCollection {
        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: plan.context,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        return GenerationEngine3AuthoringDecisionCollection(context: context)
    }

    private func prepareAuthoredDecisionCollection(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        plan: GenerationEngine3ArtworkPlan? = nil,
        authoringPassID: String = "authoring-pass-representation-assembly-1",
        reference: String = "fixture-representation-assembly-1"
    ) throws -> (
        plan: GenerationEngine3ArtworkPlan,
        strategy: GenerationEngine3AuthoringStrategy,
        structural: GenerationEngine3StructuralAuthoring,
        detail: GenerationEngine3DetailAuthoring,
        collection: GenerationEngine3AuthoringDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedPlan = try plan ?? makePlan(for: run)
        var collection = makeAuthoringCollection(
            for: resolvedPlan,
            authoringPassID: authoringPassID
        )
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)

        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: resolvedPlan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Test fixture Authoring Strategy failed for Representation Assembly."
            )
        }

        let structuralResult = try GenerationEngine3StructuralAuthor.author(
            strategy: strategy,
            plan: resolvedPlan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .authored(structural) = structuralResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Test fixture Structural Authoring failed for Representation Assembly."
            )
        }

        let detailResult = try GenerationEngine3DetailAuthor.author(
            structural: structural,
            strategy: strategy,
            plan: resolvedPlan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .authored(detail) = detailResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Test fixture Detail Authoring failed for Representation Assembly."
            )
        }

        return (resolvedPlan, strategy, structural, detail, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artwork Representation creation

    func testArtworkRepresentationCreationFromGroups() throws {
        let context = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let strategyDecision = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-strategy"),
            category: .executionPriority,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "authoringStrategy.executionPriority:preservation:token",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-1")
        )
        let group = try GenerationEngine3AuthoringDecisionGroup(
            kind: .authoringStrategy,
            decisions: [strategyDecision]
        )
        let representation = try GenerationEngine3ArtworkRepresentation(
            context: context,
            groups: [group],
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        XCTAssertEqual(representation.groupCount, 1)
        XCTAssertEqual(representation.decisionCount, 1)
        XCTAssertEqual(representation.kinds, [.authoringStrategy])
        XCTAssertEqual(representation.authoringConfidence, .strong)
        XCTAssertEqual(representation.authoringState, .constructionReady)
        XCTAssertEqual(GenerationEngine3ArtworkRepresentation.owningDomain, .artworkAuthoring)
    }

    func testArtworkRepresentationGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3ArtworkRepresentationGroupKind.allCases,
            [.authoringStrategy, .structuralAuthoring, .detailAuthoring]
        )
        XCTAssertEqual(
            GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups,
            [.authoringStrategy, .structuralAuthoring, .detailAuthoring]
        )
    }

    func testAuthoringDecisionGroupRejectsMismatchedDescriptorLineage() {
        let context = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let detailDecision = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-detail"),
            category: .detail,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "detailAuthoring.detailExecution:detail:token",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3AuthoringDecisionGroup(
                kind: .authoringStrategy,
                decisions: [detailDecision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Authoring Decision grouping

    func testAssemblerOrganisesDecisionsIntoRepresentationGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        XCTAssertEqual(
            assembly.kinds,
            [.authoringStrategy, .structuralAuthoring, .detailAuthoring]
        )
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.decisionCount, prepared.collection.count)
        XCTAssertFalse(assembly.representation.isEmpty)

        for group in assembly.representation.groups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3ArtworkRepresentationGroupKind.classifying(decision),
                    group.kind
                )
            }
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testAssemblerDoesNotCreateNewAuthoringDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let sourceIDs = Set(prepared.collection.ordered.map(\.identifier))

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.collection.decision(for: decision.identifier))
            XCTAssertEqual(decision.sourcePlanningDecisionIdentifier, source.sourcePlanningDecisionIdentifier)
            XCTAssertEqual(decision.descriptor, source.descriptor)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
        }
    }

    // MARK: - Deterministic ordering

    func testAssemblyOrderingIsDeterministicByGroupThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .authoringStrategy,
            .structuralAuthoring,
            .detailAuthoring,
        ])

        for group in assembly.representation.groups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }

        for kind in assembly.kinds {
            let fromCollection = prepared.collection.ordered.filter {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0) == kind
            }
            let fromRepresentation = assembly.representation.groups.first { $0.kind == kind }?.decisions ?? []
            XCTAssertEqual(fromRepresentation.map(\.identifier), fromCollection.map(\.identifier))
        }
    }

    // MARK: - Artwork Plan lineage preservation

    func testAssemblyPreservesArtworkPlanLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-representation-assembly-lineage")
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        let plan = try makePlan(for: run, planningPassID: "planning-pass-lineage")
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics,
            plan: plan,
            authoringPassID: "authoring-pass-lineage",
            reference: "fixture-representation-assembly-lineage"
        )

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        XCTAssertEqual(assembly.planningPassIdentity, planningPass)
        XCTAssertTrue(assembly.representation.preservesArtworkPlanLineage(of: planningPass))
        for decision in assembly.orderedDecisions {
            XCTAssertTrue(decision.context.preservesArtworkPlanLineage(of: planningPass))
            XCTAssertNotNil(decision.sourcePlanningDecisionIdentifier)
        }
    }

    // MARK: - Authoring Decision lineage preservation

    func testAssemblyPreservesAuthoringDecisionLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let structuralIDs = Set(prepared.structural.structuralDecisions.map(\.identifier))
        let detailIDs = Set(prepared.detail.detailDecisions.map(\.identifier))

        XCTAssertEqual(
            Set(assembly.representation.groups.first { $0.kind == .authoringStrategy }?.decisions.map(\.identifier) ?? []),
            strategyIDs
        )
        XCTAssertEqual(
            Set(assembly.representation.groups.first { $0.kind == .structuralAuthoring }?.decisions.map(\.identifier) ?? []),
            structuralIDs
        )
        XCTAssertEqual(
            Set(assembly.representation.groups.first { $0.kind == .detailAuthoring }?.decisions.map(\.identifier) ?? []),
            detailIDs
        )

        XCTAssertTrue(
            assembly.representation.belongs(
                to: GenerationEngine3ArtworkAuthoringPassIdentity(
                    "authoring-pass-representation-assembly-1"
                )
            )
        )
    }

    // MARK: - Aggregate Authoring Confidence

    func testAssemblyAggregatesWeakestAuthoringConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        let expected = try GenerationEngine3RepresentationAssemblyPolicy.authoringConfidence(
            from: prepared.collection.ordered
        )
        XCTAssertEqual(assembly.authoringConfidence, expected)
        XCTAssertEqual(assembly.representation.authoringConfidence, expected)
        XCTAssertEqual(
            assembly.authoringState,
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: expected)
        )
        XCTAssertEqual(
            try GenerationEngine3RepresentationAssemblyPolicy.authoringConfidence(
                from: [
                    GenerationEngine3AuthoringDecision(
                        identifier: GenerationEngine3AuthoringDecisionIdentifier("a"),
                        category: .confidence,
                        confidence: .strong,
                        context: prepared.collection.context,
                        ordinal: 0,
                        descriptor: "authoringStrategy.representationConfidence:strong:token",
                        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("p1")
                    ),
                    GenerationEngine3AuthoringDecision(
                        identifier: GenerationEngine3AuthoringDecisionIdentifier("b"),
                        category: .confidence,
                        confidence: .weak,
                        context: prepared.collection.context,
                        ordinal: 1,
                        descriptor: "authoringStrategy.representationConfidence:weak:token",
                        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("p2")
                    ),
                ]
            ),
            .weak
        )
    }

    func testAssemblerRejectsMissingRequiredGroup() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)

        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case .strategised = strategyResult else {
            return XCTFail("Expected Authoring Strategy fixture")
        }

        // Collection has Authoring Strategy only — missing Structural and Detail groups.
        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when required representation groups are missing")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Diagnostics

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareAuthoredDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: prepared.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Representation Assembly")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["decisionCount"],
            String(assembly.decisionCount)
        )
        XCTAssertEqual(
            last.metadata.entries["groupCount"],
            String(assembly.groupCount)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            assembly.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["authoringConfidence"],
            assembly.authoringConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["authoringState"],
            assembly.authoringState.rawValue
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        let emptyCollection = makeAuthoringCollection(for: plan)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: emptyCollection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-representation-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty collection")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testRepresentationAssemblyIsRepeatable() throws {
        var runA = makeRun(runID: "run-representation-assembly-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareAuthoredDecisionCollection(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-representation-assembly-repeat"
        )

        let resultA = try GenerationEngine3RepresentationAssembler.assemble(
            collection: preparedA.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-representation-assembly-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareAuthoredDecisionCollection(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-representation-assembly-repeat"
        )

        let resultB = try GenerationEngine3RepresentationAssembler.assemble(
            collection: preparedB.collection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .assembled(assemblyA) = resultA,
            case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both Representation Assembly passes to succeed")
        }

        XCTAssertEqual(assemblyA.decisionCount, assemblyB.decisionCount)
        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.authoringConfidence, assemblyB.authoringConfidence)
        XCTAssertEqual(assemblyA.authoringState, assemblyB.authoringState)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            try roundTrip(assemblyA.orderedDecisions.map(\.descriptor)),
            assemblyA.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(try roundTrip(assemblyA.representation), assemblyA.representation)
    }
}
