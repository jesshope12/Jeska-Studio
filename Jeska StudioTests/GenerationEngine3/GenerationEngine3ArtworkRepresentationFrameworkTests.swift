//
//  GenerationEngine3ArtworkRepresentationFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Artwork Representation Framework.
//  No Artwork Authoring algorithms, Region Construction, geometry,
//  paintability, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkRepresentationFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        planningPassID: String = "planning-pass-1",
        authoringPassID: String = "authoring-pass-1"
    ) -> GenerationEngine3AuthoringDecisionContext {
        GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3AuthoringDecisionCategory = .detail,
        confidence: GenerationEngine3AuthoringConfidence = .strong,
        context: GenerationEngine3AuthoringDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "realise-essential-detail",
        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier? = nil
    ) -> GenerationEngine3AuthoringDecision {
        GenerationEngine3AuthoringDecision(
            identifier: GenerationEngine3AuthoringDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourcePlanningDecisionIdentifier: sourcePlanningDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Artwork Representation creation

    func testArtworkRepresentationCreationEmpty() {
        let context = makeContext()
        let representation = GenerationEngine3ArtworkRepresentation(
            context: context,
            authoringConfidence: .moderate,
            authoringState: .incomplete
        )

        XCTAssertTrue(representation.isEmpty)
        XCTAssertEqual(representation.decisionCount, 0)
        XCTAssertEqual(representation.context, context)
        XCTAssertEqual(representation.authoringConfidence, .moderate)
        XCTAssertEqual(representation.authoringState, .incomplete)
        XCTAssertEqual(GenerationEngine3ArtworkRepresentation.owningDomain, .artworkAuthoring)
    }

    func testArtworkRepresentationCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "realise-protect-subject"
        )
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-2"),
            category: .regionDensity,
            confidence: .moderate,
            descriptor: "realise-moderate-density"
        )

        let representation = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        XCTAssertEqual(representation.decisionCount, 2)
        XCTAssertEqual(
            representation.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(representation.authoringConfidence, .strong)
        XCTAssertEqual(representation.authoringState, .constructionReady)
        XCTAssertFalse(representation.isEmpty)
    }

    func testArtworkRepresentationRejectsMismatchedCollectionContext() {
        let representationContext = makeContext(authoringPassID: "authoring-pass-1")
        let foreignCollection = GenerationEngine3AuthoringDecisionCollection(
            context: makeContext(authoringPassID: "authoring-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ArtworkRepresentation(
                context: representationContext,
                decisions: foreignCollection,
                authoringConfidence: .weak,
                authoringState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - Authoring Decision creation

    func testAuthoringDecisionCreation() {
        let context = makeContext()
        let sourcePlanning = GenerationEngine3PlanningDecisionIdentifier("planning-decision-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourcePlanningDecisionIdentifier: sourcePlanning
        )

        XCTAssertEqual(decision.identifier, GenerationEngine3AuthoringDecisionIdentifier("decision-1"))
        XCTAssertEqual(decision.category, .detail)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "realise-essential-detail")
        XCTAssertEqual(decision.sourcePlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(
            GenerationEngine3AuthoringDecision.owningDomain,
            .artworkAuthoring
        )
    }

    func testAuthoringDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3AuthoringDecisionCategory] = [
            .preservation,
            .simplification,
            .detail,
            .regionDensity,
            .executionPriority,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3AuthoringDecisionCategory.allCases, expected)
    }

    func testAuthoringConfidenceCatalogue() {
        let expected: [GenerationEngine3AuthoringConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3AuthoringConfidence.allCases, expected)
    }

    func testAuthoringStateCatalogue() {
        let expected: [GenerationEngine3AuthoringState] = [
            .incomplete,
            .coherent,
            .constructionReady,
            .invalidated,
        ]

        XCTAssertEqual(GenerationEngine3AuthoringState.allCases, expected)
    }

    // MARK: - Authoring Decision identity

    func testAuthoringDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3AuthoringDecisionIdentifier("decision-a"),
            GenerationEngine3AuthoringDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3AuthoringDecisionIdentifier("decision-a"),
            GenerationEngine3AuthoringDecisionIdentifier("decision-b")
        )
    }

    func testArtworkAuthoringPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3ArtworkAuthoringPassIdentity("pass-a"),
            GenerationEngine3ArtworkAuthoringPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3ArtworkAuthoringPassIdentity("pass-a"),
            GenerationEngine3ArtworkAuthoringPassIdentity("pass-b")
        )
    }

    func testAuthoringDecisionIdentityDistinguishesRecords() {
        let left = makeDecision(id: "decision-a")
        let right = makeDecision(id: "decision-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testAuthoringDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesArtworkPlanLineage(
                of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringDecisionContext.owningDomain,
            .artworkAuthoring
        )
    }

    func testAuthoringDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3AuthoringDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-cam"),
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Authoring Decision collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3AuthoringDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3AuthoringDecisionCollection.owningDomain,
            .artworkAuthoring
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3AuthoringDecisionCollection(context: makeContext())
        let sourcePlanning = GenerationEngine3PlanningDecisionIdentifier("planning-decision-preservation-1")

        let first = try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "realise-protect-mass-a",
            sourcePlanningDecisionIdentifier: sourcePlanning
        )
        let second = try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-2"),
            category: .simplification,
            confidence: .moderate,
            descriptor: "realise-calm-noise-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourcePlanningDecisionIdentifier, sourcePlanning)
        XCTAssertNil(second.sourcePlanningDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .simplification), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3AuthoringDecisionCollection(
            context: makeContext(authoringPassID: "authoring-pass-1")
        )
        let foreign = makeDecision(context: makeContext(authoringPassID: "authoring-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .artworkAuthoring)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3AuthoringDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-dup"),
            category: .detail,
            confidence: .weak,
            descriptor: "detail-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-dup"),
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

    func testAuthoringDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3AuthoringDecisionIdentifier("decision-a"),
                GenerationEngine3AuthoringDecisionIdentifier("decision-b"),
                GenerationEngine3AuthoringDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3AuthoringDecisionCollection(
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

    func testAuthoringDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .regionDensity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "density-budget",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAuthoringDecisionContextCodableRoundTrip() throws {
        let original = makeContext(authoringPassID: "authoring-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAuthoringDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3AuthoringDecisionIdentifier("decision-rt")),
            GenerationEngine3AuthoringDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-rt")),
            GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-rt")
        )
    }

    func testAuthoringCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3AuthoringDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3AuthoringConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3AuthoringState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testAuthoringDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3AuthoringDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .executionPriority,
            confidence: .moderate,
            descriptor: "priority-subject-first"
        )
        try original.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-b",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning-2")
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testArtworkRepresentationCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "realise-protect-subject-first"
        )
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-2"),
            category: .detail,
            confidence: .moderate,
            descriptor: "realise-essential-detail"
        )

        let original = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: .strong,
            authoringState: .coherent
        )

        XCTAssertEqual(try roundTrip(original), original)
        XCTAssertEqual(try roundTrip(original).authoringState, .coherent)
    }

    func testAuthoringDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(category: .executionPriority, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try firstCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))
        try firstCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try secondCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try secondCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testAuthoringDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let right = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let different = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3AuthoringDecision>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testAuthoringDecisionContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(authoringPassID: "authoring-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3AuthoringDecisionContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testAuthoringDecisionCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3AuthoringDecisionCollection(context: context)
        try left.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-a"
        )

        var right = GenerationEngine3AuthoringDecisionCollection(context: context)
        try right.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .preservation,
            confidence: .strong,
            descriptor: "protect-a"
        )

        var different = GenerationEngine3AuthoringDecisionCollection(context: context)
        try different.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-2"),
            category: .simplification,
            confidence: .weak,
            descriptor: "simplify-b"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3AuthoringDecisionCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testArtworkRepresentationEqualityAndHashing() throws {
        let context = makeContext()

        var leftCollection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try leftCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .detail,
            confidence: .strong,
            descriptor: "detail-a"
        )
        let left = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: leftCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        var rightCollection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try rightCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("decision-1"),
            category: .detail,
            confidence: .strong,
            descriptor: "detail-a"
        )
        let right = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: rightCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let different = GenerationEngine3ArtworkRepresentation(
            context: context,
            authoringConfidence: .weak,
            authoringState: .incomplete
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3ArtworkRepresentation>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var decisionIDs = Set<GenerationEngine3AuthoringDecisionIdentifier>()
        decisionIDs.insert(GenerationEngine3AuthoringDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3AuthoringDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3AuthoringDecisionIdentifier("decision-2"))
        XCTAssertEqual(decisionIDs.count, 2)

        var passes = Set<GenerationEngine3ArtworkAuthoringPassIdentity>()
        passes.insert(GenerationEngine3ArtworkAuthoringPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtworkAuthoringPassIdentity("pass-1"))
        passes.insert(GenerationEngine3ArtworkAuthoringPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Artwork Plan lineage preservation

    func testAuthoringDecisionContextPreservesArtworkPlanPassLineage() {
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        )
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")

        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: planningContext,
            authoringPassIdentity: authoringPass
        )

        XCTAssertEqual(context.artworkIdentity, planningContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, planningContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, planningContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, planningContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesArtworkPlanLineage(of: planningContext.planningPassIdentity)
        )
        XCTAssertTrue(context.belongs(to: authoringPass))
    }

    func testArtworkRepresentationPreservesArtworkPlanLineage() throws {
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-representation")
        let planningContext = GenerationEngine3PlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity("interpretation-pass-1"),
            planningPassIdentity: planningPass
        )
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            planningContext: planningContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-representation")
        )

        var collection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        let planningDecisionID = GenerationEngine3PlanningDecisionIdentifier("decision.preservation.mass-a")
        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.preservation.mass-a"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "authoring.preservation.mass-a",
            sourcePlanningDecisionIdentifier: planningDecisionID
        )

        let representation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: collection,
            authoringConfidence: .moderate,
            authoringState: .constructionReady
        )

        XCTAssertTrue(representation.preservesArtworkPlanLineage(of: planningPass))
        XCTAssertEqual(
            representation.orderedDecisions.first?.sourcePlanningDecisionIdentifier,
            planningDecisionID
        )
        XCTAssertEqual(
            try roundTrip(representation).orderedDecisions.first?.sourcePlanningDecisionIdentifier,
            planningDecisionID
        )
        XCTAssertTrue(
            try roundTrip(representation).preservesArtworkPlanLineage(of: planningPass)
        )
    }

    func testAuthoringDecisionPreservesSourcePlanningDecisionIdentifierLineage() throws {
        let context = makeContext(planningPassID: "planning-pass-source")
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        let planningDecisionID = GenerationEngine3PlanningDecisionIdentifier("decision.detail.essential-a")

        let decision = try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.essential-a"),
            category: .detail,
            confidence: .moderate,
            descriptor: "authoring.detail.essential-a",
            sourcePlanningDecisionIdentifier: planningDecisionID
        )

        XCTAssertEqual(decision.sourcePlanningDecisionIdentifier, planningDecisionID)
        XCTAssertTrue(
            decision.context.preservesArtworkPlanLineage(
                of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(decision).sourcePlanningDecisionIdentifier,
            planningDecisionID
        )
    }
}
