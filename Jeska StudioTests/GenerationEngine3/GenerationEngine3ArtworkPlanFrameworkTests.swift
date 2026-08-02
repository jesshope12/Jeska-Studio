//
//  GenerationEngine3ArtworkPlanFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Artwork Plan Framework.
//  No planning algorithms, strategy execution, Artwork Authoring, or
//  generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkPlanFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        interpretationPassID: String = "interpretation-pass-1",
        planningPassID: String = "planning-pass-1"
    ) -> GenerationEngine3PlanningDecisionContext {
        GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(interpretationPassID),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3PlanningDecisionCategory = .detail,
        confidence: GenerationEngine3PlanningConfidence = .strong,
        context: GenerationEngine3PlanningDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "retain-essential-detail",
        sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier? = nil
    ) -> GenerationEngine3PlanningDecision {
        GenerationEngine3PlanningDecision(
            identifier: GenerationEngine3PlanningDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceFindingIdentifier: sourceFindingIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artwork Plan creation

    func testArtworkPlanCreationEmpty() {
        let context = makeContext()
        let plan = GenerationEngine3ArtworkPlan(
            context: context,
            planningConfidence: .moderate
        )

        XCTAssertTrue(plan.isEmpty)
        XCTAssertEqual(plan.decisionCount, 0)
        XCTAssertEqual(plan.context, context)
        XCTAssertEqual(plan.planningConfidence, .moderate)
        XCTAssertEqual(GenerationEngine3ArtworkPlan.owningDomain, .artworkPlanning)
    }

    func testArtworkPlanCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-subject"
        )
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-2"),
            category: .regionDensity,
            confidence: .moderate,
            descriptor: "moderate-density"
        )

        let plan = try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: collection,
            planningConfidence: .strong
        )

        XCTAssertEqual(plan.decisionCount, 2)
        XCTAssertEqual(plan.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
        XCTAssertEqual(plan.planningConfidence, .strong)
        XCTAssertFalse(plan.isEmpty)
    }

    func testArtworkPlanRejectsMismatchedCollectionContext() {
        let planContext = makeContext(planningPassID: "planning-pass-1")
        let foreignCollection = GenerationEngine3PlanningDecisionCollection(
            context: makeContext(planningPassID: "planning-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ArtworkPlan(
                context: planContext,
                decisions: foreignCollection,
                planningConfidence: .weak
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - Planning Decision creation

    func testPlanningDecisionCreation() {
        let context = makeContext()
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourceFindingIdentifier: sourceFinding
        )

        XCTAssertEqual(decision.identifier, GenerationEngine3PlanningDecisionIdentifier("decision-1"))
        XCTAssertEqual(decision.category, .detail)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "retain-essential-detail")
        XCTAssertEqual(decision.sourceFindingIdentifier, sourceFinding)
        XCTAssertEqual(
            GenerationEngine3PlanningDecision.owningDomain,
            .artworkPlanning
        )
    }

    func testPlanningDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3PlanningDecisionCategory] = [
            .detail,
            .simplification,
            .preservation,
            .regionDensity,
            .executionPriority,
            .palette,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3PlanningDecisionCategory.allCases, expected)
    }

    func testPlanningConfidenceCatalogue() {
        let expected: [GenerationEngine3PlanningConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3PlanningConfidence.allCases, expected)
    }

    // MARK: - Planning Decision identity

    func testPlanningDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3PlanningDecisionIdentifier("decision-a"),
            GenerationEngine3PlanningDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3PlanningDecisionIdentifier("decision-a"),
            GenerationEngine3PlanningDecisionIdentifier("decision-b")
        )
    }

    func testArtworkPlanningPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ArtworkPlanningPassIdentity("pass-a"),
            GenerationEngine3ArtworkPlanningPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtworkPlanningPassIdentity("pass-a"),
            GenerationEngine3ArtworkPlanningPassIdentity("pass-b")
        )
    }

    func testPlanningDecisionIdentityDistinguishesRecords() {
        let left = makeDecision(id: "decision-a")
        let right = makeDecision(id: "decision-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testPlanningDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3PlanningDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3PlanningDecisionContext.owningDomain,
            .artworkPlanning
        )
    }

    func testPlanningDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PlanningDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-cam"),
                planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Planning Decision collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3PlanningDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3PlanningDecisionCollection.owningDomain,
            .artworkPlanning
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3PlanningDecisionCollection(context: makeContext())
        let sourceFinding = GenerationEngine3ArtisticFindingIdentifier("finding-preservation-1")

        let first = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-mass-a",
            sourceFindingIdentifier: sourceFinding
        )
        let second = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-2"),
            category: .simplification,
            confidence: .moderate,
            descriptor: "calm-noise-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceFindingIdentifier, sourceFinding)
        XCTAssertNil(second.sourceFindingIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .simplification), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3PlanningDecisionCollection(
            context: makeContext(planningPassID: "planning-pass-1")
        )
        let foreign = makeDecision(context: makeContext(planningPassID: "planning-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3PlanningDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-dup"),
            category: .detail,
            confidence: .weak,
            descriptor: "detail-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3PlanningDecisionIdentifier("decision-dup"),
                category: .executionPriority,
                confidence: .strong,
                descriptor: "priority-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testPlanningDecisionComparableOrdersByOrdinalThenIdentifier() {
        let context = makeContext()
        let a = makeDecision(id: "decision-b", context: context, ordinal: 1)
        let b = makeDecision(id: "decision-a", context: context, ordinal: 1)
        let c = makeDecision(id: "decision-z", context: context, ordinal: 0)

        XCTAssertTrue(c < a)
        XCTAssertTrue(c < b)
        XCTAssertTrue(b < a)
    }

    func testCollectionOrdersDeterministicallyRegardlessOfAppendOrder() throws {
        let context = makeContext()
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3PlanningDecisionIdentifier("decision-a"),
                GenerationEngine3PlanningDecisionIdentifier("decision-b"),
                GenerationEngine3PlanningDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3PlanningDecisionCollection(
            context: context,
            decisions: [
                makeDecision(id: "decision-2", context: context, ordinal: 5),
                makeDecision(id: "decision-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(
            collection.ordered.map(\.ordinal),
            [1, 5]
        )
    }

    // MARK: - Codable round-tripping

    func testPlanningDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .regionDensity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "density-budget",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPlanningDecisionContextCodableRoundTrip() throws {
        let original = makeContext(planningPassID: "planning-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPlanningDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PlanningDecisionIdentifier("decision-rt")),
            GenerationEngine3PlanningDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-rt")),
            GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-rt")
        )
    }

    func testPlanningDecisionCategoryAndConfidenceCodableRoundTrip() throws {
        for category in GenerationEngine3PlanningDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3PlanningConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
    }

    func testPlanningDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3PlanningDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .palette,
            confidence: .moderate,
            descriptor: "palette-economy"
        )
        try original.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-b",
            sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier("finding-2")
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testArtworkPlanCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-subject-first"
        )
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-2"),
            category: .detail,
            confidence: .moderate,
            descriptor: "retain-essential-detail"
        )

        let original = try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: collection,
            planningConfidence: .strong
        )

        XCTAssertEqual(original.kinds, [.preservation, .detail])
        XCTAssertEqual(try roundTrip(original), original)
        XCTAssertEqual(try roundTrip(original).kinds, original.kinds)
    }

    func testArtworkPlanRejectsUnclassifiableDecisionCategory() {
        let context = makeContext()
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)

        XCTAssertNoThrow(
            try collection.record(
                identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
                category: .executionPriority,
                confidence: .strong,
                descriptor: "protect-subject-first"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3ArtworkPlan(
                context: context,
                decisions: collection,
                planningConfidence: .strong
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPlanningDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(category: .executionPriority, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3PlanningDecisionCollection(context: context)
        try firstCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))
        try firstCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3PlanningDecisionCollection(context: context)
        try secondCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try secondCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testPlanningDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let right = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let different = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3PlanningDecision>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testPlanningDecisionContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(planningPassID: "planning-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3PlanningDecisionContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testPlanningDecisionCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3PlanningDecisionCollection(context: context)
        try left.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-a"
        )

        var right = GenerationEngine3PlanningDecisionCollection(context: context)
        try right.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-a"
        )

        var different = GenerationEngine3PlanningDecisionCollection(context: context)
        try different.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-2"),
            category: .simplification,
            confidence: .weak,
            descriptor: "simplify-b"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3PlanningDecisionCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testArtworkPlanEqualityAndHashing() throws {
        let context = makeContext()

        var leftCollection = GenerationEngine3PlanningDecisionCollection(context: context)
        try leftCollection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .detail,
            confidence: .strong,
            descriptor: "detail-a"
        )
        let left = try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: leftCollection,
            planningConfidence: .strong
        )

        var rightCollection = GenerationEngine3PlanningDecisionCollection(context: context)
        try rightCollection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision-1"),
            category: .detail,
            confidence: .strong,
            descriptor: "detail-a"
        )
        let right = try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: rightCollection,
            planningConfidence: .strong
        )

        let different = GenerationEngine3ArtworkPlan(
            context: context,
            planningConfidence: .weak
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ArtworkPlan>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var decisionIDs = Set<GenerationEngine3PlanningDecisionIdentifier>()
        decisionIDs.insert(GenerationEngine3PlanningDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3PlanningDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3PlanningDecisionIdentifier("decision-2"))
        XCTAssertEqual(decisionIDs.count, 2)

        var passes = Set<GenerationEngine3ArtworkPlanningPassIdentity>()
        passes.insert(GenerationEngine3ArtworkPlanningPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtworkPlanningPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtworkPlanningPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Artistic Intent lineage preservation

    func testPlanningDecisionContextPreservesArtisticIntentPassLineage() {
        let intentContext = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-lineage")
        )
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")

        let context = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: planningPass
        )

        XCTAssertEqual(context.artworkIdentity, intentContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, intentContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, intentContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, intentContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesArtisticIntentLineage(of: intentContext.interpretationPassIdentity)
        )
        XCTAssertTrue(context.belongs(to: planningPass))
    }

    func testArtworkPlanPreservesArtisticIntentLineage() throws {
        let intentPass = GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-plan")
        let intentContext = GenerationEngine3ArtisticFindingContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            evidencePassIdentity: GenerationEngine3VisualEvidencePassIdentity("evidence-pass-1"),
            interpretationPassIdentity: intentPass
        )
        let planningContext = GenerationEngine3PlanningDecisionContext(
            intentContext: intentContext,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-plan")
        )

        var collection = GenerationEngine3PlanningDecisionCollection(context: planningContext)
        let findingID = GenerationEngine3ArtisticFindingIdentifier("finding.preservation.mass-a")
        try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision.preservation.mass-a"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "preservation.mass-a",
            sourceFindingIdentifier: findingID
        )

        let plan = try GenerationEngine3ArtworkPlan(
            context: planningContext,
            decisions: collection,
            planningConfidence: .moderate
        )

        XCTAssertTrue(plan.preservesArtisticIntentLineage(of: intentPass))
        XCTAssertEqual(plan.orderedDecisions.first?.sourceFindingIdentifier, findingID)
        XCTAssertEqual(
            try roundTrip(plan).orderedDecisions.first?.sourceFindingIdentifier,
            findingID
        )
        XCTAssertTrue(
            try roundTrip(plan).preservesArtisticIntentLineage(of: intentPass)
        )
    }

    func testPlanningDecisionPreservesSourceFindingIdentifierLineage() throws {
        let context = makeContext(interpretationPassID: "interpretation-pass-source")
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)
        let findingID = GenerationEngine3ArtisticFindingIdentifier("finding.detail.essential-a")

        let decision = try collection.record(
            identifier: GenerationEngine3PlanningDecisionIdentifier("decision.detail.essential-a"),
            category: .detail,
            confidence: .moderate,
            descriptor: "detail.essential-a",
            sourceFindingIdentifier: findingID
        )

        XCTAssertEqual(decision.sourceFindingIdentifier, findingID)
        XCTAssertTrue(
            decision.context.preservesArtisticIntentLineage(
                of: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(decision).sourceFindingIdentifier,
            findingID
        )
    }
}
