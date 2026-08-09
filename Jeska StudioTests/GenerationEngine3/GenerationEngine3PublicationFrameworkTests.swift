//
//  GenerationEngine3PublicationFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Publication Representation Framework.
//  No Publication algorithms, Strategy, Primary, Secondary, Assembly, Export,
//  rendering, or CAM mutation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PublicationFrameworkTests: XCTestCase {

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
        planningPassID: String = "planning-pass-1",
        publicationPassID: String = "publication-pass-1"
    ) -> GenerationEngine3PublicationDecisionContext {
        GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(validationPassID),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity(publicationPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3PublicationDecisionCategory = .publicationEligibility,
        confidence: GenerationEngine3PublicationConfidence = .strong,
        context: GenerationEngine3PublicationDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "publish-eligibility",
        sourceAnnotationAndLabelPlanningDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier? = nil,
        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier? = nil
    ) -> GenerationEngine3PublicationDecision {
        GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourceAnnotationAndLabelPlanningDecisionIdentifier,
            sourceQualityValidationDecisionIdentifier: sourceQualityValidationDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Publication creation

    func testPublicationCreationEmpty() {
        let context = makeContext()
        let publication = GenerationEngine3Publication(
            context: context,
            publicationConfidence: .moderate,
            publicationState: .incomplete
        )

        XCTAssertTrue(publication.isEmpty)
        XCTAssertEqual(publication.decisionCount, 0)
        XCTAssertEqual(publication.context, context)
        XCTAssertEqual(publication.publicationConfidence, .moderate)
        XCTAssertEqual(publication.publicationState, .incomplete)
        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)
    }

    func testPublicationCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationEligibility,
            confidence: .strong,
            descriptor: "publish-eligibility"
        )
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-2"),
            category: .publicationStructure,
            confidence: .moderate,
            descriptor: "publish-structure"
        )

        let publication = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )

        XCTAssertEqual(publication.decisionCount, 2)
        XCTAssertEqual(
            publication.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(publication.publicationConfidence, .strong)
        XCTAssertEqual(publication.publicationState, .publicationReady)
        XCTAssertFalse(publication.isEmpty)
        XCTAssertEqual(publication.groupCount, 2)
        XCTAssertEqual(
            publication.kinds,
            [.publicationEligibility, .publicationStructure]
        )
    }

    func testPublicationRejectsMismatchedCollectionContext() {
        let publicationContext = makeContext(publicationPassID: "publication-pass-1")
        let foreignCollection = GenerationEngine3PublicationDecisionCollection(
            context: makeContext(publicationPassID: "publication-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3Publication(
                context: publicationContext,
                decisions: foreignCollection,
                publicationConfidence: .weak,
                publicationState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    func testPublicationKeepsFlatCollectionWhenConfidencePresent() throws {
        let context = makeContext()
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationCompleteness,
            confidence: .strong,
            descriptor: "publish-completeness-a"
        )
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-marker"
        )

        let publication = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .moderate,
            publicationState: .coherent
        )

        XCTAssertTrue(publication.groups.isEmpty)
        XCTAssertEqual(publication.decisionCount, 2)
        XCTAssertEqual(publication.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
    }

    // MARK: - Decision / catalogue / identity

    func testPublicationDecisionCreation() {
        let context = makeContext()
        let sourcePlanning = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-decision-1")
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier("validation-decision-1")
        let decision = makeDecision(
            category: .publicationComponentIntegrity,
            context: context,
            ordinal: 3,
            descriptor: "publish-component-integrity",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning,
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3PublicationDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .publicationComponentIntegrity)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "publish-component-integrity")
        XCTAssertEqual(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(decision.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertEqual(
            GenerationEngine3PublicationDecision.owningDomain,
            .publication
        )
    }

    func testPublicationDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3PublicationDecisionCategory] = [
            .publicationEligibility,
            .publicationCompleteness,
            .publicationStructure,
            .publicationConsistency,
            .publicationProjectionReadiness,
            .publicationComponentIntegrity,
            .publicationRepresentationIntegrity,
            .publicationOrdering,
            .publicationPriority,
            .publicationReadiness,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3PublicationDecisionCategory.allCases, expected)
        XCTAssertEqual(
            Set(GenerationEngine3PublicationDecisionCategory.allCases.map(\.rawValue)).count,
            GenerationEngine3PublicationDecisionCategory.allCases.count
        )
    }

    func testPublicationConfidenceCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PublicationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
    }

    func testPublicationStateCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PublicationState.allCases,
            [.incomplete, .coherent, .publicationReady, .invalidated]
        )
        XCTAssertEqual(
            GenerationEngine3PublicationState.publicationReady.rawValue,
            "publicationReady"
        )
    }

    func testPublicationDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3PublicationDecisionIdentifier("decision-a"),
            GenerationEngine3PublicationDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3PublicationDecisionIdentifier("decision-a"),
            GenerationEngine3PublicationDecisionIdentifier("decision-b")
        )
    }

    func testPublicationPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3PublicationPassIdentity("pass-a"),
            GenerationEngine3PublicationPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3PublicationPassIdentity("pass-a"),
            GenerationEngine3PublicationPassIdentity("pass-b")
        )
    }

    func testPublicationDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3PublicationDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-cam")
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
            context.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam")
            )
        )
        XCTAssertTrue(
            context.belongs(
                to: GenerationEngine3PublicationPassIdentity("publication-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3PublicationDecisionContext.owningDomain,
            .publication
        )
    }

    func testPublicationDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PublicationDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam"),
                planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-cam"),
                publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3PublicationDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3PublicationDecisionCollection.owningDomain,
            .publication
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3PublicationDecisionCollection(context: makeContext())
        let sourcePlanning = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
            "planning-decision-region-a"
        )
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier(
            "validation-decision-region-a"
        )

        let first = try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationConsistency,
            confidence: .strong,
            descriptor: "publish-consistency",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning,
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )
        let second = try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-2"),
            category: .publicationProjectionReadiness,
            confidence: .moderate,
            descriptor: "publish-projection-readiness"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourceAnnotationAndLabelPlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(first.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertNil(second.sourceAnnotationAndLabelPlanningDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .publicationProjectionReadiness), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: makeContext(publicationPassID: "publication-pass-1")
        )
        let foreign = makeDecision(context: makeContext(publicationPassID: "publication-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3PublicationDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-dup"),
            category: .publicationOrdering,
            confidence: .weak,
            descriptor: "ordering-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3PublicationDecisionIdentifier("decision-dup"),
                category: .publicationPriority,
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

    func testPublicationDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3PublicationDecisionIdentifier("decision-a"),
                GenerationEngine3PublicationDecisionIdentifier("decision-b"),
                GenerationEngine3PublicationDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3PublicationDecisionCollection(
            context: context,
            decisions: [
                makeDecision(id: "decision-2", context: context, ordinal: 5),
                makeDecision(id: "decision-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(collection.ordered.map(\.ordinal), [1, 5])
    }

    // MARK: - Codable round-tripping

    func testPublicationDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .publicationRepresentationIntegrity,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "publish-representation-integrity-a",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-rt"),
            sourceQualityValidationDecisionIdentifier:
                GenerationEngine3QualityValidationDecisionIdentifier("validation-rt")
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPublicationDecisionContextCodableRoundTrip() throws {
        let original = makeContext(publicationPassID: "publication-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPublicationDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PublicationDecisionIdentifier("decision-rt")),
            GenerationEngine3PublicationDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3PublicationPassIdentity("publication-pass-rt")),
            GenerationEngine3PublicationPassIdentity("publication-pass-rt")
        )
    }

    func testPublicationCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3PublicationDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3PublicationConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3PublicationState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testPublicationDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3PublicationDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationEligibility,
            confidence: .moderate,
            descriptor: "publish-eligibility"
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPublicationCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationCompleteness,
            confidence: .strong,
            descriptor: "publish-completeness"
        )
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-2"),
            category: .publicationConsistency,
            confidence: .moderate,
            descriptor: "publish-consistency"
        )

        let original = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testPublicationGroupCodableRoundTrip() throws {
        let decision = makeDecision(category: .publicationProjectionReadiness)
        let group = try GenerationEngine3PublicationDecisionGroup(
            kind: .publicationProjectionReadiness,
            decisions: [decision]
        )
        XCTAssertEqual(try roundTrip(group), group)
    }

    func testPublicationDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(id: "decision-enc", ordinal: 4, descriptor: "token-enc")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)
        XCTAssertEqual(first, second)
    }

    // MARK: - Equality / hashing

    func testPublicationDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-eq")
        let right = makeDecision(id: "decision-eq")
        let different = makeDecision(id: "decision-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    func testPublicationEqualityAndHashing() throws {
        let context = makeContext()
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationEligibility,
            confidence: .strong,
            descriptor: "eligibility"
        )

        let left = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )
        let right = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .publicationReady
        )

        XCTAssertEqual(left, right)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    // MARK: - Provenance / lineage

    func testPublicationDecisionContextFromPlanningContextPreservesLineage() {
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-lineage"),
            runIdentity: GenerationEngine3RunIdentity("run-lineage"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-lineage"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-lineage"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
        )
        let publicationPass = GenerationEngine3PublicationPassIdentity("publication-pass-lineage")
        let context = GenerationEngine3PublicationDecisionContext(
            planningContext: planningContext,
            publicationPassIdentity: publicationPass
        )

        XCTAssertEqual(context.artworkIdentity, planningContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, planningContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, planningContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, planningContext.configurationIdentity)
        XCTAssertEqual(context.authoringPassIdentity, planningContext.authoringPassIdentity)
        XCTAssertEqual(context.constructionPassIdentity, planningContext.constructionPassIdentity)
        XCTAssertEqual(context.refinementPassIdentity, planningContext.refinementPassIdentity)
        XCTAssertEqual(context.evaluationPassIdentity, planningContext.evaluationPassIdentity)
        XCTAssertEqual(context.validationPassIdentity, planningContext.validationPassIdentity)
        XCTAssertEqual(context.planningPassIdentity, planningContext.planningPassIdentity)
        XCTAssertEqual(context.publicationPassIdentity, publicationPass)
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
        XCTAssertTrue(
            context.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
            )
        )
    }

    func testPublicationPreservesCompletedGenerationLineage() throws {
        let context = makeContext(
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            validationPassID: "validation-pass-lineage",
            planningPassID: "planning-pass-lineage",
            publicationPassID: "publication-pass-lineage"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        let sourcePlanning = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.primary.0")
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier("validation.primary.0")
        try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationReadiness,
            confidence: .strong,
            descriptor: "publish-readiness-a",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning,
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        let publication = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .strong,
            publicationState: .coherent
        )

        XCTAssertTrue(
            publication.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
            )
        )
        XCTAssertTrue(
            publication.belongs(
                to: GenerationEngine3PublicationPassIdentity("publication-pass-lineage")
            )
        )
        XCTAssertEqual(
            publication.orderedDecisions.first?.sourceAnnotationAndLabelPlanningDecisionIdentifier,
            sourcePlanning
        )
        XCTAssertEqual(
            publication.orderedDecisions.first?.sourceQualityValidationDecisionIdentifier,
            sourceValidation
        )
    }

    // MARK: - Grouping

    func testPublicationGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PublicationGroupKind.publicationDomainGroups,
            [
                .publicationEligibility,
                .publicationCompleteness,
                .publicationStructure,
                .publicationConsistency,
                .publicationProjectionReadiness,
                .publicationComponentIntegrity,
                .publicationRepresentationIntegrity,
            ]
        )
    }

    func testPublicationDecisionGroupRejectsMismatchedCategory() {
        let decision = makeDecision(category: .publicationCompleteness)

        XCTAssertThrowsError(
            try GenerationEngine3PublicationDecisionGroup(
                kind: .publicationEligibility,
                decisions: [decision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Diagnostics (shared conventions)

    func testPublicationDiagnosticsUseSharedInfrastructureWithOwnedDomain() {
        let record = GenerationEngine3DiagnosticRecord(
            domain: .publication,
            runIdentity: GenerationEngine3RunIdentity("run-diagnostics"),
            detail: "publication-framework-diagnostic",
            category: .contract
        )

        XCTAssertEqual(record.domain, .publication)
        XCTAssertEqual(record.category, .contract)
        XCTAssertEqual(record.detail, "publication-framework-diagnostic")
    }

    // MARK: - Ownership / readiness boundaries

    func testFrameworkTypesDeclarePublicationOwnershipOnly() {
        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationDecision.owningDomain, .publication)
        XCTAssertEqual(
            GenerationEngine3PublicationDecisionCollection.owningDomain,
            .publication
        )
        XCTAssertEqual(
            GenerationEngine3PublicationDecisionContext.owningDomain,
            .publication
        )
        XCTAssertNotEqual(
            GenerationEngine3Publication.owningDomain,
            .qualityValidation
        )
        XCTAssertNotEqual(
            GenerationEngine3Publication.owningDomain,
            .labelPlanning
        )
        XCTAssertNotEqual(
            GenerationEngine3Publication.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertNotEqual(
            GenerationEngine3Publication.owningDomain,
            .geometryRefinement
        )
    }

    func testPublicationConfidenceRemainsDistinctFromUpstreamConfidenceTypes() {
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationConfidence.self),
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationConfidence.self),
            ObjectIdentifier(GenerationEngine3QualityValidationConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationConfidence.self),
            ObjectIdentifier(GenerationEngine3PaintabilityEvaluationConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationConfidence.self),
            ObjectIdentifier(GenerationEngine3GeometryRefinementConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationConfidence.self),
            ObjectIdentifier(GenerationEngine3RegionConstructionConfidence.self)
        )
    }

    func testPublicationReadyMeansExportEligibilityNotCommercialPublication() {
        XCTAssertEqual(
            GenerationEngine3PublicationState.publicationReady.rawValue,
            "publicationReady"
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("published")
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("exportReady")
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("planningReady")
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("validationReady")
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("storeReady")
        )
    }

    func testFrameworkDoesNotExecuteStateTransitions() {
        let context = makeContext()
        let publication = GenerationEngine3Publication(
            context: context,
            publicationConfidence: .weak,
            publicationState: .incomplete
        )

        XCTAssertEqual(publication.publicationState, .incomplete)
        XCTAssertEqual(
            GenerationEngine3PublicationState.allCases,
            [.incomplete, .coherent, .publicationReady, .invalidated]
        )
        // Passive representation only — no transition API on the product.
        XCTAssertEqual(publication.publicationState, .incomplete)
    }

    func testIncompleteAndInvalidatedAreDistinctFromPublicationReady() {
        XCTAssertNotEqual(
            GenerationEngine3PublicationState.incomplete,
            .publicationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3PublicationState.invalidated,
            .publicationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3PublicationState.coherent,
            .publicationReady
        )
    }

    func testDecisionCategoriesAreDistinctFromUpstreamDomainVocabularies() {
        // Domain-specific category vocabularies must remain disjoint.
        // Shared Engine 3 convention: each domain may own a `confidence` case;
        // that shared name is excluded from cross-domain uniqueness checks.
        let publicationSpecificCategories = Set(
            GenerationEngine3PublicationDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )
        let qualitySpecificCategories = Set(
            GenerationEngine3QualityValidationDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )
        let annotationSpecificCategories = Set(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )
        let geometrySpecificCategories = Set(
            GenerationEngine3GeometryRefinementDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )
        let paintabilitySpecificCategories = Set(
            GenerationEngine3PaintabilityEvaluationDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )

        XCTAssertTrue(publicationSpecificCategories.isDisjoint(with: qualitySpecificCategories))
        XCTAssertTrue(publicationSpecificCategories.isDisjoint(with: annotationSpecificCategories))
        XCTAssertTrue(publicationSpecificCategories.isDisjoint(with: geometrySpecificCategories))
        XCTAssertTrue(publicationSpecificCategories.isDisjoint(with: paintabilitySpecificCategories))
        XCTAssertFalse(publicationSpecificCategories.contains("overallCoherence"))
        XCTAssertFalse(publicationSpecificCategories.contains("validationReadiness"))
        XCTAssertFalse(publicationSpecificCategories.contains("planningReadiness"))
        XCTAssertFalse(publicationSpecificCategories.contains("labelPlacement"))
        XCTAssertTrue(publicationSpecificCategories.contains("publicationEligibility"))
        XCTAssertTrue(publicationSpecificCategories.contains("publicationReadiness"))
        XCTAssertTrue(
            GenerationEngine3PublicationDecisionCategory.allCases
                .map(\.rawValue)
                .contains("confidence")
        )
    }

    // MARK: - Invalid representation / Codable fail-closed

    func testInvalidConfidenceRawValueFailsClosedOnDecode() {
        let data = Data(#""notAConfidence""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3PublicationConfidence.self, from: data)
        )
    }

    func testInvalidStateRawValueFailsClosedOnDecode() {
        let data = Data(#""planningReady""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(GenerationEngine3PublicationState.self, from: data)
        )
    }

    func testInvalidCategoryRawValueFailsClosedOnDecode() {
        let data = Data(#""overallCoherence""#.utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                GenerationEngine3PublicationDecisionCategory.self,
                from: data
            )
        )
    }

    func testMismatchedPassIdentityIsRejectedAsOwnershipViolation() {
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: makeContext(publicationPassID: "publication-pass-owned")
        )
        let foreign = makeDecision(context: makeContext(publicationPassID: "publication-pass-foreign"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    // MARK: - Boundary — no publication behaviour types in framework

    func testFrameworkDoesNotIntroduceStrategyPrimarySecondaryOrAssemblyTypes() {
        // Representation-framework boundary: these behaviour type names must not exist yet.
        // Confirmed by compile-time absence of Strategy / Primary / Secondary / Assembly
        // symbols in this milestone; this test documents the intentional boundary.
        let frameworkTypeNames: Set<String> = [
            String(describing: GenerationEngine3Publication.self),
            String(describing: GenerationEngine3PublicationDecision.self),
            String(describing: GenerationEngine3PublicationDecisionCollection.self),
            String(describing: GenerationEngine3PublicationDecisionContext.self),
            String(describing: GenerationEngine3PublicationDecisionCategory.self),
            String(describing: GenerationEngine3PublicationConfidence.self),
            String(describing: GenerationEngine3PublicationState.self),
            String(describing: GenerationEngine3PublicationGroupKind.self),
            String(describing: GenerationEngine3PublicationDecisionGroup.self),
            String(describing: GenerationEngine3PublicationDecisionIdentifier.self),
            String(describing: GenerationEngine3PublicationPassIdentity.self),
        ]

        for name in frameworkTypeNames {
            XCTAssertFalse(name.contains("Strategist"))
            XCTAssertFalse(name.contains("Strategy"))
            XCTAssertFalse(name.contains("Assembler"))
            XCTAssertFalse(name.contains("Assembly"))
            XCTAssertFalse(name.contains("Export"))
            XCTAssertFalse(name.contains("Render"))
        }

        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)
        XCTAssertNotEqual(GenerationEngine3Publication.owningDomain, .labelPlanning)
        XCTAssertNotEqual(GenerationEngine3Publication.owningDomain, .qualityValidation)
    }

    func testFrameworkDoesNotClaimExportOrCAMMutationOwnership() {
        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)
        XCTAssertEqual(
            GenerationEngine3PublicationState.publicationReady.rawValue,
            "publicationReady"
        )
        XCTAssertNotEqual(
            GenerationEngine3PublicationState.publicationReady.rawValue,
            "publicationReadiness"
        )
        XCTAssertFalse(
            GenerationEngine3PublicationState.allCases
                .map(\.rawValue)
                .contains("published")
        )
    }
}
