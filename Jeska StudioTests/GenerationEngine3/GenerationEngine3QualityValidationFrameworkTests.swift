//
//  GenerationEngine3QualityValidationFrameworkTests.swift
//  Jeska StudioTests
//
//  Unit tests for the Generation Engine 3 Quality Validation Representation Framework.
//  No Quality Validation algorithms, paintability evaluation, annotation planning,
//  publication readiness, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3QualityValidationFrameworkTests: XCTestCase {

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
        validationPassID: String = "validation-pass-1"
    ) -> GenerationEngine3QualityValidationDecisionContext {
        GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
            runIdentity: GenerationEngine3RunIdentity(runID),
            sourceIdentity: GenerationEngine3SourceIdentity(sourceID),
            configurationIdentity: GenerationEngine3ConfigurationIdentity(configID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(validationPassID)
        )
    }

    private func makeDecision(
        id: String = "decision-1",
        category: GenerationEngine3QualityValidationDecisionCategory = .overallCoherence,
        confidence: GenerationEngine3QualityValidationConfidence = .strong,
        context: GenerationEngine3QualityValidationDecisionContext? = nil,
        ordinal: UInt64 = 0,
        descriptor: String = "validate-overall-coherence",
        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier? = nil
    ) -> GenerationEngine3QualityValidationDecision {
        GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(id),
            category: category,
            confidence: confidence,
            context: context ?? makeContext(),
            ordinal: ordinal,
            descriptor: descriptor,
            sourcePaintabilityEvaluationDecisionIdentifier: sourcePaintabilityEvaluationDecisionIdentifier
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Quality Validation creation

    func testQualityValidationCreationEmpty() {
        let context = makeContext()
        let validation = GenerationEngine3QualityValidation(
            context: context,
            validationConfidence: .moderate,
            validationState: .incomplete
        )

        XCTAssertTrue(validation.isEmpty)
        XCTAssertEqual(validation.decisionCount, 0)
        XCTAssertEqual(validation.context, context)
        XCTAssertEqual(validation.validationConfidence, .moderate)
        XCTAssertEqual(validation.validationState, .incomplete)
        XCTAssertEqual(GenerationEngine3QualityValidation.owningDomain, .qualityValidation)
    }

    func testQualityValidationCreationWithDecisions() throws {
        let context = makeContext()
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "validate-coherence"
        )
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-2"),
            category: .regionCompleteness,
            confidence: .moderate,
            descriptor: "validate-region-completeness"
        )

        let validation = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .strong,
            validationState: .validationReady
        )

        XCTAssertEqual(validation.decisionCount, 2)
        XCTAssertEqual(
            validation.orderedDecisions.map(\.identifier),
            collection.ordered.map(\.identifier)
        )
        XCTAssertEqual(validation.validationConfidence, .strong)
        XCTAssertEqual(validation.validationState, .validationReady)
        XCTAssertFalse(validation.isEmpty)
        XCTAssertEqual(validation.groupCount, 2)
        XCTAssertEqual(
            validation.kinds,
            [.overallCoherence, .regionCompleteness]
        )
    }

    func testQualityValidationRejectsMismatchedCollectionContext() {
        let validationContext = makeContext(validationPassID: "validation-pass-1")
        let foreignCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: makeContext(validationPassID: "validation-pass-2")
        )

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidation(
                context: validationContext,
                decisions: foreignCollection,
                validationConfidence: .weak,
                validationState: .incomplete
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
    }

    func testQualityValidationKeepsFlatCollectionWhenConfidencePresent() throws {
        let context = makeContext()
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "validate-coherence-a"
        )
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-2"),
            category: .confidence,
            confidence: .weak,
            descriptor: "confidence-marker"
        )

        let validation = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .moderate,
            validationState: .coherent
        )

        XCTAssertTrue(validation.groups.isEmpty)
        XCTAssertEqual(validation.decisionCount, 2)
        XCTAssertEqual(validation.orderedDecisions.map(\.identifier), collection.ordered.map(\.identifier))
    }

    // MARK: - Decision / catalogue / identity

    func testQualityValidationDecisionCreation() {
        let context = makeContext()
        let sourceEvaluation = GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation-decision-1")
        let decision = makeDecision(
            context: context,
            ordinal: 3,
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )

        XCTAssertEqual(
            decision.identifier,
            GenerationEngine3QualityValidationDecisionIdentifier("decision-1")
        )
        XCTAssertEqual(decision.category, .overallCoherence)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertEqual(decision.descriptor, "validate-overall-coherence")
        XCTAssertEqual(decision.sourcePaintabilityEvaluationDecisionIdentifier, sourceEvaluation)
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecision.owningDomain,
            .qualityValidation
        )
    }

    func testQualityValidationDecisionCategoryCatalogueMatchesArchitecture() {
        let expected: [GenerationEngine3QualityValidationDecisionCategory] = [
            .overallCoherence,
            .structuralConsistency,
            .regionCompleteness,
            .geometryConsistency,
            .paintabilityResultIntegrity,
            .artworkCompleteness,
            .internalConsistency,
            .generationIntegrity,
            .colourPaletteConsistency,
            .validationReadiness,
            .confidence,
        ]

        XCTAssertEqual(GenerationEngine3QualityValidationDecisionCategory.allCases, expected)
    }

    func testQualityValidationConfidenceCatalogue() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
    }

    func testQualityValidationStateCatalogue() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationState.allCases,
            [.incomplete, .coherent, .validationReady, .invalidated]
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationState.validationReady.rawValue,
            "validationReady"
        )
    }

    func testQualityValidationDecisionIdentifierEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionIdentifier("decision-a"),
            GenerationEngine3QualityValidationDecisionIdentifier("decision-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidationDecisionIdentifier("decision-a"),
            GenerationEngine3QualityValidationDecisionIdentifier("decision-b")
        )
    }

    func testQualityValidationPassIdentityEqualityAndInequality() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationPassIdentity("pass-a"),
            GenerationEngine3QualityValidationPassIdentity("pass-a")
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidationPassIdentity("pass-a"),
            GenerationEngine3QualityValidationPassIdentity("pass-b")
        )
    }

    func testQualityValidationDecisionContextFromCoreArtworkIdentity() throws {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-cam")
        )

        let context = try GenerationEngine3QualityValidationDecisionContext(
            coreIdentity: core,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam")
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
            context.belongs(
                to: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam")
            )
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionContext.owningDomain,
            .qualityValidation
        )
    }

    func testQualityValidationDecisionContextFromCoreArtworkIdentityRequiresSource() {
        let core = GenerationEngine3CoreArtworkIdentity(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-cam"),
            runIdentity: GenerationEngine3RunIdentity("run-cam"),
            enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-cam")
        )

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationDecisionContext(
                coreIdentity: core,
                configurationIdentity: GenerationEngine3ConfigurationIdentity("config-cam"),
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-cam"),
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-cam"),
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-cam"),
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-cam"),
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-cam")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .missingRequiredFacet)
        }
    }

    // MARK: - Collection behaviour

    func testEmptyCollectionCreation() {
        let context = makeContext()
        let collection = GenerationEngine3QualityValidationDecisionCollection(context: context)

        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(collection.count, 0)
        XCTAssertEqual(collection.context, context)
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionCollection.owningDomain,
            .qualityValidation
        )
    }

    func testCollectionRecordCreatesDecision() throws {
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: makeContext())
        let sourceEvaluation = GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
            "evaluation-decision-region-a"
        )

        let first = try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .paintabilityResultIntegrity,
            confidence: .strong,
            descriptor: "validate-paintability-integrity",
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )
        let second = try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-2"),
            category: .generationIntegrity,
            confidence: .moderate,
            descriptor: "validate-generation-integrity"
        )

        XCTAssertEqual(collection.count, 2)
        XCTAssertEqual(first.ordinal, 0)
        XCTAssertEqual(second.ordinal, 1)
        XCTAssertEqual(first.sourcePaintabilityEvaluationDecisionIdentifier, sourceEvaluation)
        XCTAssertNil(second.sourcePaintabilityEvaluationDecisionIdentifier)
        XCTAssertEqual(collection.decision(for: first.identifier), first)
        XCTAssertTrue(collection.contains(identifier: second.identifier))
        XCTAssertEqual(collection.decisions(in: .generationIntegrity), [second])
    }

    func testCollectionRejectsMismatchedContext() {
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: makeContext(validationPassID: "validation-pass-1")
        )
        let foreign = makeDecision(context: makeContext(validationPassID: "validation-pass-2"))

        XCTAssertThrowsError(try collection.append(foreign)) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .ownershipViolation)
        }
        XCTAssertTrue(collection.isEmpty)
    }

    func testCollectionRejectsDuplicateIdentifier() throws {
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: makeContext())
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-dup"),
            category: .structuralConsistency,
            confidence: .weak,
            descriptor: "structural-a"
        )

        XCTAssertThrowsError(
            try collection.record(
                identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-dup"),
                category: .internalConsistency,
                confidence: .strong,
                descriptor: "internal-a"
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
        XCTAssertEqual(collection.count, 1)
    }

    // MARK: - Deterministic ordering

    func testQualityValidationDecisionComparableOrdersByOrdinalThenIdentifier() {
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
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)

        try collection.append(makeDecision(id: "decision-c", context: context, ordinal: 2))
        try collection.append(makeDecision(id: "decision-a", context: context, ordinal: 0))
        try collection.append(makeDecision(id: "decision-b", context: context, ordinal: 1))

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3QualityValidationDecisionIdentifier("decision-a"),
                GenerationEngine3QualityValidationDecisionIdentifier("decision-b"),
                GenerationEngine3QualityValidationDecisionIdentifier("decision-c"),
            ]
        )
    }

    func testCollectionInitFromDecisionsOrdersDeterministically() throws {
        let context = makeContext()
        let collection = try GenerationEngine3QualityValidationDecisionCollection(
            context: context,
            decisions: [
                makeDecision(id: "decision-2", context: context, ordinal: 5),
                makeDecision(id: "decision-1", context: context, ordinal: 1),
            ]
        )

        XCTAssertEqual(collection.ordered.map(\.ordinal), [1, 5])
    }

    // MARK: - Codable round-tripping

    func testQualityValidationDecisionCodableRoundTrip() throws {
        let original = makeDecision(
            id: "decision-rt",
            category: .geometryConsistency,
            confidence: .ambiguous,
            ordinal: 9,
            descriptor: "validate-geometry-consistency-a",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation-rt"
            )
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testQualityValidationDecisionContextCodableRoundTrip() throws {
        let original = makeContext(validationPassID: "validation-pass-rt")
        XCTAssertEqual(try roundTrip(original), original)
    }

    func testQualityValidationDecisionIdentifierCodableRoundTrip() throws {
        XCTAssertEqual(
            try roundTrip(GenerationEngine3QualityValidationDecisionIdentifier("decision-rt")),
            GenerationEngine3QualityValidationDecisionIdentifier("decision-rt")
        )
        XCTAssertEqual(
            try roundTrip(GenerationEngine3QualityValidationPassIdentity("validation-pass-rt")),
            GenerationEngine3QualityValidationPassIdentity("validation-pass-rt")
        )
    }

    func testQualityValidationCategoryConfidenceAndStateCodableRoundTrip() throws {
        for category in GenerationEngine3QualityValidationDecisionCategory.allCases {
            XCTAssertEqual(try roundTrip(category), category)
        }
        for confidence in GenerationEngine3QualityValidationConfidence.allCases {
            XCTAssertEqual(try roundTrip(confidence), confidence)
        }
        for state in GenerationEngine3QualityValidationState.allCases {
            XCTAssertEqual(try roundTrip(state), state)
        }
    }

    func testQualityValidationDecisionCollectionCodableRoundTrip() throws {
        var original = GenerationEngine3QualityValidationDecisionCollection(context: makeContext())
        try original.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .artworkCompleteness,
            confidence: .moderate,
            descriptor: "validate-artwork-completeness"
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testQualityValidationCodableRoundTrip() throws {
        let context = makeContext()
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .structuralConsistency,
            confidence: .strong,
            descriptor: "validate-structural-consistency"
        )
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-2"),
            category: .colourPaletteConsistency,
            confidence: .moderate,
            descriptor: "validate-palette-consistency"
        )

        let original = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .strong,
            validationState: .validationReady
        )

        XCTAssertEqual(try roundTrip(original), original)
    }

    func testQualityValidationDecisionEncodingIsDeterministic() throws {
        let decision = makeDecision(id: "decision-enc", ordinal: 4, descriptor: "token-enc")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let first = try encoder.encode(decision)
        let second = try encoder.encode(decision)
        XCTAssertEqual(first, second)
    }

    // MARK: - Equality / hashing

    func testQualityValidationDecisionEqualityAndHashing() {
        let left = makeDecision(id: "decision-eq")
        let right = makeDecision(id: "decision-eq")
        let different = makeDecision(id: "decision-other")

        XCTAssertEqual(left, right)
        XCTAssertNotEqual(left, different)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    func testQualityValidationEqualityAndHashing() throws {
        let context = makeContext()
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "coherence"
        )

        let left = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .strong,
            validationState: .validationReady
        )
        let right = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .strong,
            validationState: .validationReady
        )

        XCTAssertEqual(left, right)
        XCTAssertEqual(left.hashValue, right.hashValue)
    }

    // MARK: - Provenance / lineage

    func testQualityValidationDecisionContextFromEvaluationContextPreservesLineage() {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-lineage"),
            runIdentity: GenerationEngine3RunIdentity("run-lineage"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-lineage"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-lineage"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
        )
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
        let context = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: authoringPass,
            validationPassIdentity: validationPass
        )

        XCTAssertEqual(context.artworkIdentity, evaluationContext.artworkIdentity)
        XCTAssertEqual(context.runIdentity, evaluationContext.runIdentity)
        XCTAssertEqual(context.sourceIdentity, evaluationContext.sourceIdentity)
        XCTAssertEqual(context.configurationIdentity, evaluationContext.configurationIdentity)
        XCTAssertEqual(context.authoringPassIdentity, authoringPass)
        XCTAssertEqual(context.constructionPassIdentity, evaluationContext.constructionPassIdentity)
        XCTAssertEqual(context.refinementPassIdentity, evaluationContext.refinementPassIdentity)
        XCTAssertEqual(context.evaluationPassIdentity, evaluationContext.evaluationPassIdentity)
        XCTAssertEqual(context.validationPassIdentity, validationPass)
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
    }

    func testQualityValidationPreservesCompletedGenerationLineage() throws {
        let context = makeContext(
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            validationPassID: "validation-pass-lineage"
        )
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        let sourceEvaluation = GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.primary.0")
        try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .paintabilityResultIntegrity,
            confidence: .strong,
            descriptor: "validate-paintability-integrity-a",
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )

        let validation = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .strong,
            validationState: .validationReady
        )

        XCTAssertTrue(
            validation.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
            )
        )
        XCTAssertTrue(
            validation.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            )
        )
        XCTAssertTrue(
            validation.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            )
        )
        XCTAssertTrue(
            validation.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            )
        )
        XCTAssertTrue(
            validation.belongs(
                to: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
            )
        )
        XCTAssertEqual(
            validation.orderedDecisions.first?.sourcePaintabilityEvaluationDecisionIdentifier,
            sourceEvaluation
        )
    }

    // MARK: - Grouping

    func testQualityValidationGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationGroupKind.qualityValidationDomainGroups,
            [
                .overallCoherence,
                .structuralConsistency,
                .regionCompleteness,
                .geometryConsistency,
                .paintabilityResultIntegrity,
                .artworkCompleteness,
                .internalConsistency,
                .generationIntegrity,
                .colourPaletteConsistency,
            ]
        )
    }

    func testQualityValidationDecisionGroupRejectsMismatchedCategory() {
        let decision = makeDecision(category: .regionCompleteness)

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationDecisionGroup(
                kind: .overallCoherence,
                decisions: [decision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Diagnostics (shared conventions)

    func testQualityValidationDiagnosticsUseSharedInfrastructureWithOwnedDomain() {
        let record = GenerationEngine3DiagnosticRecord(
            domain: .qualityValidation,
            runIdentity: GenerationEngine3RunIdentity("run-diagnostics"),
            detail: "quality-validation-framework-diagnostic",
            category: .contract
        )

        XCTAssertEqual(record.domain, .qualityValidation)
        XCTAssertEqual(record.category, .contract)
        XCTAssertEqual(record.detail, "quality-validation-framework-diagnostic")
    }

    // MARK: - Ownership / readiness boundaries

    func testFrameworkTypesDeclareQualityValidationOwnershipOnly() {
        XCTAssertEqual(GenerationEngine3QualityValidation.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationDecision.owningDomain, .qualityValidation)
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionCollection.owningDomain,
            .qualityValidation
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionContext.owningDomain,
            .qualityValidation
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidation.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidation.owningDomain,
            .geometryRefinement
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidation.owningDomain,
            .labelPlanning
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidation.owningDomain,
            .publication
        )
    }

    func testQualityValidationConfidenceRemainsDistinctFromUpstreamConfidenceTypes() {
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3QualityValidationConfidence.self),
            ObjectIdentifier(GenerationEngine3PaintabilityEvaluationConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3QualityValidationConfidence.self),
            ObjectIdentifier(GenerationEngine3GeometryRefinementConfidence.self)
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3QualityValidationConfidence.self),
            ObjectIdentifier(GenerationEngine3RegionConstructionConfidence.self)
        )
    }

    func testValidationReadyMeansAnnotationReadinessNotPublicationReadiness() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationState.validationReady.rawValue,
            "validationReady"
        )
        XCTAssertFalse(
            GenerationEngine3QualityValidationState.allCases
                .map(\.rawValue)
                .contains("published")
        )
        XCTAssertFalse(
            GenerationEngine3QualityValidationState.allCases
                .map(\.rawValue)
                .contains("publicationReady")
        )
        XCTAssertFalse(
            GenerationEngine3QualityValidationState.allCases
                .map(\.rawValue)
                .contains("exportReady")
        )
        XCTAssertFalse(
            GenerationEngine3QualityValidationState.allCases
                .map(\.rawValue)
                .contains("annotated")
        )
    }

    func testIncompleteAndInvalidatedAreDistinctFromValidationReady() {
        XCTAssertNotEqual(
            GenerationEngine3QualityValidationState.incomplete,
            .validationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidationState.invalidated,
            .validationReady
        )
        XCTAssertNotEqual(
            GenerationEngine3QualityValidationState.coherent,
            .validationReady
        )
    }

    func testDecisionCategoriesDoNotCopyPaintabilityVocabulary() {
        let qualityCategories = Set(GenerationEngine3QualityValidationDecisionCategory.allCases.map(\.rawValue))
        let paintabilitySpecificCategories = Set(
            GenerationEngine3PaintabilityEvaluationDecisionCategory.allCases
                .map(\.rawValue)
                .filter { $0 != "confidence" }
        )

        // Shared Engine 3 marker name `confidence` is lawful; paintability-specific
        // evaluation vocabulary must not be copied into Quality Validation.
        XCTAssertTrue(qualityCategories.isDisjoint(with: paintabilitySpecificCategories))
        XCTAssertFalse(qualityCategories.contains("regionUsability"))
        XCTAssertFalse(qualityCategories.contains("geometricPaintability"))
        XCTAssertFalse(qualityCategories.contains("structuralPaintability"))
        XCTAssertFalse(qualityCategories.contains("evaluationPriority"))
        XCTAssertTrue(qualityCategories.contains("overallCoherence"))
        XCTAssertTrue(qualityCategories.contains("paintabilityResultIntegrity"))
    }
}
