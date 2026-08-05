//
//  GenerationEngine3RegionModelFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Region Model Framework.
//  No Region Construction algorithms, Geometry Refinement, paintability,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RegionModelFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        authoringPassID: String = "authoring-pass-1",
        constructionPassID: String = "construction-pass-1"
    ) -> GenerationEngine3RegionConstructionDecisionContext {
        GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3RegionConstructionDecisionCategory = .regionIdentity,
        confidence: GenerationEngine3RegionConstructionConfidence = .strong,
        context: GenerationEngine3RegionConstructionDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "establish-region-a",
        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier? = nil
    ) -> GenerationEngine3RegionConstructionDecision {
        GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceAuthoringDecisionIdentifier: sourceAuthoringDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Region Model creation

    func testRegionModelCreationEmpty() {
        let context = makeContext()
        let model = GenerationEngine3RegionModel(
            context: context,
            constructionConfidence: .moderate,
            constructionState: .incomplete
        )

        XCTAssertTrue(model.isEmpty)
        XCTAssertEqual(model.decisionCount, 0)
        XCTAssertEqual(model.context, context)
        XCTAssertEqual(model.constructionConfidence, .moderate)
        XCTAssertEqual(model.constructionState, .incomplete)
        XCTAssertEqual(GenerationEngine3RegionModel.owningDomain, .regionConstruction)
    }

    func testRegionModelCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "establish-region-subject"
        )
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"),
            category: .paletteRealisation,
            confidence: .moderate,
            descriptor: "realise-palette-entry-a"
        )

        let model = try GenerationEngine3RegionModel(
            context: context,
            decisions: collection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        XCTAssertEqual(model.decisionCount, 2)
        XCTAssertEqual(
            model.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(model.constructionConfidence, .strong)
        XCTAssertEqual(model.constructionState, .refinementReady)
        XCTAssertFalse(model.isEmpty)
    }

    func testRegionModelRejectsMismatchedCollectionContext() {
        let modelContext = makeContext(constructionPassID: "construction-pass-1")
        let foreignCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: makeContext(constructionPassID: "construction-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3RegionModel(
                context: modelContext,
                decisions: foreignCollection,
                constructionConfidence: .weak,
                constructionState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - Region Construction Decision creation

    func testRegionConstructionDecisionCreation() {
        let context = makeContext()
        let sourceAuthoring = GenerationEngine3AuthoringDecisionIdentifier("authoring-decision-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourceAuthoringDecisionIdentifier: sourceAuthoring
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .regionIdentity)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "establish-region-a")
        XCTAssertEqual(decision.sourceAuthoringDecisionIdentifier, sourceAuthoring)
        XCTAssertEqual(
            GenerationEngine3RegionConstructionDecision.owningDomain,
            .regionConstruction
        )
    }

    func testRegionConstructionDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3RegionConstructionDecisionCategory] = [
            .regionIdentity,
            .structuralRelationship,
            .boundaryParticipation,
            .paletteRealisation,
            .constructionPriority,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3RegionConstructionDecisionCategory.allCases, expected)
    }

    func testRegionConstructionConfidenceCatalogue() {
        let expected: [GenerationEngine3RegionConstructionConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3RegionConstructionConfidence.allCases, expected)
    }

    func testRegionConstructionStateCatalogue() {
        let expected: [GenerationEngine3RegionConstructionState] = [
            .incomplete,
            .coherent,
            .refinementReady,
            .invalidated,
        ]

        XCTAssertEqual(GenerationEngine3RegionConstructionState.allCases, expected)
    }

    // MARK: - Region Construction Decision identity

    func testRegionConstructionDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-a"),
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-a"),
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-b")
        )
    }

    func testRegionConstructionPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3RegionConstructionPassIdentity("pass-a"),
            GenerationEngine3RegionConstructionPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3RegionConstructionPassIdentity("pass-a"),
            GenerationEngine3RegionConstructionPassIdentity("pass-b")
        )
    }

    func testRegionConstructionDecisionIdentityDistinguishesRecords() {
        let left = makeDecision(id: "decision-a")
        let right = makeDecision(id: "decision-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testRegionConstructionDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3RegionConstructionDecisionContext.owningDomain,
            .regionConstruction
        )
    }

    func testRegionConstructionDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3RegionConstructionDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Region Construction Decision collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3RegionConstructionDecisionCollection.owningDomain,
            .regionConstruction
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: makeContext())
        let sourceAuthoring = GenerationEngine3AuthoringDecisionIdentifier("authoring-decision-preservation-1")

        let first = try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "establish-region-mass-a",
            sourceAuthoringDecisionIdentifier: sourceAuthoring
        )
        let second = try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"),
            category: .structuralRelationship,
            confidence: .moderate,
            descriptor: "adjacency-a-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceAuthoringDecisionIdentifier, sourceAuthoring)
        XCTAssertNil(second.sourceAuthoringDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .structuralRelationship), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3RegionConstructionDecisionCollection(
            context: makeContext(constructionPassID: "construction-pass-1")
        )
        let foreign = makeDecision(context: makeContext(constructionPassID: "construction-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-dup"),
            category: .boundaryParticipation,
            confidence: .weak,
            descriptor: "boundary-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-dup"),
                category: .paletteRealisation,
                confidence: .strong,
                descriptor: "palette-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testRegionConstructionDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3RegionConstructionDecisionIdentifier("decision-a"),
                GenerationEngine3RegionConstructionDecisionIdentifier("decision-b"),
                GenerationEngine3RegionConstructionDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3RegionConstructionDecisionCollection(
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

    func testRegionConstructionDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .paletteRealisation,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "palette-budget",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("authoring-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testRegionConstructionDecisionContextCodableRoundTrip() throws {
        let original = makeContext(constructionPassID: "construction-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testRegionConstructionDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3RegionConstructionDecisionIdentifier("decision-rt")),
            GenerationEngine3RegionConstructionDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3RegionConstructionPassIdentity("construction-pass-rt")),
            GenerationEngine3RegionConstructionPassIdentity("construction-pass-rt")
        )
    }

    func testRegionConstructionCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3RegionConstructionDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3RegionConstructionConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3RegionConstructionState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testRegionConstructionDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3RegionConstructionDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .structuralRelationship,
            confidence: .moderate,
            descriptor: "hierarchy-subject-group"
        )
        try original.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("authoring-2")
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testRegionModelCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "establish-region-subject-first"
        )
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "boundary-subject-background"
        )

        let original = try GenerationEngine3RegionModel(
            context: context,
            decisions: collection,
            constructionConfidence: .strong,
            constructionState: .coherent
        )

        XCTAssertEqual(try roundTrip(original), original)
        XCTAssertEqual(try roundTrip(original).constructionState, .coherent)
    }

    func testRegionConstructionDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(category: .structuralRelationship, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try firstCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))
        try firstCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try secondCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try secondCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testRegionConstructionDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let right = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let different = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3RegionConstructionDecision>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testRegionConstructionDecisionContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(constructionPassID: "construction-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3RegionConstructionDecisionContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testRegionConstructionDecisionCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try left.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "establish-a"
        )

        var right = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try right.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "establish-a"
        )

        var different = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try different.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"),
            category: .structuralRelationship,
            confidence: .weak,
            descriptor: "adjacency-b"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3RegionConstructionDecisionCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testRegionModelEqualityAndHashing() throws {
        let context = makeContext()

        var leftCollection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try leftCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "region-a"
        )
        let left = try GenerationEngine3RegionModel(
            context: context,
            decisions: leftCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        var rightCollection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try rightCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "region-a"
        )
        let right = try GenerationEngine3RegionModel(
            context: context,
            decisions: rightCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        let different = GenerationEngine3RegionModel(
            context: context,
            constructionConfidence: .weak,
            constructionState: .incomplete
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3RegionModel>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var decisionIDs = Set<GenerationEngine3RegionConstructionDecisionIdentifier>()
        decisionIDs.insert(GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3RegionConstructionDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3RegionConstructionDecisionIdentifier("decision-2"))
        XCTAssertEqual(decisionIDs.count, 2)

        var passes = Set<GenerationEngine3RegionConstructionPassIdentity>()
        passes.insert(GenerationEngine3RegionConstructionPassIdentity("pass-1"))
        passes.insert(GenerationEngine3RegionConstructionPassIdentity("pass-1"))
        passes.insert(GenerationEngine3RegionConstructionPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Artwork Representation lineage preservation

    func testRegionConstructionDecisionContextPreservesArtworkRepresentationPassLineage() {
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        )
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")

        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: constructionPass
        )

        XCTAssertEqual(context.artworkIdentity, authoringContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, authoringContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, authoringContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, authoringContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesArtworkRepresentationLineage(of: authoringContext.authoringPassIdentity)
        )
        XCTAssertTrue(context.belongs(to: constructionPass))
    }

    func testRegionModelPreservesArtworkRepresentationLineage() throws {
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-representation")
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-1"),
            authoringPassIdentity: authoringPass
        )
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-representation")
        )

        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: constructionContext)
        let authoringDecisionID = GenerationEngine3AuthoringDecisionIdentifier("authoring.preservation.mass-a")
        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.region.mass-a"),
            category: .regionIdentity,
            confidence: .moderate,
            descriptor: "construction.region.mass-a",
            sourceAuthoringDecisionIdentifier: authoringDecisionID
        )

        let model = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: collection,
            constructionConfidence: .moderate,
            constructionState: .refinementReady
        )

        XCTAssertTrue(model.preservesArtworkRepresentationLineage(of: authoringPass))
        XCTAssertEqual(
            model.orderedDecisions.first?.sourceAuthoringDecisionIdentifier,
            authoringDecisionID
        )
        XCTAssertEqual(
            try roundTrip(model).orderedDecisions.first?.sourceAuthoringDecisionIdentifier,
            authoringDecisionID
        )
        XCTAssertTrue(
            try roundTrip(model).preservesArtworkRepresentationLineage(of: authoringPass)
        )
    }

    func testRegionConstructionDecisionPreservesSourceAuthoringDecisionIdentifierLineage() throws {
        let context = makeContext(authoringPassID: "authoring-pass-source")
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        let authoringDecisionID = GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.essential-a")

        let decision = try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.region.essential-a"),
            category: .regionIdentity,
            confidence: .moderate,
            descriptor: "construction.region.essential-a",
            sourceAuthoringDecisionIdentifier: authoringDecisionID
        )

        XCTAssertEqual(decision.sourceAuthoringDecisionIdentifier, authoringDecisionID)
        XCTAssertTrue(
            decision.context.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(decision).sourceAuthoringDecisionIdentifier,
            authoringDecisionID
        )
    }
}
