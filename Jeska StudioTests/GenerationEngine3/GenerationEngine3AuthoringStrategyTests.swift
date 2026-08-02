//
//  GenerationEngine3AuthoringStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Authoring Strategy.
//  No Structural Authoring, Detail Authoring, Representation Assembly,
//  Region Construction, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3AuthoringStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-authoring-strategy",
        artworkID: String = "artwork-authoring-strategy",
        configID: String = "config-authoring-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-authoring-strategy")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-authoring-strategy-1"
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
                detail: "Test fixture admission failed for Authoring Strategy."
            )
        }
    }

    private func makePlanningContext(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-authoring-strategy-1"
    ) throws -> GenerationEngine3PlanningDecisionContext {
        try GenerationEngine3PlanningDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-authoring-strategy-1"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makePlan(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-authoring-strategy-1",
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
        authoringPassID: String = "authoring-pass-authoring-strategy-1"
    ) -> GenerationEngine3AuthoringDecisionCollection {
        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: plan.context,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        return GenerationEngine3AuthoringDecisionCollection(context: context)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Authoring Decision creation

    func testAuthoringStrategyDecisionCreation() throws {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1")
        )
        let sourcePlanning = GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
        let framework = GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoringStrategy.executionPriority.preservation.0"
            ),
            category: .executionPriority,
            confidence: .moderate,
            context: authoringContext,
            ordinal: 0,
            descriptor: "authoringStrategy.executionPriority:preservation:planning.preservation:token-0",
            sourcePlanningDecisionIdentifier: sourcePlanning
        )

        let strategyDecision = try GenerationEngine3AuthoringStrategyDecision(
            kind: .executionPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .executionPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, authoringContext)
        XCTAssertEqual(strategyDecision.sourcePlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.owningDomain,
            .artworkAuthoring
        )
    }

    func testAuthoringStrategyDecisionRejectsMismatchedCategory() {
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
            descriptor: "not-strategy",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3AuthoringStrategyDecision(
                kind: .executionPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testAuthoringStrategyDecisionRequiresPlanLineage() {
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
            category: .executionPriority,
            confidence: .strong,
            context: authoringContext,
            ordinal: 0,
            descriptor: "authoringStrategy.executionPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3AuthoringStrategyDecision(
                kind: .executionPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testAuthoringStrategyKindCatalogue() {
        let expected: [GenerationEngine3AuthoringStrategyKind] = [
            .executionSequencing,
            .executionPriority,
            .authoringOrder,
            .representationReadiness,
            .representationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3AuthoringStrategyKind.allCases, expected)
    }

    func testAuthoringStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.category(for: .executionSequencing),
            .executionPriority
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.category(for: .executionPriority),
            .executionPriority
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.category(for: .authoringOrder),
            .executionPriority
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.category(for: .representationReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyDecision.category(for: .representationConfidence),
            .confidence
        )
    }

    // MARK: - Artwork Plan → Authoring Decision transformation

    func testAuthoringStrategistTransformsPlanIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(for: plan)
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-authoring-strategy-1")

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, plan.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.planningPassIdentity, plan.context.planningPassIdentity)
        XCTAssertEqual(strategy.authoringPassIdentity, authoringPass)
        XCTAssertEqual(strategy.planningConfidence, plan.planningConfidence)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .executionPriority || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourcePlanningDecisionIdentifier)
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(decisionCollection.decisions(in: .preservation).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .detail).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionDensity).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .simplification).count, 0)
    }

    func testAuthoringStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(for: plan)
        let policy = GenerationEngine3AuthoringStrategyPolicy(
            kinds: [.executionSequencing, .representationConfidence]
        )

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            policy: policy,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-authoring-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .executionSequencing && $0 != .representationConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.executionSequencing, .representationConfidence])
        )
    }

    func testAuthoringStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(for: plan)

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-authoring-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.executionSequencing))
        XCTAssertTrue(strategy.kinds.contains(.executionPriority))
        XCTAssertTrue(strategy.kinds.contains(.authoringOrder))
        XCTAssertTrue(strategy.kinds.contains(.representationReadiness))
        XCTAssertTrue(strategy.kinds.contains(.representationConfidence))

        // Four plan groups → four sequencing + four authoring-order decisions.
        XCTAssertEqual(strategy.kinds.filter { $0 == .executionSequencing }.count, plan.groupCount)
        XCTAssertEqual(strategy.kinds.filter { $0 == .authoringOrder }.count, plan.groupCount)
        XCTAssertEqual(strategy.kinds.filter { $0 == .executionPriority }.count, plan.decisionCount)
        XCTAssertEqual(strategy.kinds.filter { $0 == .representationReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .representationConfidence }.count, 1)
    }

    func testAuthoringStrategistRejectsEmptyPlan() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makePlanningContext(for: run, planningPassID: "planning-pass-empty")
        let emptyPlan = GenerationEngine3ArtworkPlan(
            context: context,
            planningConfidence: .strong
        )
        var decisionCollection = makeAuthoringCollection(
            for: emptyPlan,
            authoringPassID: "authoring-pass-empty"
        )

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: emptyPlan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Plan")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAuthoringStrategistRejectsInsufficientPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run, planningConfidence: .weak)
        var decisionCollection = makeAuthoringCollection(for: plan)

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-authoring-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Planning Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAuthoringStrategistRejectsMismatchedAuthoringPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(
            for: plan,
            authoringPassID: "authoring-pass-a"
        )

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched authoring pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Artwork Plan lineage preservation

    func testAuthoringDecisionsPreserveArtworkPlanLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        let plan = try makePlan(for: run, planningPassID: "planning-pass-lineage")
        var decisionCollection = makeAuthoringCollection(
            for: plan,
            authoringPassID: "authoring-pass-lineage"
        )

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        let planningIDs = Set(plan.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(item.context.preservesArtworkPlanLineage(of: planningPass))
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            ))
            let sourcePlanningID = try XCTUnwrap(item.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(planningIDs.contains(sourcePlanningID))
        }

        XCTAssertEqual(strategy.planningPassIdentity, planningPass)
        XCTAssertTrue(
            GenerationEngine3AuthoringDecisionContext(
                planningContext: plan.context,
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            ).preservesArtworkPlanLineage(of: planningPass)
        )
    }

    // MARK: - Deterministic ordering

    func testAuthoringStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(for: plan)

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-authoring-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        XCTAssertEqual(
            strategy.strategyDecisions.map(\.ordinal),
            Array(0..<UInt64(strategy.count))
        )
        XCTAssertEqual(
            decisionCollection.ordered.map(\.identifier),
            strategy.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            decisionCollection.ordered,
            decisionCollection.ordered.sorted()
        )

        // Policy kind order: sequencing for each group, then priorities, then order, then readiness/confidence.
        let firstKinds = Array(strategy.kinds.prefix(plan.groupCount))
        XCTAssertEqual(
            firstKinds,
            Array(repeating: GenerationEngine3AuthoringStrategyKind.executionSequencing, count: plan.groupCount)
        )
    }

    // MARK: - Diagnostics recording

    func testAuthoringStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let plan = try makePlan(for: run)
        var decisionCollection = makeAuthoringCollection(for: plan)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-authoring-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Authoring Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["authoringStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["planningConfidence"],
            plan.planningConfidence.rawValue
        )
    }

    func testAuthoringStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makePlanningContext(for: run, planningPassID: "planning-pass-empty")
        let emptyPlan = GenerationEngine3ArtworkPlan(
            context: context,
            planningConfidence: .strong
        )
        var decisionCollection = makeAuthoringCollection(
            for: emptyPlan,
            authoringPassID: "authoring-pass-empty"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3AuthoringStrategist.strategise(
            plan: emptyPlan,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Plan")
        }

        XCTAssertEqual(error.domain, .artworkAuthoring)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .artworkAuthoring)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testAuthoringStrategyIsRepeatable() throws {
        var runA = makeRun(runID: "run-authoring-strategy-a")
        var diagnosticsA = makeCollector(for: runA)
        try admit(&runA, diagnostics: &diagnosticsA, reference: "fixture-authoring-strategy-repeat")
        let planA = try makePlan(
            for: runA,
            planningPassID: "planning-pass-repeat"
        )
        var decisionsA = makeAuthoringCollection(
            for: planA,
            authoringPassID: "authoring-pass-repeat"
        )

        let resultA = try GenerationEngine3AuthoringStrategist.strategise(
            plan: planA,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-authoring-strategy-b")
        var diagnosticsB = makeCollector(for: runB)
        try admit(&runB, diagnostics: &diagnosticsB, reference: "fixture-authoring-strategy-repeat")
        let planB = try makePlan(
            for: runB,
            planningPassID: "planning-pass-repeat"
        )
        var decisionsB = makeAuthoringCollection(
            for: planB,
            authoringPassID: "authoring-pass-repeat"
        )

        let resultB = try GenerationEngine3AuthoringStrategist.strategise(
            plan: planB,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .strategised(strategyA) = resultA,
            case let .strategised(strategyB) = resultB
        else {
            return XCTFail("Expected both Authoring Strategy passes to succeed")
        }

        XCTAssertEqual(strategyA.count, strategyB.count)
        XCTAssertEqual(strategyA.kinds, strategyB.kinds)
        XCTAssertEqual(
            strategyA.strategyDecisions.map(\.descriptor),
            strategyB.strategyDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            strategyA.strategyDecisions.map(\.confidence),
            strategyB.strategyDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(strategyA.strategyDecisions.map(\.descriptor)),
            strategyA.strategyDecisions.map(\.descriptor)
        )
    }

    func testAuthoringConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.authoringConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.authoringConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.authoringConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.authoringConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.authoringConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.readinessToken(for: .strong),
            "constructionReady"
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.readinessToken(for: .moderate),
            "constructionReady"
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.readinessToken(for: .weak),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.readinessToken(for: .ambiguous),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringStrategyPolicy.readinessToken(for: .conflicting),
            "incomplete"
        )
    }
}
