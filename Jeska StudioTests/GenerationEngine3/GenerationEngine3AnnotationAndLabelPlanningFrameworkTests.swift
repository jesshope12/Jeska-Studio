//
//  GenerationEngine3AnnotationAndLabelPlanningFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Annotation & Label Planning Representation Framework.
//  No Annotation & Label Planning algorithms, placement solvers, collision logic,
//  rendering, publication, Strategy, Primary, Secondary, or Assembly behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3AnnotationAndLabelPlanningFrameworkTests: XCTestCase {

    // MARK: - Fixtures

    private func makeContext(
        artworkID: String = "artwork-1",
        runID: String = "run-1",
        sourceID: String = "source-1",
        configID: String = "config-1",
        authoringPassID: String = "authoring-pass-1",
        constructionPassID: String = "construction-pass-1",
        refinementPassID: String = "refinement-pass-1",
        evaluationPassID: String = "evaluation-pass-1",
        validationPassID: String = "validation-pass-1",
        planningPassID: String = "planning-pass-1"
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecisionContext {
        GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(validationPassID),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory = .annotationEligibility,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "plan-annotation-eligibility",
        labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation? = nil,
        labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) -> GenerationEngine3AnnotationAndLabelPlanningDecision {
        GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            labelAssociation: labelAssociation,
            labelPlacement: labelPlacement,
            sourceQualityValidationDecisionIdentifier: sourceQualityValidationDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Annotation & Label Planning creation

    func testAnnotationAndLabelPlanningCreationEmpty() {
        let context = makeContext()
        let planning = GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            planningConfidence: .moderate,
            planningState: .incomplete
        )

        XCTAssertTrue(planning.isEmpty)
        XCTAssertEqual(planning.decisionCount, 0)
        XCTAssertEqual(planning.context, context)
        XCTAssertEqual(planning.planningConfidence, .moderate)
        XCTAssertEqual(planning.planningState, .incomplete)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .labelPlanning)
    }

    func testAnnotationAndLabelPlanningCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .annotationEligibility,
            confidence: .strong,
            descriptor: "plan-annotation-eligibility"
        )
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-2"),
            category: .labelAssociation,
            confidence: .moderate,
            descriptor: "plan-label-association",
            labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                regionIdentityDescriptor: "region-a",
                labelIdentityDescriptor: "label-3",
                colourIdentityDescriptor: "colour-7"
            )
        )

        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .strong,
            planningState: .planningReady
        )

        XCTAssertEqual(planning.decisionCount, 2)
        XCTAssertEqual(
            planning.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(planning.planningConfidence, .strong)
        XCTAssertEqual(planning.planningState, .planningReady)
        XCTAssertFalse(planning.isEmpty)
        XCTAssertEqual(planning.groupCount, 2)
        XCTAssertEqual(
            planning.kinds,
            [.annotationEligibility, .labelAssociation]
        )
    }

    func testAnnotationAndLabelPlanningRejectsMismatchedCollectionContext() {
        let planningContext = makeContext(planningPassID: "planning-pass-1")
        let foreignCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: makeContext(planningPassID: "planning-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanning(
                context: planningContext,
                decisions: foreignCollection,
                planningConfidence: .weak,
                planningState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    func testAnnotationAndLabelPlanningKeepsFlatCollectionWhenConfidencePresent() throws {
        let context = makeContext()
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .labelEligibility,
            confidence: .strong,
            descriptor: "plan-label-eligibility-a"
        )
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-marker"
        )

        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .moderate,
            planningState: .coherent
        )

        XCTAssertTrue(planning.groups.isEmpty)
        XCTAssertEqual(planning.decisionCount, 2)
        XCTAssertEqual(planning.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
    }

    // MARK: - Decision / catalogue / identity

    func testAnnotationAndLabelPlanningDecisionCreation() {
        let context = makeContext()
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier("validation-decision-1")
        let association = GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
            regionIdentityDescriptor: "region-1",
            labelIdentityDescriptor: "label-1"
        )
        let placement = GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
            status: .planned,
            positionDescriptor: "centroid-candidate-a",
            orientationDescriptor: "upright",
            rationaleDescriptor: "readable-interior",
            confidence: .strong
        )
        let decision = makeDecision(
            category: .labelPlacement,
            context: context,
            ordinal: 3,
            descriptor: "plan-label-placement",
            labelAssociation: association,
            labelPlacement: placement,
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .labelPlacement)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "plan-label-placement")
        XCTAssertEqual(decision.labelAssociation, association)
        XCTAssertEqual(decision.labelPlacement, placement)
        XCTAssertEqual(decision.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecision.owningDomain,
            .labelPlanning
        )
    }

    func testAnnotationAndLabelPlanningDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3AnnotationAndLabelPlanningDecisionCategory] = [
            .annotationEligibility,
            .annotationAssociation,
            .annotationOrdering,
            .annotationPriority,
            .labelEligibility,
            .labelAssociation,
            .labelPlacement,
            .labelReadability,
            .labelCollision,
            .labelOrdering,
            .labelPriority,
            .planningReadiness,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases, expected)
    }

    func testAnnotationAndLabelPlanningConfidenceCatalogue() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
    }

    func testAnnotationAndLabelPlanningStateCatalogue() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases,
            [.incomplete, .coherent, .planningReady, .invalidated]
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.planningReady.rawValue,
            "planningReady"
        )
    }

    func testAnnotationAndLabelPlanningDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-a"),
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-a"),
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-b")
        )
    }

    func testAnnotationAndLabelPlanningPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("pass-a"),
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("pass-a"),
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("pass-b")
        )
    }

    func testAnnotationAndLabelPlanningDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam")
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
            context.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam")
            )
        )
        XCTAssertTrue(
            context.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionContext.owningDomain,
            .labelPlanning
        )
    }

    func testAnnotationAndLabelPlanningDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam"),
                planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.owningDomain,
            .labelPlanning
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: makeContext())
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier(
            "validation-decision-region-a"
        )
        let association = GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
            regionIdentityDescriptor: "region-a",
            labelIdentityDescriptor: "label-2"
        )

        let first = try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .labelAssociation,
            confidence: .strong,
            descriptor: "plan-label-association",
            labelAssociation: association,
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )
        let second = try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-2"),
            category: .labelReadability,
            confidence: .moderate,
            descriptor: "plan-label-readability"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.labelAssociation, association)
        XCTAssertEqual(first.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertNil(second.sourceQualityValidationDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .labelReadability), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: makeContext(planningPassID: "planning-pass-1")
        )
        let foreign = makeDecision(context: makeContext(planningPassID: "planning-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-dup"),
            category: .labelCollision,
            confidence: .weak,
            descriptor: "collision-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-dup"),
                category: .labelOrdering,
                confidence: .strong,
                descriptor: "ordering-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testAnnotationAndLabelPlanningDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-a"),
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-b"),
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: context,
            decisions: [
                makeDecision(id: "decision-2", context: context, ordinal: 5),
                makeDecision(id: "decision-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(collection.ordered.map(\.ordinal), [1, 5])
    }

    // MARK: - Codable round-tripping

    func testAnnotationAndLabelPlanningDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .labelPlacement,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "plan-label-placement-a",
            labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
                status: .candidate,
                positionDescriptor: "anchor-rt",
                orientationDescriptor: "rotated-slightly",
                rationaleDescriptor: "avoid-edge",
                confidence: .moderate
            ),
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation-rt"
            )
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAnnotationAndLabelPlanningDecisionContextCodableRoundTrip() throws {
        let original = makeContext(planningPassID: "planning-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAnnotationAndLabelPlanningDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-rt")),
            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-rt")),
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-rt")
        )
    }

    func testAnnotationAndLabelPlanningCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3AnnotationAndLabelPlanningConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3AnnotationAndLabelPlanningState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
        for status in GenerationEngine3AnnotationAndLabelPlanningLabelPlacementStatus.allCases {
            XCTAssertEqual(try roundTrip(status), status)
        }
    }

    func testAnnotationAndLabelPlanningDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .annotationAssociation,
            confidence: .moderate,
            descriptor: "plan-annotation-association"
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAnnotationAndLabelPlanningCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .labelEligibility,
            confidence: .strong,
            descriptor: "plan-label-eligibility"
        )
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-2"),
            category: .labelCollision,
            confidence: .moderate,
            descriptor: "plan-label-collision"
        )

        let original = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .strong,
            planningState: .planningReady
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testAnnotationAndLabelPlanningLabelAssociationAndPlacementCodableRoundTrip() throws {
        let association = GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
            regionIdentityDescriptor: "region-rt",
            labelIdentityDescriptor: "label-rt",
            colourIdentityDescriptor: "colour-rt"
        )
        let placement = GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
            status: .planned,
            positionDescriptor: "position-rt",
            orientationDescriptor: "orientation-rt",
            rationaleDescriptor: "rationale-rt",
            confidence: .strong
        )

        XCTAssertEqual(try roundTrip(association), association)
        XCTAssertEqual(try roundTrip(placement), placement)
    }

    func testAnnotationAndLabelPlanningGroupCodableRoundTrip() throws {
        let decision = makeDecision(category: .labelReadability)
        let group = try GenerationEngine3AnnotationAndLabelPlanningDecisionGroup(
            kind: .labelReadability,
            decisions: [decision]
        )
        XCTAssertEqual(try roundTrip(group), group)
    }

    func testAnnotationAndLabelPlanningDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(id: "decision-enc", ordinal: 4, descriptor: "token-enc")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)
        XCTAssertEqual(first, second)
    }

    // MARK: - Equality / hashing

    func testAnnotationAndLabelPlanningDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-eq")
        let right = makeDecision(id: "decision-eq")
        let different = makeDecision(id: "decision-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    func testAnnotationAndLabelPlanningEqualityAndHashing() throws {
        let context = makeContext()
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .annotationEligibility,
            confidence: .strong,
            descriptor: "eligibility"
        )

        let left = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .strong,
            planningState: .planningReady
        )
        let right = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .strong,
            planningState: .planningReady
        )

        XCTAssertEqual(left, right)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    // MARK: - Provenance / lineage

    func testAnnotationAndLabelPlanningDecisionContextFromValidationContextPreservesLineage() {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-lineage"),
            runIdentity: GenerationEngine3RunIdentity("run-lineage"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-lineage"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-lineage"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
        )
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
        let context = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            validationContext: validationContext,
            planningPassIdentity: planningPass
        )

        XCTAssertEqual(context.artworkIdentity, validationContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, validationContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, validationContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, validationContext.configurationIdentity)
        XCTAssertEqual(context.authoringPassIdentity, validationContext.authoringPassIdentity)
        XCTAssertEqual(context.constructionPassIdentity, validationContext.constructionPassIdentity)
        XCTAssertEqual(context.refinementPassIdentity, validationContext.refinementPassIdentity)
        XCTAssertEqual(context.evaluationPassIdentity, validationContext.evaluationPassIdentity)
        XCTAssertEqual(context.validationPassIdentity, validationContext.validationPassIdentity)
        XCTAssertEqual(context.planningPassIdentity, planningPass)
        XCTAssertTrue(
            context.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            )
        )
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
        XCTAssertTrue(
            context.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            )
        )
        XCTAssertTrue(
            context.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
            )
        )
    }

    func testAnnotationAndLabelPlanningPreservesCompletedGenerationLineage() throws {
        let context = makeContext(
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            validationPassID: "validation-pass-lineage",
            planningPassID: "planning-pass-lineage"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier("validation.primary.0")
        try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .planningReadiness,
            confidence: .strong,
            descriptor: "plan-readiness-a",
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .strong,
            planningState: .coherent
        )

        XCTAssertTrue(
            planning.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            )
        )
        XCTAssertTrue(
            planning.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            )
        )
        XCTAssertTrue(
            planning.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            )
        )
        XCTAssertTrue(
            planning.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            )
        )
        XCTAssertTrue(
            planning.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
            )
        )
        XCTAssertTrue(
            planning.belongs(
                to: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
            )
        )
        XCTAssertEqual(
            planning.orderedDecisions.first?.sourceQualityValidationDecisionIdentifier,
            sourceValidation
        )
    }

    // MARK: - Grouping

    func testAnnotationAndLabelPlanningGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningGroupKind.annotationAndLabelPlanningDomainGroups,
            [
                .annotationEligibility,
                .annotationAssociation,
                .labelEligibility,
                .labelAssociation,
                .labelPlacement,
                .labelReadability,
                .labelCollision,
            ]
        )
    }

    func testAnnotationAndLabelPlanningDecisionGroupRejectsMismatchedCategory() {
        let decision = makeDecision(category: .labelEligibility)

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningDecisionGroup(
                kind: .annotationEligibility,
                decisions: [decision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Diagnostics (shared conventions)

    func testAnnotationAndLabelPlanningDiagnosticsUseSharedInfrastructureWithOwnedDomain() {
        let record = GenerationEngine3DiagnosticRecord(
            domain: .labelPlanning,
            runIdentity: GenerationEngine3RunIdentity("run-diagnostics"),
            detail: "annotation-and-label-planning-framework-diagnostic",
            category: .contract
        )

        XCTAssertEqual(record.domain, .labelPlanning)
        XCTAssertEqual(record.category, .contract)
        XCTAssertEqual(record.detail, "annotation-and-label-planning-framework-diagnostic")
    }

    // MARK: - Ownership / readiness boundaries

    func testFrameworkTypesDeclareLabelPlanningOwnershipOnly() {
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningDecision.owningDomain, .labelPlanning)
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.owningDomain,
            .labelPlanning
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionContext.owningDomain,
            .labelPlanning
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningLabelAssociation.owningDomain,
            .labelPlanning
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningLabelPlacement.owningDomain,
            .labelPlanning
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanning.owningDomain,
            .qualityValidation
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanning.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanning.owningDomain,
            .geometryRefinement
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanning.owningDomain,
            .publication
        )
    }

    func testAnnotationAndLabelPlanningConfidenceRemainsDistinctFromUpstreamConfidenceTypes() {
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningConfidence.self),
            ObjectIdentifier(GenerationEngine3QualityValidationConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningConfidence.self),
            ObjectIdentifier(GenerationEngine3PaintabilityEvaluationConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningConfidence.self),
            ObjectIdentifier(GenerationEngine3GeometryRefinementConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningConfidence.self),
            ObjectIdentifier(GenerationEngine3RegionConstructionConfidence.self)
        )
    }

    func testPlanningReadyMeansPublicationPlanningReadinessNotPublicationReadiness() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.planningReady.rawValue,
            "planningReady"
        )
        XCTAssertFalse(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases
                .map(\.rawValue)
                .contains("published")
        )
        XCTAssertFalse(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases
                .map(\.rawValue)
                .contains("publicationReady")
        )
        XCTAssertFalse(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases
                .map(\.rawValue)
                .contains("exportReady")
        )
        XCTAssertFalse(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases
                .map(\.rawValue)
                .contains("validationReady")
        )
    }

    func testIncompleteAndInvalidatedAreDistinctFromPlanningReady() {
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.incomplete,
            .planningReady
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.invalidated,
            .planningReady
        )
        XCTAssertNotEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.coherent,
            .planningReady
        )
    }

    func testDecisionCategoriesPreserveAnnotationVersusLabelDistinction() {
        let categories = Set(GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases.map(\.rawValue))
        XCTAssertTrue(categories.contains("annotationEligibility"))
        XCTAssertTrue(categories.contains("annotationAssociation"))
        XCTAssertTrue(categories.contains("labelEligibility"))
        XCTAssertTrue(categories.contains("labelAssociation"))
        XCTAssertTrue(categories.contains("labelPlacement"))
        XCTAssertFalse(categories.contains("overallCoherence"))
        XCTAssertFalse(categories.contains("validationReadiness"))
    }

    func testDecisionCategoriesDoNotCopyQualityValidationVocabulary() {
        let planningCategories = Set(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases.map(\.rawValue)
        )
        let qualitySpecificCategories = Set(
            GenerationEngine3QualityValidationDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )

        XCTAssertTrue(planningCategories.isDisjoint(with: qualitySpecificCategories))
        XCTAssertFalse(planningCategories.contains("overallCoherence"))
        XCTAssertFalse(planningCategories.contains("paintabilityResultIntegrity"))
        XCTAssertFalse(planningCategories.contains("validationReadiness"))
        XCTAssertTrue(planningCategories.contains("planningReadiness"))
        XCTAssertTrue(planningCategories.contains("labelPlacement"))
    }

    // MARK: - Invalid representation / Codable fail-closed

    func testInvalidConfidenceRawValueFailsClosedOnDecode() {
        let data = Data(#""notAConfidence""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3AnnotationAndLabelPlanningConfidence.self, from: data)
        )
    }

    func testInvalidStateRawValueFailsClosedOnDecode() {
        let data = Data(#""publicationReady""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3AnnotationAndLabelPlanningState.self, from: data)
        )
    }

    func testInvalidCategoryRawValueFailsClosedOnDecode() {
        let data = Data(#""overallCoherence""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.self,
                from: data
            )
        )
    }

    func testInvalidPlacementStatusRawValueFailsClosedOnDecode() {
        let data = Data(#""rendered""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3AnnotationAndLabelPlanningLabelPlacementStatus.self,
                from: data
            )
        )
    }

    func testMismatchedPassIdentityIsRejectedAsOwnershipViolation() {
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: makeContext(planningPassID: "planning-pass-owned")
        )
        let foreign = makeDecision(context: makeContext(planningPassID: "planning-pass-foreign"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - Boundary — no planning behaviour types in framework

    func testFrameworkDoesNotIntroduceStrategyPrimarySecondaryOrAssemblyTypes() {
        // Representation-framework boundary: these type names must not exist yet.
        // Confirmed by compile-time absence of Strategy / Primary / Secondary / Assembly
        // symbols in this milestone; this test documents the intentional boundary.
        let frameworkTypeNames: Set<String> = [
            String(describing: GenerationEngine3AnnotationAndLabelPlanning.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningDecision.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningDecisionContext.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningConfidence.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningState.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement.self),
            String(describing: GenerationEngine3AnnotationAndLabelPlanningGroupKind.self),
        ]

        for name in frameworkTypeNames {
            XCTAssertFalse(name.contains("Strategist"))
            XCTAssertFalse(name.contains("Strategy"))
            XCTAssertFalse(name.contains("Assembler"))
            XCTAssertFalse(name.contains("Assembly"))
            XCTAssertFalse(name.contains("Publication"))
            XCTAssertFalse(name.contains("Export"))
        }

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .labelPlanning)
        XCTAssertNotEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .publication)
    }
}
