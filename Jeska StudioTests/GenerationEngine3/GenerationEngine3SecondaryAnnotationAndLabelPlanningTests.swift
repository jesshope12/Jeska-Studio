//
//  GenerationEngine3SecondaryAnnotationAndLabelPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Annotation & Label Planning.
//  No Assembly, planningReady publication, Publication, or rendering.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryAnnotationAndLabelPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPrimary {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
        let primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning
        var decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
        let planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    }

    private func makeRun(
        runID: String = "run-secondary-annotation-label-planning",
        artworkID: String = "artwork-secondary-annotation-label-planning",
        configID: String = "config-secondary-annotation-label-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-annotation-label-planning"
                )
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-secondary-annotation-label-planning-1"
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
                detail: "Test fixture admission failed for Secondary Annotation & Label Planning."
            )
        }
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-secondary-annotation-label-planning-1",
        constructionPassID: String = "construction-pass-secondary-annotation-label-planning-1",
        refinementPassID: String = "refinement-pass-secondary-annotation-label-planning-1",
        evaluationPassID: String = "evaluation-pass-secondary-annotation-label-planning-1",
        validationPassID: String = "validation-pass-secondary-annotation-label-planning-1",
        planningPassID: String = "planning-pass-secondary-annotation-label-planning-1",
        reference: String = "fixture-secondary-annotation-label-planning-1",
        includeSecondRegion: Bool = false,
        includeRegionReadability: Bool = true,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        primaryPolicy: GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy = .default
    ) throws -> PreparedPrimary {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-secondary-annotation-label-planning-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        var authoringCollection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.preservation.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:mass-a"
        )
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
            category: .detail,
            confidence: .moderate,
            descriptor: "authoring.detail:essential-a"
        )
        let artworkRepresentation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.regionIdentity.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:region-a",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.preservation.0"
            )
        )
        if includeSecondRegion {
            try constructionCollection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.regionIdentity.1"),
                category: .regionIdentity,
                confidence: .strong,
                descriptor: "construction.regionIdentity:region-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.detail.0"
                )
            )
        }
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.boundaryParticipation.0"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "construction.boundaryParticipation:edge-region-a-region-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.paletteRealisation.0"),
            category: .paletteRealisation,
            confidence: .moderate,
            descriptor: "construction.paletteRealisation:palette-a",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.preservation.0"
            )
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        var refinementCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.regionIdentity.0"
            )
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.boundaryQuality.0"),
            category: .boundaryQuality,
            confidence: .moderate,
            descriptor: "primaryGeometryRefinement.boundaryQuality:edge-a-b",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.boundaryParticipation.0"
            )
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: refinementCollection,
            refinementConfidence: .strong,
            refinementState: refinementState
        )

        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        var evaluationCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionUsability.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "primaryPaintabilityEvaluation.regionUsability:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionAccessibility.0"),
            category: .regionAccessibility,
            confidence: .moderate,
            descriptor: "primaryPaintabilityEvaluation.regionAccessibility:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.boundaryQuality.0"
            )
        )
        if includeRegionReadability {
            try evaluationCollection.record(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionReadability.0"),
                category: .regionReadability,
                confidence: .moderate,
                descriptor: "primaryPaintabilityEvaluation.regionReadability:region-a",
                sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "refinement.geometryForm.0"
                )
            )
        }
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: evaluationState
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            validationPassIdentity: validationPass
        )
        var validationCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: validationContext
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.overallCoherence.0"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "primaryQualityValidation.overallCoherence:artwork",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.regionCompleteness.0"),
            category: .regionCompleteness,
            confidence: .moderate,
            descriptor: "primaryQualityValidation.regionCompleteness:regions",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionAccessibility.0"
            )
        )
        let qualityValidation = try GenerationEngine3QualityValidation(
            context: validationContext,
            decisions: validationCollection,
            validationConfidence: .strong,
            validationState: validationState
        )

        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: validationContext,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Annotation & Label Planning Strategy failed for Secondary planning."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: primaryPolicy,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Primary Annotation & Label Planning failed for Secondary planning."
            )
        }

        return PreparedPrimary(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            strategy: strategy,
            primary: primary,
            decisionCollection: decisionCollection,
            planningPass: planningPass
        )
    }

    private func evaluateSecondary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: inout PreparedPrimary,
        policy: GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy = .default,
        planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil
    ) throws -> GenerationEngine3SecondaryAnnotationAndLabelPlanningResult {
        try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            policy: policy,
            planningPassIdentity: planningPass ?? prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let data = try JSONEncoder().encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision creation

    func testSecondaryAnnotationAndLabelPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1")
        )
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier(
            "validation.overallCoherence.0"
        )
        let sourceStrategy = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
            "annotationAndLabelPlanningStrategy.annotationPlanningReadiness.0"
        )
        let sourcePrimary = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
            "primaryAnnotationAndLabelPlanning.primaryLabelPlacement.region-a.satisfied.0"
        )
        let framework = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "secondaryAnnotationAndLabelPlanning.secondaryLabelCollision.pair.region-a.region-b.clear.0"
            ),
            category: .labelCollision,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "secondaryAnnotationAndLabelPlanning.secondaryLabelCollision:pair.region-a.region-b.clear:token",
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        let secondary = try GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision(
            kind: .secondaryLabelCollision,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourcePrimaryDecisionIdentifier: sourcePrimary
        )

        XCTAssertEqual(secondary.kind, .secondaryLabelCollision)
        XCTAssertEqual(secondary.decision, framework)
        XCTAssertEqual(secondary.confidence, .moderate)
        XCTAssertEqual(secondary.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertEqual(secondary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(secondary.sourcePrimaryDecisionIdentifier, sourcePrimary)
        XCTAssertEqual(
            GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.owningDomain,
            .labelPlanning
        )
    }

    func testSecondaryAnnotationAndLabelPlanningDecisionRejectsMismatchedCategory() {
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1")
        )
        let decision = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-wrong-category"),
            category: .labelAssociation,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-label-collision",
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision(
                kind: .secondaryLabelCollision,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "strategy-1"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "primary-1"
                )
            )
        )
    }

    func testSecondaryAnnotationAndLabelPlanningKindCatalogue() {
        let kinds = GenerationEngine3SecondaryAnnotationAndLabelPlanningKind.allCases
        XCTAssertEqual(kinds.count, 14)
        XCTAssertTrue(kinds.contains(.secondaryAnnotationRelationship))
        XCTAssertTrue(kinds.contains(.secondaryAnnotationNeighbourhood))
        XCTAssertTrue(kinds.contains(.secondaryAnnotationLayout))
        XCTAssertTrue(kinds.contains(.secondaryLabelRelationship))
        XCTAssertTrue(kinds.contains(.secondaryLabelCollision))
        XCTAssertTrue(kinds.contains(.secondaryLabelNeighbourhood))
        XCTAssertTrue(kinds.contains(.secondaryLabelLayout))
        XCTAssertTrue(kinds.contains(.secondaryLabelReadability))
        XCTAssertTrue(kinds.contains(.secondaryLabelOrdering))
        XCTAssertTrue(kinds.contains(.secondaryLabelPriority))
        XCTAssertTrue(kinds.contains(.secondaryPlanningOrdering))
        XCTAssertTrue(kinds.contains(.secondaryPlanningPriority))
        XCTAssertTrue(kinds.contains(.secondaryPlanningReadiness))
        XCTAssertTrue(kinds.contains(.secondaryPlanningConfidence))
        XCTAssertTrue(
            kinds.contains(where: {
                GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.category(for: $0) == .labelCollision
            })
        )
    }

    // MARK: - Successful complementary evaluation

    func testSecondaryEvaluatesComplementaryRelationships() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primaryBefore = prepared.primary
        let primaryDecisionsBefore = prepared.primary.primaryDecisions
        let primaryConfidenceBefore = prepared.primary.planningConfidence
        let collectionBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Annotation & Label Planning")
        }

        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(secondary.planningPassIdentity, prepared.planningPass)
        XCTAssertEqual(secondary.primaryPlanningConfidence, primaryConfidenceBefore)
        XCTAssertNotEqual(secondary.planningState, .planningReady)
        XCTAssertTrue(secondary.kinds.contains(.secondaryAnnotationRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryAnnotationNeighbourhood))
        XCTAssertTrue(secondary.kinds.contains(.secondaryAnnotationLayout))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelCollision))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelNeighbourhood))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelLayout))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelReadability))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelOrdering))
        XCTAssertTrue(secondary.kinds.contains(.secondaryLabelPriority))

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning."))
            XCTAssertNotNil(decision.sourceQualityValidationDecisionIdentifier)
            XCTAssertTrue(
                primaryDecisionsBefore.map(\.identifier).contains(decision.sourcePrimaryDecisionIdentifier)
            )
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.map(\.identifier)
                    .contains(decision.sourceStrategyDecisionIdentifier)
            )
        }

        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.primary.primaryDecisions, primaryDecisionsBefore)
        XCTAssertEqual(prepared.primary.planningConfidence, primaryConfidenceBefore)
        for decision in primaryDecisionsBefore {
            XCTAssertEqual(prepared.decisionCollection.decision(for: decision.identifier), decision.decision)
        }

        XCTAssertGreaterThan(prepared.decisionCollection.count, collectionBefore.count)
        XCTAssertTrue(
            Set(collectionBefore.ordered.map(\.identifier))
                .isSubset(of: Set(prepared.decisionCollection.ordered.map(\.identifier)))
        )
    }

    func testSecondaryRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let policy = GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy(
            kinds: [
                .secondaryLabelCollision,
                .secondaryPlanningReadiness,
            ]
        )
        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: policy
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation with configured kinds")
        }

        XCTAssertEqual(
            Set(secondary.kinds),
            Set([.secondaryLabelCollision, .secondaryPlanningReadiness])
        )
        XCTAssertFalse(secondary.kinds.contains(.secondaryAnnotationLayout))
    }

    // MARK: - Collision / pair relationships

    func testSecondaryCollisionPairsAreDeterministicWithoutDuplicatesOrSelfLinks() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            includeSecondRegion: true
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation with two regions")
        }

        let collisions = secondary.secondaryDecisions.filter { $0.kind == .secondaryLabelCollision }
        XCTAssertFalse(collisions.isEmpty)
        XCTAssertTrue(collisions.allSatisfy { $0.descriptor.contains("pair.") })
        XCTAssertTrue(collisions.allSatisfy { !$0.descriptor.contains("render") })
        XCTAssertTrue(collisions.allSatisfy { $0.labelPlacement == nil })

        let tokens = collisions.map(\.descriptor)
        XCTAssertEqual(tokens.count, Set(tokens).count)

        let neighbourhoods = secondary.secondaryDecisions.filter { $0.kind == .secondaryLabelNeighbourhood }
        XCTAssertTrue(neighbourhoods.contains { $0.descriptor.contains("neighbouring") || $0.descriptor.contains("distant") })

        let relationships = secondary.secondaryDecisions.filter { $0.kind == .secondaryLabelRelationship }
        XCTAssertTrue(relationships.contains { $0.descriptor.contains("pair.") })
    }

    // MARK: - Primary preservation

    func testSecondaryPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primarySnapshot = prepared.primary
        let primaryBodies = Dictionary(
            uniqueKeysWithValues: prepared.primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let qvBefore = prepared.qualityValidation
        let peBefore = prepared.paintabilityEvaluation
        let geometryBefore = prepared.refinedGeometry
        let regionBefore = prepared.regionModel
        let artworkBefore = prepared.artworkRepresentation
        let strategyBefore = prepared.strategy
        let facetsBefore = run.canonicalArtwork.facets

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        XCTAssertTrue(result.isEvaluated)

        XCTAssertEqual(prepared.primary, primarySnapshot)
        XCTAssertEqual(prepared.primary.primaryDecisions, primarySnapshot.primaryDecisions)
        XCTAssertEqual(prepared.primary.planningConfidence, primarySnapshot.planningConfidence)
        XCTAssertEqual(prepared.primary.planningState, primarySnapshot.planningState)
        for (identifier, body) in primaryBodies {
            XCTAssertEqual(prepared.decisionCollection.decision(for: identifier), body)
        }
        XCTAssertEqual(prepared.qualityValidation, qvBefore)
        XCTAssertEqual(prepared.paintabilityEvaluation, peBefore)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.regionModel, regionBefore)
        XCTAssertEqual(prepared.artworkRepresentation, artworkBefore)
        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
    }

    // MARK: - Confidence

    func testSecondaryConfidenceIsConservativeAndDoesNotMutateUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primaryConfidence = prepared.primary.planningConfidence
        let qvConfidence = prepared.qualityValidation.validationConfidence
        let peConfidence = prepared.paintabilityEvaluation.evaluationConfidence
        let geometryConfidence = prepared.refinedGeometry.refinementConfidence

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation")
        }

        XCTAssertEqual(secondary.primaryPlanningConfidence, primaryConfidence)
        XCTAssertEqual(prepared.primary.planningConfidence, primaryConfidence)
        XCTAssertEqual(prepared.qualityValidation.validationConfidence, qvConfidence)
        XCTAssertEqual(prepared.paintabilityEvaluation.evaluationConfidence, peConfidence)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, geometryConfidence)

        let weakest = try GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.planningConfidence(
            from: secondary.secondaryDecisions
        )
        XCTAssertEqual(secondary.planningConfidence, weakest)

        for decision in secondary.secondaryDecisions {
            switch decision.confidence {
            case .strong, .moderate, .weak:
                break
            case .ambiguous, .conflicting:
                XCTFail("Unexpected non-conservative secondary confidence \(decision.confidence)")
            }
        }
    }

    // MARK: - Determinism

    func testSecondaryIsRepeatableAcrossFiveExecutions() throws {
        var referenceSecondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning?
        var referenceDescriptors: [String] = []
        var referenceKinds: [GenerationEngine3SecondaryAnnotationAndLabelPlanningKind] = []
        var referencePrimaryKinds: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind] = []

        for iteration in 0..<5 {
            var run = makeRun(runID: "run-secondary-annotation-label-planning-repeat-\(iteration)")
            var diagnostics = makeCollector(for: run)
            var prepared = try preparePrimary(
                into: &run,
                diagnostics: &diagnostics,
                reference: "fixture-secondary-annotation-label-planning-repeat-\(iteration)",
                includeSecondRegion: true
            )

            // Compare Secondary relative structure across independent runs with identical
            // authority shape — source identities differ by admission reference.
            let result = try evaluateSecondary(
                run: &run,
                diagnostics: &diagnostics,
                prepared: &prepared
            )
            guard case let .evaluated(secondary) = result else {
                return XCTFail("Iteration \(iteration) failed Secondary evaluation")
            }

            let descriptors = secondary.secondaryDecisions.map(\.descriptor)
            let primaryKinds = prepared.primary.kinds
            if let referenceSecondary {
                XCTAssertEqual(secondary.count, referenceSecondary.count)
                XCTAssertEqual(secondary.kinds, referenceKinds)
                XCTAssertEqual(secondary.planningConfidence, referenceSecondary.planningConfidence)
                XCTAssertEqual(secondary.planningState, referenceSecondary.planningState)
                XCTAssertEqual(descriptors, referenceDescriptors)
                XCTAssertEqual(primaryKinds, referencePrimaryKinds)
                XCTAssertEqual(try roundTrip(secondary.kinds), secondary.kinds)
            } else {
                referenceSecondary = secondary
                referenceDescriptors = descriptors
                referenceKinds = secondary.kinds
                referencePrimaryKinds = primaryKinds
            }
        }
    }

    func testSecondaryIdenticalInputsProduceIdenticalOutputs() throws {
        var runA = makeRun(runID: "run-secondary-annotation-label-planning-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-secondary-annotation-label-planning-identical",
            includeSecondRegion: true
        )
        let resultA = try evaluateSecondary(
            run: &runA,
            diagnostics: &diagnosticsA,
            prepared: &preparedA
        )

        var runB = makeRun(runID: "run-secondary-annotation-label-planning-a")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-secondary-annotation-label-planning-identical",
            includeSecondRegion: true
        )
        let resultB = try evaluateSecondary(
            run: &runB,
            diagnostics: &diagnosticsB,
            prepared: &preparedB
        )

        guard case let .evaluated(secondaryA) = resultA,
              case let .evaluated(secondaryB) = resultB
        else {
            return XCTFail("Expected both Secondary evaluations to succeed")
        }

        XCTAssertEqual(secondaryA.secondaryDecisions.map(\.descriptor), secondaryB.secondaryDecisions.map(\.descriptor))
        XCTAssertEqual(secondaryA.secondaryDecisions.map(\.kind), secondaryB.secondaryDecisions.map(\.kind))
        XCTAssertEqual(secondaryA.secondaryDecisions.map(\.confidence), secondaryB.secondaryDecisions.map(\.confidence))
        XCTAssertEqual(secondaryA.planningConfidence, secondaryB.planningConfidence)
        XCTAssertEqual(secondaryA.planningState, secondaryB.planningState)
        XCTAssertEqual(preparedA.primary.primaryDecisions.map(\.decision), preparedB.primary.primaryDecisions.map(\.decision))
    }

    // MARK: - Fail-closed

    func testSecondaryRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyPrimary = GenerationEngine3PrimaryAnnotationAndLabelPlanning(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            planningPassIdentity: prepared.primary.planningPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            validationConfidence: prepared.primary.validationConfidence,
            validationState: prepared.primary.validationState,
            planningConfidence: .moderate,
            planningState: .coherent,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: emptyPrimary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Primary")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyStrategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            validationConfidence: prepared.strategy.validationConfidence,
            validationState: prepared.strategy.validationState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: emptyStrategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsNonValidationReadyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let coherentQV = try GenerationEngine3QualityValidation(
            context: prepared.qualityValidation.context,
            decisions: prepared.qualityValidation.decisions,
            validationConfidence: prepared.qualityValidation.validationConfidence,
            validationState: .coherent
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: coherentQV,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-validationReady Quality Validation")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let coherentPE = try GenerationEngine3PaintabilityEvaluation(
            context: prepared.paintabilityEvaluation.context,
            decisions: prepared.paintabilityEvaluation.decisions,
            evaluationConfidence: prepared.paintabilityEvaluation.evaluationConfidence,
            evaluationState: .coherent
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: coherentPE,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-validationReady Paintability Evaluation")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let incompleteGeometry = try GenerationEngine3RefinedGeometry(
            context: prepared.refinedGeometry.context,
            decisions: prepared.refinedGeometry.decisions,
            refinementConfidence: prepared.refinedGeometry.refinementConfidence,
            refinementState: .coherent
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: incompleteGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-evaluationReady geometry")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyRegion = try GenerationEngine3RegionModel(
            context: prepared.regionModel.context,
            decisions: GenerationEngine3RegionConstructionDecisionCollection(
                context: prepared.regionModel.context
            ),
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: emptyRegion,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyArtwork = try GenerationEngine3ArtworkRepresentation(
            context: prepared.artworkRepresentation.context,
            decisions: GenerationEngine3AuthoringDecisionCollection(
                context: prepared.artworkRepresentation.context
            ),
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: emptyArtwork,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMismatchedPlanningPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-mismatch")
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for mismatched planning pass")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        var foreignRun = makeRun(
            runID: "run-secondary-annotation-label-planning-foreign",
            artworkID: "artwork-secondary-annotation-label-planning-foreign",
            configID: "config-secondary-annotation-label-planning-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try preparePrimary(
            into: &foreignRun,
            diagnostics: &foreignDiagnostics,
            reference: "fixture-secondary-annotation-label-planning-foreign"
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: foreign.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMissingPrimaryDecisionAnchor() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let primaryPolicy = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(
            kinds: [
                .primaryAnnotationEligibility,
                .primaryPlanningReadiness,
                .primaryPlanningConfidence,
            ],
            requiresRegionIdentityForLabelPlanning: false
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            primaryPolicy: primaryPolicy
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection when required Primary decision anchors are missing")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsConflictingPrimaryConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let conflictingPrimary = GenerationEngine3PrimaryAnnotationAndLabelPlanning(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            planningPassIdentity: prepared.primary.planningPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            validationConfidence: prepared.primary.validationConfidence,
            validationState: prepared.primary.validationState,
            planningConfidence: .conflicting,
            planningState: prepared.primary.planningState,
            primaryDecisions: prepared.primary.primaryDecisions
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: conflictingPrimary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for conflicting Primary confidence")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyPolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy(kinds: [])
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty policy kinds")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsDuplicatePolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy(
                kinds: [.secondaryLabelCollision, .secondaryLabelCollision]
            )
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for duplicate policy kinds")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsPrimaryThatClaimsPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let readyPrimary = GenerationEngine3PrimaryAnnotationAndLabelPlanning(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            planningPassIdentity: prepared.primary.planningPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            validationConfidence: prepared.primary.validationConfidence,
            validationState: prepared.primary.validationState,
            planningConfidence: prepared.primary.planningConfidence,
            planningState: .planningReady,
            primaryDecisions: prepared.primary.primaryDecisions
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: readyPrimary,
            strategy: prepared.strategy,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            planningPassIdentity: prepared.planningPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection when Primary claims planningReady")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    // MARK: - Diagnostics

    func testSecondaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        XCTAssertTrue(result.isEvaluated)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(
            run.diagnostics.contains { $0.detail.contains("Secondary Annotation & Label Planning complete") }
        )
    }

    func testSecondaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        _ = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-mismatch")
        )
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(run.diagnostics.contains { $0.severity == .error })
    }

    // MARK: - Boundary

    func testSecondaryDoesNotProducePlanningReadyOrAssemblyOrRendering() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            includeSecondRegion: true
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation")
        }

        XCTAssertNotEqual(secondary.planningState, .planningReady)
        XCTAssertNotEqual(prepared.primary.planningState, .planningReady)
        XCTAssertFalse(secondary.secondaryDecisions.isEmpty)
        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy { $0.kind.rawValue.hasPrefix("secondary") }
        )
        XCTAssertFalse(
            secondary.secondaryDecisions.contains {
                $0.kind.rawValue.hasPrefix("primary") || $0.descriptor.contains("publication")
                    || $0.descriptor.contains("assembly") || $0.descriptor.contains("render")
            }
        )
        XCTAssertTrue(
            secondary.secondaryDecisions.contains {
                $0.category == .labelCollision
            }
        )
    }

    func testSecondaryWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection
        let primaryBefore = prepared.primary

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-mismatch")
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
    }
}
