//
//  GenerationEngine3RefinedGeometryFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Geometry Refinement Representation Framework.
//  No Geometry Refinement algorithms, Region Construction, paintability,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RefinedGeometryFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        constructionPassID: String = "construction-pass-1",
        refinementPassID: String = "refinement-pass-1"
    ) -> GenerationEngine3GeometryRefinementDecisionContext {
        GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3GeometryRefinementDecisionCategory = .geometryForm,
        confidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        context: GenerationEngine3GeometryRefinementDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "strengthen-region-a-form",
        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier? = nil
    ) -> GenerationEngine3GeometryRefinementDecision {
        GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceRegionConstructionDecisionIdentifier: sourceRegionConstructionDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Refined Geometry creation

    func testRefinedGeometryCreationEmpty() {
        let context = makeContext()
        let refined = GenerationEngine3RefinedGeometry(
            context: context,
            refinementConfidence: .moderate,
            refinementState: .incomplete
        )

        XCTAssertTrue(refined.isEmpty)
        XCTAssertEqual(refined.decisionCount, 0)
        XCTAssertEqual(refined.context, context)
        XCTAssertEqual(refined.refinementConfidence, .moderate)
        XCTAssertEqual(refined.refinementState, .incomplete)
        XCTAssertEqual(GenerationEngine3RefinedGeometry.owningDomain, .geometryRefinement)
    }

    func testRefinedGeometryCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-region-subject-form"
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .boundaryQuality,
            confidence: .moderate,
            descriptor: "clarify-shared-edge-a-b"
        )

        let refined = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )

        XCTAssertEqual(refined.decisionCount, 2)
        XCTAssertEqual(
            refined.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(refined.refinementConfidence, .strong)
        XCTAssertEqual(refined.refinementState, .evaluationReady)
        XCTAssertFalse(refined.isEmpty)
        XCTAssertEqual(refined.groupCount, 2)
        XCTAssertEqual(
            refined.kinds,
            [.geometryForm, .boundaryQuality]
        )
    }

    func testRefinedGeometryRejectsMismatchedCollectionContext() {
        let refinedContext = makeContext(refinementPassID: "refinement-pass-1")
        let foreignCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: makeContext(refinementPassID: "refinement-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3RefinedGeometry(
                context: refinedContext,
                decisions: foreignCollection,
                refinementConfidence: .weak,
                refinementState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    func testRefinedGeometryKeepsFlatCollectionWhenConfidencePresent() throws {
        let context = makeContext()
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-form-a"
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-marker"
        )

        let refined = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: .moderate,
            refinementState: .coherent
        )

        XCTAssertTrue(refined.groups.isEmpty)
        XCTAssertEqual(refined.decisionCount, 2)
        XCTAssertEqual(refined.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
    }

    // MARK: - Geometry Refinement Decision creation

    func testGeometryRefinementDecisionCreation() {
        let context = makeContext()
        let sourceConstruction = GenerationEngine3RegionConstructionDecisionIdentifier("construction-decision-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourceRegionConstructionDecisionIdentifier: sourceConstruction
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .geometryForm)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "strengthen-region-a-form")
        XCTAssertEqual(decision.sourceRegionConstructionDecisionIdentifier, sourceConstruction)
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecision.owningDomain,
            .geometryRefinement
        )
    }

    func testGeometryRefinementDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3GeometryRefinementDecisionCategory] = [
            .geometryForm,
            .boundaryQuality,
            .regionReadability,
            .topologicalCurrency,
            .identityContinuity,
            .refinementPriority,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3GeometryRefinementDecisionCategory.allCases, expected)
    }

    func testGeometryRefinementConfidenceCatalogue() {
        let expected: [GenerationEngine3GeometryRefinementConfidence] = [
            .strong,
            .moderate,
            .weak,
            .ambiguous,
            .conflicting,
        ]

        XCTAssertEqual(GenerationEngine3GeometryRefinementConfidence.allCases, expected)
    }

    func testGeometryRefinementStateCatalogue() {
        let expected: [GenerationEngine3GeometryRefinementState] = [
            .incomplete,
            .coherent,
            .evaluationReady,
            .invalidated,
        ]

        XCTAssertEqual(GenerationEngine3GeometryRefinementState.allCases, expected)
    }

    // MARK: - Geometry Refinement Decision identity

    func testGeometryRefinementDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a"),
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a"),
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-b")
        )
    }

    func testGeometryRefinementPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementPassIdentity("pass-a"),
            GenerationEngine3GeometryRefinementPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3GeometryRefinementPassIdentity("pass-a"),
            GenerationEngine3GeometryRefinementPassIdentity("pass-b")
        )
    }

    func testGeometryRefinementDecisionIdentityDistinguishesRecords() {
        let left = makeDecision(id: "decision-a")
        let right = makeDecision(id: "decision-b")

        XCTAssertNotEqual(left, right)
        XCTAssertNotEqual(left.identifier, right.identifier)
    }

    func testGeometryRefinementDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3GeometryRefinementDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam")
        )

        XCTAssertEqual(context.artworkIdentity, core.artworkIdentity)
        XCTAssertEqual(context.runIdentity, core.runIdentity)
        XCTAssertEqual(context.sourceIdentity, GenerationEngine3SourceIdentity("source-cam"))
        XCTAssertTrue(context.isOwnedBy(runIdentity: core.runIdentity))
        XCTAssertTrue(context.isLinked(to: GenerationEngine3SourceIdentity("source-cam")))
        XCTAssertTrue(
            context.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionContext.owningDomain,
            .geometryRefinement
        )
    }

    func testGeometryRefinementDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3GeometryRefinementDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Geometry Refinement Decision collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionCollection.owningDomain,
            .geometryRefinement
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: makeContext())
        let sourceConstruction = GenerationEngine3RegionConstructionDecisionIdentifier(
            "construction-decision-region-a"
        )

        let first = try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-region-mass-a",
            sourceRegionConstructionDecisionIdentifier: sourceConstruction
        )
        let second = try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .topologicalCurrency,
            confidence: .moderate,
            descriptor: "update-adjacency-a-b"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceRegionConstructionDecisionIdentifier, sourceConstruction)
        XCTAssertNil(second.sourceRegionConstructionDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .topologicalCurrency), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: makeContext(refinementPassID: "refinement-pass-1")
        )
        let foreign = makeDecision(context: makeContext(refinementPassID: "refinement-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-dup"),
            category: .boundaryQuality,
            confidence: .weak,
            descriptor: "boundary-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-dup"),
                category: .regionReadability,
                confidence: .strong,
                descriptor: "readability-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testGeometryRefinementDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a"),
                GenerationEngine3GeometryRefinementDecisionIdentifier("decision-b"),
                GenerationEngine3GeometryRefinementDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3GeometryRefinementDecisionCollection(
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

    func testGeometryRefinementDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .identityContinuity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "preserve-region-identity-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction-rt"
            )
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testGeometryRefinementDecisionContextCodableRoundTrip() throws {
        let original = makeContext(refinementPassID: "refinement-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testGeometryRefinementDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3GeometryRefinementDecisionIdentifier("decision-rt")),
            GenerationEngine3GeometryRefinementDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-rt")),
            GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-rt")
        )
    }

    func testGeometryRefinementCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3GeometryRefinementDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3GeometryRefinementConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3GeometryRefinementState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testGeometryRefinementDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3GeometryRefinementDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .topologicalCurrency,
            confidence: .moderate,
            descriptor: "adjacency-subject-group"
        )
        try original.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-b",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction-2"
            )
        )

        let decoded = try roundTrip(original)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.ordered.map(\.identifier), original.ordered.map(\.identifier))
    }

    func testRefinedGeometryCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-region-subject-first"
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .boundaryQuality,
            confidence: .moderate,
            descriptor: "boundary-subject-background"
        )

        let original = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: .strong,
            refinementState: .coherent
        )

        XCTAssertEqual(try roundTrip(original), original)
        XCTAssertEqual(try roundTrip(original).refinementState, .coherent)
    }

    func testGeometryRefinementDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(category: .topologicalCurrency, confidence: .conflicting)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)

        XCTAssertEqual(first, second)
    }

    func testCollectionEncodingIsDeterministicForSameMembership() throws {
        let context = makeContext()
        var firstCollection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try firstCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))
        try firstCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))

        var secondCollection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try secondCollection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try secondCollection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]

        XCTAssertEqual(try encoder.encode(firstCollection), try encoder.encode(secondCollection))
    }

    // MARK: - Equality and hashing

    func testGeometryRefinementDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let right = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "same")
        let different = makeDecision(id: "decision-hash", ordinal: 2, descriptor: "other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3GeometryRefinementDecision>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testGeometryRefinementDecisionContextEqualityAndHashing() {
        let left = makeContext()
        let right = makeContext()
        let different = makeContext(refinementPassID: "refinement-pass-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3GeometryRefinementDecisionContext>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testGeometryRefinementDecisionCollectionEqualityAndHashing() throws {
        let context = makeContext()

        var left = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try left.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-a"
        )

        var right = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try right.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "strengthen-a"
        )

        var different = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try different.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"),
            category: .topologicalCurrency,
            confidence: .weak,
            descriptor: "adjacency-b"
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3GeometryRefinementDecisionCollection>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testRefinedGeometryEqualityAndHashing() throws {
        let context = makeContext()

        var leftCollection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try leftCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "form-a"
        )
        let left = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: leftCollection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )

        var rightCollection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try rightCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "form-a"
        )
        let right = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: rightCollection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )

        let different = GenerationEngine3RefinedGeometry(
            context: context,
            refinementConfidence: .weak,
            refinementState: .incomplete
        )

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)

        var set = Set<GenerationEngine3RefinedGeometry>()
        set.insert(left)
        set.insert(right)
        set.insert(different)

        XCTAssertEqual(set.count, 2)
    }

    func testIdentifierHashingIsConsistentWithEquality() {
        var decisionIDs = Set<GenerationEngine3GeometryRefinementDecisionIdentifier>()
        decisionIDs.insert(GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3GeometryRefinementDecisionIdentifier("decision-1"))
        decisionIDs.insert(GenerationEngine3GeometryRefinementDecisionIdentifier("decision-2"))
        XCTAssertEqual(decisionIDs.count, 2)

        var passes = Set<GenerationEngine3GeometryRefinementPassIdentity>()
        passes.insert(GenerationEngine3GeometryRefinementPassIdentity("pass-1"))
        passes.insert(GenerationEngine3GeometryRefinementPassIdentity("pass-1"))
        passes.insert(GenerationEngine3GeometryRefinementPassIdentity("pass-2"))
        XCTAssertEqual(passes.count, 2)
    }

    // MARK: - Region Model lineage preservation

    func testGeometryRefinementDecisionContextPreservesRegionModelPassLineage() {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-lineage"
            )
        )
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")

        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: refinementPass
        )

        XCTAssertEqual(context.artworkIdentity, constructionContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, constructionContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, constructionContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, constructionContext.configurationIdentity)
        XCTAssertTrue(
            context.preservesRegionModelLineage(of: constructionContext.constructionPassIdentity)
        )
        XCTAssertTrue(context.belongs(to: refinementPass))
    }

    func testRefinedGeometryPreservesRegionModelLineage() throws {
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity(
            "construction-pass-region-model"
        )
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: constructionPass
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-region-model"
            )
        )

        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: refinementContext)
        let constructionDecisionID = GenerationEngine3RegionConstructionDecisionIdentifier(
            "construction.region.mass-a"
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.form.mass-a"),
            category: .geometryForm,
            confidence: .moderate,
            descriptor: "refinement.form.mass-a",
            sourceRegionConstructionDecisionIdentifier: constructionDecisionID
        )

        let refined = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: collection,
            refinementConfidence: .moderate,
            refinementState: .evaluationReady
        )

        XCTAssertTrue(refined.preservesRegionModelLineage(of: constructionPass))
        XCTAssertEqual(
            refined.orderedDecisions.first?.sourceRegionConstructionDecisionIdentifier,
            constructionDecisionID
        )
        XCTAssertEqual(
            try roundTrip(refined).orderedDecisions.first?.sourceRegionConstructionDecisionIdentifier,
            constructionDecisionID
        )
        XCTAssertTrue(
            try roundTrip(refined).preservesRegionModelLineage(of: constructionPass)
        )
    }

    func testGeometryRefinementDecisionPreservesSourceRegionConstructionDecisionIdentifierLineage() throws {
        let context = makeContext(constructionPassID: "construction-pass-source")
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        let constructionDecisionID = GenerationEngine3RegionConstructionDecisionIdentifier(
            "construction.region.essential-a"
        )

        let decision = try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.form.essential-a"),
            category: .geometryForm,
            confidence: .moderate,
            descriptor: "refinement.form.essential-a",
            sourceRegionConstructionDecisionIdentifier: constructionDecisionID
        )

        XCTAssertEqual(decision.sourceRegionConstructionDecisionIdentifier, constructionDecisionID)
        XCTAssertTrue(
            decision.context.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-source")
            )
        )
        XCTAssertEqual(
            try roundTrip(decision).sourceRegionConstructionDecisionIdentifier,
            constructionDecisionID
        )
    }

    // MARK: - Ownership and publication boundary

    func testFrameworkTypesDeclareGeometryRefinementOwnershipOnly() {
        XCTAssertEqual(GenerationEngine3RefinedGeometry.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3GeometryRefinementDecision.owningDomain, .geometryRefinement)
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionCollection.owningDomain,
            .geometryRefinement
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionContext.owningDomain,
            .geometryRefinement
        )
        XCTAssertNotEqual(
            GenerationEngine3RefinedGeometry.owningDomain,
            .regionConstruction
        )
        XCTAssertNotEqual(
            GenerationEngine3RefinedGeometry.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertNotEqual(
            GenerationEngine3RefinedGeometry.owningDomain,
            .publication
        )
    }

    func testRefinementStateDoesNotClaimPublicationReadiness() {
        for state in GenerationEngine3GeometryRefinementState.allCases {
            XCTAssertFalse(state.rawValue.localizedCaseInsensitiveContains("publication"))
            XCTAssertNotEqual(state.rawValue, "publicationReady")
        }
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementState.evaluationReady.rawValue,
            "evaluationReady"
        )
    }
}
