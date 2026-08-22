//
//  GenerationEngine3PaintabilityEvaluationFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Paintability Evaluation Representation Framework.
//  No Paintability Evaluation algorithms, Geometry Refinement behaviour, quality
//  validation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PaintabilityEvaluationFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        constructionPassID: String = "construction-pass-1",
        refinementPassID: String = "refinement-pass-1",
        evaluationPassID: String = "evaluation-pass-1"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionContext {
        GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3PaintabilityEvaluationDecisionCategory = .regionUsability,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        context: GenerationEngine3PaintabilityEvaluationDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "evaluate-region-a-usability",
        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier? = nil
    ) -> GenerationEngine3PaintabilityEvaluationDecision {
        GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceGeometryRefinementDecisionIdentifier: sourceGeometryRefinementDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Paintability Evaluation creation

    func testPaintabilityEvaluationCreationEmpty() {
        let context = makeContext()
        let evaluation = GenerationEngine3PaintabilityEvaluation(
            context: context,
            evaluationConfidence: .moderate,
            evaluationState: .incomplete
        )

        XCTAssertTrue(evaluation.isEmpty)
        XCTAssertEqual(evaluation.decisionCount, 0)
        XCTAssertEqual(evaluation.context, context)
        XCTAssertEqual(evaluation.evaluationConfidence, .moderate)
        XCTAssertEqual(evaluation.evaluationState, .incomplete)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluation.owningDomain, .paintabilityEvaluation)
    }

    func testPaintabilityEvaluationCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluate-region-subject-usability"
        )
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-2"),
            category: .regionAccessibility,
            confidence: .moderate,
            descriptor: "evaluate-region-subject-accessibility"
        )

        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        XCTAssertEqual(evaluation.decisionCount, 2)
        XCTAssertEqual(
            evaluation.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(evaluation.evaluationConfidence, .strong)
        XCTAssertEqual(evaluation.evaluationState, .validationReady)
        XCTAssertFalse(evaluation.isEmpty)
        XCTAssertEqual(evaluation.groupCount, 2)
        XCTAssertEqual(
            evaluation.kinds,
            [.regionUsability, .regionAccessibility]
        )
    }

    func testPaintabilityEvaluationRejectsMismatchedCollectionContext() {
        let evaluationContext = makeContext(evaluationPassID: "evaluation-pass-1")
        let foreignCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: makeContext(evaluationPassID: "evaluation-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluation(
                context: evaluationContext,
                decisions: foreignCollection,
                evaluationConfidence: .weak,
                evaluationState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    func testPaintabilityEvaluationKeepsFlatCollectionWhenConfidencePresent() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluate-usability-a"
        )
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-marker"
        )

        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .moderate,
            evaluationState: .coherent
        )

        XCTAssertTrue(evaluation.groups.isEmpty)
        XCTAssertEqual(evaluation.decisionCount, 2)
        XCTAssertEqual(evaluation.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
    }

    // MARK: - Decision / catalogue / identity

    func testPaintabilityEvaluationDecisionCreation() {
        let context = makeContext()
        let sourceRefinement = GenerationEngine3GeometryRefinementDecisionIdentifier("refinement-decision-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourceGeometryRefinementDecisionIdentifier: sourceRefinement
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .regionUsability)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "evaluate-region-a-usability")
        XCTAssertEqual(decision.sourceGeometryRefinementDecisionIdentifier, sourceRefinement)
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecision.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testPaintabilityEvaluationDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3PaintabilityEvaluationDecisionCategory] = [
            .regionUsability,
            .regionAccessibility,
            .regionReadability,
            .interactionSuitability,
            .geometricPaintability,
            .structuralPaintability,
            .evaluationPriority,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationDecisionCategory.allCases, expected)
    }

    func testPaintabilityEvaluationConfidenceCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
    }

    func testPaintabilityEvaluationStateCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationState.allCases,
            [.incomplete, .coherent, .validationReady, .invalidated]
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationState.validationReady.rawValue,
            "validationReady"
        )
    }

    func testPaintabilityEvaluationDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-a"),
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-a"),
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-b")
        )
    }

    func testPaintabilityEvaluationPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationPassIdentity("pass-a"),
            GenerationEngine3PaintabilityEvaluationPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluationPassIdentity("pass-a"),
            GenerationEngine3PaintabilityEvaluationPassIdentity("pass-b")
        )
    }

    func testPaintabilityEvaluationDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3PaintabilityEvaluationDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam")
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
            context.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionContext.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testPaintabilityEvaluationDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionCollection.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: makeContext())
        let sourceRefinement = GenerationEngine3GeometryRefinementDecisionIdentifier(
            "refinement-decision-region-a"
        )

        let first = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluate-region-mass-a",
            sourceGeometryRefinementDecisionIdentifier: sourceRefinement
        )
        let second = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-2"),
            category: .structuralPaintability,
            confidence: .moderate,
            descriptor: "evaluate-page-structure"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceGeometryRefinementDecisionIdentifier, sourceRefinement)
        XCTAssertNil(second.sourceGeometryRefinementDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .structuralPaintability), [second])
    }

    func testPaintabilityEvaluationIndexedLookupMatchesOrderedSearch() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluate-region-subject-usability"
        )
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-2"),
            category: .regionAccessibility,
            confidence: .moderate,
            descriptor: "evaluate-region-subject-accessibility"
        )
        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        for decision in evaluation.orderedDecisions {
            XCTAssertEqual(evaluation.decision(for: decision.identifier), decision)
            XCTAssertEqual(
                evaluation.orderedDecisions.first { $0.identifier == decision.identifier },
                evaluation.decision(for: decision.identifier)
            )
        }
        XCTAssertNil(
            evaluation.decision(
                for: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("missing")
            )
        )
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: makeContext(evaluationPassID: "evaluation-pass-1")
        )
        let foreign = makeDecision(context: makeContext(evaluationPassID: "evaluation-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-dup"),
            category: .regionAccessibility,
            confidence: .weak,
            descriptor: "accessibility-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-dup"),
                category: .regionReadability,
                confidence: .strong,
                descriptor: "readability-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(
            collection.decision(
                for: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-dup")
            )?.descriptor,
            "accessibility-a"
        )
        XCTAssertEqual(
            collection.decision(
                for: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-dup")
            )?.category,
            .regionAccessibility
        )
    }

    func testCollectionDuplicateAppendDoesNotOverwriteExistingBody() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let original = makeDecision(
            id: "decision-dup",
            category: .regionUsability,
            confidence: .weak,
            context: context,
            ordinal: 0,
            descriptor: "original-body"
        )
        try collection.append(original)

        let duplicate = makeDecision(
            id: "decision-dup",
            category: .geometricPaintability,
            confidence: .strong,
            context: context,
            ordinal: 1,
            descriptor: "replacement-body"
        )
        XCTAssertThrowsError(try collection.append(duplicate))
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered, [original])
        XCTAssertEqual(
            collection.decision(for: original.identifier),
            original
        )
    }

    func testEmptyCollectionLookupAndOrdering() {
        let collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: makeContext())
        XCTAssertTrue(collection.isEmpty)
        XCTAssertTrue(collection.ordered.isEmpty)
        XCTAssertNil(
            collection.decision(
                for: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("missing")
            )
        )
        XCTAssertFalse(
            collection.contains(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("missing")
            )
        )
    }

    func testSingleDecisionLookupAndOrdering() throws {
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: makeContext())
        let recorded = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("only"),
            category: .regionReadability,
            confidence: .moderate,
            descriptor: "single"
        )

        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered, [recorded])
        XCTAssertEqual(collection.decision(for: recorded.identifier), recorded)
        XCTAssertTrue(collection.contains(identifier: recorded.identifier))
        XCTAssertNil(
            collection.decision(
                for: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("missing")
            )
        )
    }

    func testRepeatedAppendPreservesDeterministicOrderAndIndexedLookup() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let first = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("first"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "first"
        )
        let second = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("second"),
            category: .regionAccessibility,
            confidence: .moderate,
            descriptor: "second"
        )
        let third = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("third"),
            category: .regionReadability,
            confidence: .weak,
            descriptor: "third"
        )

        XCTAssertEqual(collection.count, 3)
        XCTAssertEqual(collection.ordered.map(\.identifier), [first, second, third].map(\.identifier))
        XCTAssertEqual(collection.decision(for: second.identifier), second)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertEqual(collection.decision(for: third.identifier), third)
        XCTAssertEqual(collection.ordered.map(\.ordinal), [0, 1, 2])
    }

    // MARK: - Deterministic ordering

    func testPaintabilityEvaluationDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-a"),
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-b"),
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: context,
            decisions: [
                makeDecision(id: "decision-2", context: context, ordinal: 5),
                makeDecision(id: "decision-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(collection.ordered.map(\.ordinal), [1, 5])
    }

    func testCollectionsWithDifferentInsertionOrderAreEqualWhenOrderedMembershipMatches() throws {
        let context = makeContext()
        var first = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        var second = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let late = makeDecision(id: "decision-c", context: context, ordinal: 2)
        let early = makeDecision(id: "decision-a", context: context, ordinal: 0)
        let mid = makeDecision(id: "decision-b", context: context, ordinal: 1)

        try first.append(late)
        try first.append(early)
        try first.append(mid)

        try second.append(early)
        try second.append(mid)
        try second.append(late)

        XCTAssertEqual(first, second)
        XCTAssertEqual(first.hashValue, second.hashValue)
        XCTAssertEqual(first.ordered, second.ordered)
        XCTAssertEqual(first.decision(for: mid.identifier), mid)
        XCTAssertEqual(second.decision(for: late.identifier), late)
        XCTAssertEqual(
            try roundTrip(first).ordered.map(\.identifier),
            first.ordered.map(\.identifier)
        )
    }

    func testCollectionEncodingUsesDeterministicOrderNotInsertionOrder() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(collection)
        let decoded = try JSONDecoder().decode(
            GenerationEngine3PaintabilityEvaluationDecisionCollection.self,
            from: data
        )
        XCTAssertEqual(
            decoded.ordered.map(\.identifier),
            [
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-a"),
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-b"),
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-c"),
            ]
        )
        XCTAssertEqual(decoded, collection)
    }

    // MARK: - Codable round-tripping

    func testPaintabilityEvaluationDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .geometricPaintability,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "evaluate-form-paintability-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement-rt"
            )
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPaintabilityEvaluationDecisionContextCodableRoundTrip() throws {
        let original = makeContext(evaluationPassID: "evaluation-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPaintabilityEvaluationDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-rt")),
            GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-rt")),
            GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-rt")
        )
    }

    func testPaintabilityEvaluationCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3PaintabilityEvaluationDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3PaintabilityEvaluationConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3PaintabilityEvaluationState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testPaintabilityEvaluationDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .structuralPaintability,
            confidence: .moderate,
            descriptor: "evaluate-structure"
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPaintabilityEvaluationCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionReadability,
            confidence: .strong,
            descriptor: "evaluate-readability-a"
        )
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-2"),
            category: .interactionSuitability,
            confidence: .moderate,
            descriptor: "evaluate-interaction-a"
        )

        let original = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPaintabilityEvaluationDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(id: "decision-enc", ordinal: 4, descriptor: "token-enc")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)
        XCTAssertEqual(first, second)
    }

    // MARK: - Equality / hashing

    func testPaintabilityEvaluationDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-eq")
        let right = makeDecision(id: "decision-eq")
        let different = makeDecision(id: "decision-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    func testPaintabilityEvaluationEqualityAndHashing() throws {
        let context = makeContext()
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "usability"
        )

        let left = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        let right = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        XCTAssertEqual(left, right)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    // MARK: - Provenance / lineage

    func testPaintabilityEvaluationDecisionContextFromRefinementContextPreservesLineage() {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-lineage"),
            runIdentity: GenerationEngine3RunIdentity("run-lineage"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-lineage"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-lineage"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: evaluationPass
        )

        XCTAssertEqual(context.artworkIdentity, refinementContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, refinementContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, refinementContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, refinementContext.configurationIdentity)
        XCTAssertEqual(context.constructionPassIdentity, refinementContext.constructionPassIdentity)
        XCTAssertEqual(context.refinementPassIdentity, refinementContext.refinementPassIdentity)
        XCTAssertEqual(context.evaluationPassIdentity, evaluationPass)
        XCTAssertTrue(
            context.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            )
        )
        XCTAssertTrue(
            context.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            )
        )
    }

    func testPaintabilityEvaluationPreservesRefinedGeometryLineage() throws {
        let context = makeContext(
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage"
        )
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let sourceRefinement = GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.primary.0")
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-1"),
            category: .geometricPaintability,
            confidence: .strong,
            descriptor: "evaluate-geometry-a",
            sourceGeometryRefinementDecisionIdentifier: sourceRefinement
        )

        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        XCTAssertTrue(
            evaluation.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            )
        )
        XCTAssertTrue(
            evaluation.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            )
        )
        XCTAssertTrue(
            evaluation.belongs(
                to: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            )
        )
        XCTAssertEqual(
            evaluation.orderedDecisions.first?.sourceGeometryRefinementDecisionIdentifier,
            sourceRefinement
        )
    }

    // MARK: - Grouping

    func testPaintabilityEvaluationGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationGroupKind.paintabilityEvaluationDomainGroups,
            [
                .regionUsability,
                .regionAccessibility,
                .regionReadability,
                .interactionSuitability,
                .geometricPaintability,
                .structuralPaintability,
            ]
        )
    }

    func testPaintabilityEvaluationDecisionGroupRejectsMismatchedCategory() {
        let decision = makeDecision(category: .regionAccessibility)

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationDecisionGroup(
                kind: .regionUsability,
                decisions: [decision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Ownership / readiness boundaries

    func testFrameworkTypesDeclarePaintabilityEvaluationOwnershipOnly() {
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluation.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationDecision.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionCollection.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionContext.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluation.owningDomain,
            .geometryRefinement
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluation.owningDomain,
            .qualityValidation
        )
    }

    func testValidationReadyDoesNotClaimPublicationReadiness() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationState.validationReady.rawValue,
            "validationReady"
        )
        XCTAssertFalse(
            GenerationEngine3PaintabilityEvaluationState.allCases
                .map(\.rawValue)
                .contains("published")
        )
        XCTAssertFalse(
            GenerationEngine3PaintabilityEvaluationState.allCases
                .map(\.rawValue)
                .contains("publicationReady")
        )
    }

    func testIncompleteAndInvalidatedAreDistinctFromValidationReady() {
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluationState.incomplete,
            .validationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluationState.invalidated,
            .validationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3PaintabilityEvaluationState.coherent,
            .validationReady
        )
    }
}
