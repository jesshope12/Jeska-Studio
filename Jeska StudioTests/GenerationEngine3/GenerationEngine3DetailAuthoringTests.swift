//
//  GenerationEngine3DetailAuthoringTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Detail Authoring.
//  No Representation Assembly, Region Construction, Geometry, or
//  generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3DetailAuthoringTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-detail-authoring",
        artworkID: String = "artwork-detail-authoring",
        configID: String = "config-detail-authoring"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-detail-authoring")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-detail-authoring-1"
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
                detail: "Test fixture admission failed for Detail Authoring."
            )
        }
    }

    private func makePlanningContext(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-detail-authoring-1"
    ) throws -> GenerationEngine3PlanningDecisionContext {
        try GenerationEngine3PlanningDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-detail-authoring-1"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makePlan(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-detail-authoring-1",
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
        authoringPassID: String = "authoring-pass-detail-authoring-1"
    ) -> GenerationEngine3AuthoringDecisionCollection {
        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: plan.context,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        return GenerationEngine3AuthoringDecisionCollection(context: context)
    }

    private func prepareStructural(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        plan: GenerationEngine3ArtworkPlan? = nil,
        authoringPassID: String = "authoring-pass-detail-authoring-1",
        reference: String = "fixture-detail-authoring-1"
    ) throws -> (
        plan: GenerationEngine3ArtworkPlan,
        strategy: GenerationEngine3AuthoringStrategy,
        structural: GenerationEngine3StructuralAuthoring,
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
                detail: "Test fixture Authoring Strategy failed for Detail Authoring."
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
                detail: "Test fixture Structural Authoring failed for Detail Authoring."
            )
        }

        return (resolvedPlan, strategy, structural, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Detail Authoring Decision creation

    func testDetailAuthoringDecisionCreation() throws {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let sourcePlanning = GenerationEngine3PlanningDecisionIdentifier("planning.detail.2")
        let sourceStrategy = GenerationEngine3AuthoringDecisionIdentifier(
            "authoringStrategy.executionPriority.detail.2"
        )
        let sourceStructural = GenerationEngine3AuthoringDecisionIdentifier(
            "structuralAuthoring.structuralPriority.preservation.0"
        )
        let framework = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "detailAuthoring.detailPriority.detail.2"
            ),
            category: .executionPriority,
            confidence: .moderate,
            context: authoringContext,
            ordinal: 0,
            descriptor: "detailAuthoring.detailPriority:detail:token",
            sourcePlanningDecisionIdentifier: sourcePlanning
        )

        let detail = try GenerationEngine3DetailAuthoringDecision(
            kind: .detailPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourceStructuralDecisionIdentifier: sourceStructural
        )

        XCTAssertEqual(detail.kind, .detailPriority)
        XCTAssertEqual(detail.decision, framework)
        XCTAssertEqual(detail.confidence, .moderate)
        XCTAssertEqual(detail.context, authoringContext)
        XCTAssertEqual(detail.sourcePlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(detail.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(detail.sourceStructuralDecisionIdentifier, sourceStructural)
        XCTAssertEqual(
            GenerationEngine3DetailAuthoringDecision.owningDomain,
            .artworkAuthoring
        )
    }

    func testDetailAuthoringDecisionRejectsMismatchedCategory() {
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
            category: .preservation,
            confidence: .strong,
            context: authoringContext,
            ordinal: 0,
            descriptor: "not-detail",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3DetailAuthoringDecision(
                kind: .detailExecution,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("strategy-1"),
                sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("structural-1")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testDetailAuthoringDecisionRequiresPlanLineage() {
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
            category: .detail,
            confidence: .strong,
            context: authoringContext,
            ordinal: 0,
            descriptor: "detailAuthoring.detailExecution:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3DetailAuthoringDecision(
                kind: .detailExecution,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("strategy-1"),
                sourceStructuralDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("structural-1")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testDetailAuthoringKindCatalogue() {
        let expected: [GenerationEngine3DetailAuthoringKind] = [
            .detailExecution,
            .detailOrdering,
            .detailPriority,
            .detailReadiness,
            .detailAuthoringConfidence,
        ]
        XCTAssertEqual(GenerationEngine3DetailAuthoringKind.allCases, expected)
    }

    // MARK: - Structural Authoring → Detail Authoring transformation

    func testDetailAuthorTransformsStructuralIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)
        let collectionCountBefore = prepared.collection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        XCTAssertFalse(authoring.isEmpty)
        XCTAssertEqual(prepared.collection.count, collectionCountBefore + authoring.count)
        XCTAssertEqual(authoring.sourceIdentity, prepared.plan.context.sourceIdentity)
        XCTAssertEqual(authoring.runIdentity, run.runIdentity)
        XCTAssertEqual(authoring.planningPassIdentity, prepared.plan.context.planningPassIdentity)
        XCTAssertEqual(
            authoring.authoringPassIdentity,
            GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-detail-authoring-1")
        )
        XCTAssertEqual(authoring.planningConfidence, prepared.plan.planningConfidence)

        for decision in authoring.detailDecisions {
            XCTAssertNotEqual(decision.category, .preservation)
            XCTAssertNotEqual(decision.category, .simplification)
            XCTAssertNotNil(decision.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
            XCTAssertTrue(
                prepared.structural.structuralDecisions.contains {
                    $0.identifier == decision.sourceStructuralDecisionIdentifier
                }
            )
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
    }

    func testDetailAuthorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3DetailAuthoringPolicy(
            kinds: [.detailExecution, .detailAuthoringConfidence]
        )

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            policy: policy,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        XCTAssertFalse(authoring.kinds.contains(where: {
            $0 != .detailExecution && $0 != .detailAuthoringConfidence
        }))
        XCTAssertEqual(
            Set(authoring.kinds),
            Set(authoring.kinds).intersection([.detailExecution, .detailAuthoringConfidence])
        )
    }

    func testDetailAuthorProducesDetailKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        XCTAssertTrue(authoring.kinds.contains(.detailExecution))
        XCTAssertTrue(authoring.kinds.contains(.detailOrdering))
        XCTAssertTrue(authoring.kinds.contains(.detailPriority))
        XCTAssertTrue(authoring.kinds.contains(.detailReadiness))
        XCTAssertTrue(authoring.kinds.contains(.detailAuthoringConfidence))

        let executionCategories = Set(
            authoring.detailDecisions
                .filter { $0.kind == .detailExecution }
                .map(\.category)
        )
        XCTAssertTrue(executionCategories.isSubset(of: [.detail, .regionDensity]))
    }

    func testDetailAuthorRejectsEmptyStructuralAuthoring() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)

        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Authoring Strategy fixture")
        }

        let emptyStructural = GenerationEngine3StructuralAuthoring(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            structuralDecisions: []
        )

        let result = try GenerationEngine3DetailAuthor.author(
            structural: emptyStructural,
            strategy: strategy,
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Structural Authoring")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testDetailAuthorRejectsPlanWithoutDetailSupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(
            for: run,
            categories: [.preservation, .simplification]
        )
        var prepared = try prepareStructural(
            into: &run,
            diagnostics: &diagnostics,
            plan: plan
        )

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Artwork Plan lacks detail support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(
            prepared.collection.count,
            prepared.strategy.count + prepared.structural.count
        )
    }

    func testDetailAuthorRejectsMismatchedAuthoringPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(
            into: &run,
            diagnostics: &diagnostics,
            authoringPassID: "authoring-pass-a"
        )

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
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
        XCTAssertEqual(
            prepared.collection.count,
            prepared.strategy.count + prepared.structural.count
        )
    }

    // MARK: - Artwork Plan lineage preservation

    func testDetailDecisionsPreserveArtworkPlanLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-detail-authoring-lineage")
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        let plan = try makePlan(for: run, planningPassID: "planning-pass-lineage")
        var prepared = try prepareStructural(
            into: &run,
            diagnostics: &diagnostics,
            plan: plan,
            authoringPassID: "authoring-pass-lineage",
            reference: "fixture-detail-authoring-lineage"
        )

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        let planningIDs = Set(prepared.plan.orderedDecisions.map(\.identifier))
        for item in authoring.detailDecisions {
            XCTAssertTrue(item.context.preservesArtworkPlanLineage(of: planningPass))
            let sourcePlanningID = try XCTUnwrap(item.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(planningIDs.contains(sourcePlanningID))
        }

        XCTAssertEqual(authoring.planningPassIdentity, planningPass)
    }

    // MARK: - Authoring Strategy lineage preservation

    func testDetailDecisionsPreserveAuthoringStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in authoring.detailDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3ArtworkAuthoringPassIdentity(
                        "authoring-pass-detail-authoring-1"
                    )
                )
            )
        }

        for strategyDecision in prepared.strategy.strategyDecisions {
            XCTAssertTrue(prepared.collection.contains(identifier: strategyDecision.identifier))
        }
    }

    // MARK: - Structural Authoring lineage preservation

    func testDetailDecisionsPreserveStructuralAuthoringLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        let structuralIDs = Set(prepared.structural.structuralDecisions.map(\.identifier))
        for item in authoring.detailDecisions {
            XCTAssertTrue(structuralIDs.contains(item.sourceStructuralDecisionIdentifier))
        }

        for structuralDecision in prepared.structural.structuralDecisions {
            XCTAssertTrue(prepared.collection.contains(identifier: structuralDecision.identifier))
        }
    }

    // MARK: - Deterministic ordering

    func testDetailAuthoringDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)
        let upstreamCount = prepared.strategy.count + prepared.structural.count

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        XCTAssertEqual(
            authoring.detailDecisions.map(\.ordinal),
            Array(UInt64(upstreamCount)..<UInt64(upstreamCount + authoring.count))
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(
            authoring.decisions.map(\.identifier),
            authoring.detailDecisions.map(\.identifier)
        )
    }

    // MARK: - Diagnostics recording

    func testDetailAuthorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStructural(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3DetailAuthor.author(
            structural: prepared.structural,
            strategy: prepared.strategy,
            plan: prepared.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .authored(authoring) = result else {
            return XCTFail("Expected successful Detail Authoring")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["detailAuthoringDecisionCount"],
            String(authoring.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            authoring.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["structuralAuthoringDecisionCount"],
            String(prepared.structural.count)
        )
        XCTAssertEqual(
            last.metadata.entries["authoringStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
    }

    func testDetailAuthorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)

        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Authoring Strategy fixture")
        }

        let emptyStructural = GenerationEngine3StructuralAuthoring(
            sourceIdentity: plan.context.sourceIdentity,
            planningPassIdentity: plan.context.planningPassIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: plan.planningConfidence,
            structuralDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3DetailAuthor.author(
            structural: emptyStructural,
            strategy: strategy,
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-detail-authoring-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Structural Authoring")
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

    func testDetailAuthoringIsRepeatable() throws {
        var runA = makeRun(runID: "run-detail-authoring-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try prepareStructural(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-detail-authoring-repeat"
        )

        let resultA = try GenerationEngine3DetailAuthor.author(
            structural: preparedA.structural,
            strategy: preparedA.strategy,
            plan: preparedA.plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-detail-authoring-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try prepareStructural(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            reference: "fixture-detail-authoring-repeat"
        )

        let resultB = try GenerationEngine3DetailAuthor.author(
            structural: preparedB.structural,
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
            return XCTFail("Expected both Detail Authoring passes to succeed")
        }

        XCTAssertEqual(authoringA.count, authoringB.count)
        XCTAssertEqual(authoringA.kinds, authoringB.kinds)
        XCTAssertEqual(
            authoringA.detailDecisions.map(\.descriptor),
            authoringB.detailDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            authoringA.detailDecisions.map(\.confidence),
            authoringB.detailDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            authoringA.detailDecisions.map(\.sourceStrategyDecisionIdentifier),
            authoringB.detailDecisions.map(\.sourceStrategyDecisionIdentifier)
        )
        XCTAssertEqual(
            authoringA.detailDecisions.map(\.sourceStructuralDecisionIdentifier),
            authoringB.detailDecisions.map(\.sourceStructuralDecisionIdentifier)
        )
        XCTAssertEqual(
            try roundTrip(authoringA.detailDecisions.map(\.descriptor)),
            authoringA.detailDecisions.map(\.descriptor)
        )
    }
}
