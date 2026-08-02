//
//  GenerationEngine3StructuralAuthoringTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Structural Authoring.
//  No Detail Authoring, Representation Assembly, Region Construction,
//  Geometry, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3StructuralAuthoringTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-structural-authoring",
        artworkID: String = "artwork-structural-authoring",
        configID: String = "config-structural-authoring"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-structural-authoring")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-structural-authoring-1"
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
                detail: "Test fixture admission failed for Structural Authoring."
            )
        }
    }

    private func makePlanningContext(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-structural-authoring-1"
    ) throws -> GenerationEngine3PlanningDecisionContext {
        try GenerationEngine3PlanningDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-structural-authoring-1"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makePlan(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-structural-authoring-1",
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
        authoringPassID: String = "authoring-pass-structural-authoring-1"
    ) -> GenerationEngine3AuthoringDecisionCollection {
        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: plan.context,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        return GenerationEngine3AuthoringDecisionCollection(context: context)
    }

    private func prepareStrategy(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        plan: GenerationEngine3ArtworkPlan? = nil,
        authoringPassID: String = "authoring-pass-structural-authoring-1",
        reference: String = "fixture-structural-authoring-1"
    ) throws -> (
        plan: GenerationEngine3ArtworkPlan,
        strategy: GenerationEngine3AuthoringStrategy,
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

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: resolvedPlan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Test fixture Authoring Strategy failed for Structural Authoring."
            )
        }

        return (resolvedPlan, strategy, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Structural Authoring Decision creation

    func testStructuralAuthoringDecisionCreation() throws {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let sourcePlanning = GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
        let sourceStrategy = GenerationEngine3AuthoringDecisionIdentifier(
            "authoringStrategy.executionPriority.preservation.0"
        )
        let framework = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "structuralAuthoring.structuralPriority.preservation.0"
            ),
            category: .executionPriority,
            confidence: .moderate,
            context: authoringContext,
            ordinal: 0,
            descriptor: "structuralAuthoring.structuralPriority:preservation:token",
            sourcePlanningDecisionIdentifier: sourcePlanning
        )

        let structural = try GenerationEngine3StructuralAuthoringDecision(
            kind: .structuralPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(structural.kind, .structuralPriority)
        XCTAssertEqual(structural.decision, framework)
        XCTAssertEqual(structural.confidence, .moderate)
        XCTAssertEqual(structural.context, authoringContext)
        XCTAssertEqual(structural.sourcePlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(structural.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(
            GenerationEngine3StructuralAuthoringDecision.owningDomain,
            .artworkAuthoring
        )
    }

    func testStructuralAuthoringDecisionRejectsMismatchedCategory() {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let decision = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-wrong-category"),
            category: .detail,
            confidence: .strong,
            context: authoringContext,
            ordinal: 0,
            descriptor: "not-structural",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralAuthoringDecision(
                kind: .structuralExecution,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("strategy-1")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralAuthoringDecisionRequiresPlanLineage() {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let decision = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-no-lineage"),
            category: .preservation,
            confidence: .strong,
            context: authoringContext,
            ordinal: 0,
            descriptor: "structuralAuthoring.structuralExecution:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3StructuralAuthoringDecision(
                kind: .structuralExecution,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("strategy-1")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testStructuralAuthoringKindCatalogue() {
        let expected: [GenerationEngine3StructuralAuthoringKind] = [
            .structuralExecution,
            .structuralOrdering,
            .structuralPriority,
            .structuralRepresentationReadiness,
            .structuralAuthoringConfidence,
        ]
        XCTAssertEqual(GenerationEngine3StructuralAuthoringKind.allCases, expected)
    }

    // MARK: - Authoring Strategy → Structural Authoring transformation

    func testStructuralAuthorTransformsStrategyIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCountBefore = prepared.collection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        XCTAssertFalse(authoring.isEmpty)
        XCTAssertEqual(prepared.collection.count, strategyCountBefore + authoring.count)
        XCTAssertEqual(authoring.sourceIdentity, prepared.plan.context.sourceIdentity)
        XCTAssertEqual(authoring.runIdentity, run.runIdentity)
        XCTAssertEqual(authoring.planningPassIdentity, prepared.plan.context.planningPassIdentity)
        XCTAssertEqual(
            authoring.authoringPassIdentity,
            GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-structural-authoring-1")
        )
        XCTAssertEqual(authoring.planningConfidence, prepared.plan.planningConfidence)

        for decision in authoring.structuralDecisions {
            XCTAssertNotEqual(decision.category, .detail)
            XCTAssertNotNil(decision.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(prepared.collection.decisions(in: .detail).count, 0)
        XCTAssertEqual(prepared.collection.decisions(in: .regionDensity).count, 0)
    }

    func testStructuralAuthorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3StructuralAuthoringPolicy(
            kinds: [.structuralExecution, .structuralAuthoringConfidence]
        )

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            policy: policy,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        XCTAssertFalse(authoring.kinds.contains(where: {
            $0 != .structuralExecution && $0 != .structuralAuthoringConfidence
        }))
        XCTAssertEqual(
            Set(authoring.kinds),
            Set(authoring.kinds).intersection([.structuralExecution, .structuralAuthoringConfidence])
        )
    }

    func testStructuralAuthorProducesStructuralKindsWithoutDetail() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        XCTAssertTrue(authoring.kinds.contains(.structuralExecution))
        XCTAssertTrue(authoring.kinds.contains(.structuralOrdering))
        XCTAssertTrue(authoring.kinds.contains(.structuralPriority))
        XCTAssertTrue(authoring.kinds.contains(.structuralRepresentationReadiness))
        XCTAssertTrue(authoring.kinds.contains(.structuralAuthoringConfidence))

        for decision in authoring.structuralDecisions {
            XCTAssertNotEqual(decision.category, .detail)
            XCTAssertNotEqual(decision.category, .regionDensity)
        }
    }

    func testStructuralAuthorRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)

        let emptyStrategy = GenerationEngine3AuthoringStrategy(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            strategyDecisions: []
        )

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: emptyStrategy,
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testStructuralAuthorRejectsPlanWithoutStructuralSupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(
            for: run,
            categories: [.detail, .regionDensity]
        )

        // Strategy against a non-structural plan still produces readiness/confidence,
        // but Structural Authoring requires preservation/simplification support.
        var collection = makeAuthoringCollection(for: plan)
        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Authoring Strategy for non-structural plan fixture")
        }

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: strategy,
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Artwork Plan lacks structural support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testStructuralAuthorRejectsMismatchedAuthoringPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            authoringPassID: "authoring-pass-a"
        )

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-b"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched authoring pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count)
    }

    // MARK: - Artwork Plan lineage preservation

    func testStructuralDecisionsPreserveArtworkPlanLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-structural-authoring-lineage")
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        let plan = try makePlan(for: run, planningPassID: "planning-pass-lineage")
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            plan: plan,
            authoringPassID: "authoring-pass-lineage",
            reference: "fixture-structural-authoring-lineage"
        )

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        let planningIDs = Set(prepared.plan.orderedDecisions.map(\.identifier))
        for item in authoring.structuralDecisions {
            XCTAssertTrue(item.context.preservesArtworkPlanLineage(of: planningPass))
            let sourcePlanningID = try XCTUnwrap(item.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(planningIDs.contains(sourcePlanningID))
        }

        XCTAssertEqual(authoring.planningPassIdentity, planningPass)
    }

    // MARK: - Authoring Strategy lineage preservation

    func testStructuralDecisionsPreserveAuthoringStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in authoring.structuralDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3ArtworkAuthoringPassIdentity(
                        "authoring-pass-structural-authoring-1"
                    )
                )
            )
        }

        // Existing strategy decisions remain in the shared collection.
        for strategyDecision in prepared.strategy.strategyDecisions {
            XCTAssertTrue(prepared.collection.contains(identifier: strategyDecision.identifier))
        }
    }

    // MARK: - Deterministic ordering

    func testStructuralAuthoringDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCount = prepared.strategy.count

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        XCTAssertEqual(
            authoring.structuralDecisions.map(\.ordinal),
            Array(UInt64(strategyCount)..<UInt64(strategyCount + authoring.count))
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(
            authoring.decisions.map(\.identifier),
            authoring.structuralDecisions.map(\.identifier)
        )
    }

    // MARK: - Diagnostics recording

    func testStructuralAuthorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Structural Authoring")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["structuralAuthoringDecisionCount"],
            String(authoring.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            authoring.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["authoringStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
    }

    func testStructuralAuthorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)
        let emptyStrategy = GenerationEngine3AuthoringStrategy(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            strategyDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3StructuralAuthor.author(
            strategy: emptyStrategy,
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-structural-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testStructuralAuthoringIsRepeatable() throws {
        var runA = makeRun(runID: "run-structural-authoring-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try prepareStrategy(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-structural-authoring-repeat"
        )

        let resultA = try GenerationEngine3StructuralAuthor.author(
            strategy: preparedA.strategy,
            plan: preparedA.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-structural-authoring-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try prepareStrategy(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-structural-authoring-repeat"
        )

        let resultB = try GenerationEngine3StructuralAuthor.author(
            strategy: preparedB.strategy,
            plan: preparedB.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .authored(authoringA) = resultA,
            case let .authored(authoringB) = resultB
        else {
            return XCTFail("Expected both Structural Authoring passes to succeed")
        }

        XCTAssertEqual(authoringA.count, authoringB.count)
        XCTAssertEqual(authoringA.kinds, authoringB.kinds)
        XCTAssertEqual(
            authoringA.structuralDecisions.map(\.descriptor),
            authoringB.structuralDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            authoringA.structuralDecisions.map(\.confidence),
            authoringB.structuralDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            authoringA.structuralDecisions.map(\.sourceStrategyDecisionIdentifier),
            authoringB.structuralDecisions.map(\.sourceStrategyDecisionIdentifier)
        )
        XCTAssertEqual(
            try roundTrip(authoringA.structuralDecisions.map(\.descriptor)),
            authoringA.structuralDecisions.map(\.descriptor)
        )
    }
}
