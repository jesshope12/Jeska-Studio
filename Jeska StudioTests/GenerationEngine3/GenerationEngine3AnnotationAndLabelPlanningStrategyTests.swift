//
//  GenerationEngine3AnnotationAndLabelPlanningStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Annotation & Label Planning Strategy.
//  No Primary / Secondary Annotation & Label Planning, Assembly, placement,
//  collision, readability, planningReady publication, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3AnnotationAndLabelPlanningStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedChain {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let planningCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
        let planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    }

    private func makeRun(
        runID: String = "run-annotation-planning-strategy",
        artworkID: String = "artwork-annotation-planning-strategy",
        configID: String = "config-annotation-planning-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-annotation-planning-strategy"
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
        reference: String = "fixture-annotation-planning-strategy-1"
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
                detail: "Test fixture admission failed for Annotation & Label Planning Strategy."
            )
        }
    }

    private func makeAdmittedChain(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-annotation-planning-strategy-1",
        constructionPassID: String = "construction-pass-annotation-planning-strategy-1",
        refinementPassID: String = "refinement-pass-annotation-planning-strategy-1",
        evaluationPassID: String = "evaluation-pass-annotation-planning-strategy-1",
        validationPassID: String = "validation-pass-annotation-planning-strategy-1",
        planningPassID: String = "planning-pass-annotation-planning-strategy-1",
        validationConfidence: GenerationEngine3QualityValidationConfidence = .strong,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includeGroupedValidationDecisions: Bool = true
    ) throws -> AdmittedChain {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-annotation-planning-strategy-1"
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
            authoringState: authoringState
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
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.boundaryParticipation.0"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "construction.boundaryParticipation:edge-a-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: constructionState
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
        if includeGroupedValidationDecisions {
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
            try validationCollection.record(
                identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.paintabilityResultIntegrity.0"),
                category: .paintabilityResultIntegrity,
                confidence: .moderate,
                descriptor: "secondaryQualityValidation.paintabilityResultIntegrity:page",
                sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                    "evaluation.regionUsability.0"
                )
            )
        } else {
            try validationCollection.record(
                identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.flat.0"),
                category: .overallCoherence,
                confidence: .strong,
                descriptor: "flat.overallCoherence:token-0",
                sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                    "evaluation.regionUsability.0"
                )
            )
        }
        let qualityValidation = try GenerationEngine3QualityValidation(
            context: validationContext,
            decisions: validationCollection,
            validationConfidence: validationConfidence,
            validationState: validationState
        )

        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            validationContext: validationContext,
            planningPassIdentity: planningPass
        )
        let planningCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: planningContext
        )

        return AdmittedChain(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            planningCollection: planningCollection,
            planningPass: planningPass
        )
    }

    private func strategise(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        chain: AdmittedChain,
        policy: GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy = .default,
        planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil,
        decisionCollection: inout GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningStrategyResult {
        try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            policy: policy,
            planningPassIdentity: planningPass ?? chain.planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func compactAuthority(
        for chain: AdmittedChain
    ) throws -> GenerationEngine3QualityValidationBoundaryCompactAuthority {
        try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
            chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                sourceDomain: .qualityValidation,
                identity: GenerationEngine3LateStageCompactIdentityBinding(
                    artworkIdentity: chain.qualityValidation.context.artworkIdentity,
                    runIdentity: chain.qualityValidation.context.runIdentity,
                    sourceIdentity: chain.qualityValidation.context.sourceIdentity,
                    configurationIdentity: chain.qualityValidation.context.configurationIdentity
                ),
                passLineage: GenerationEngine3LateStageCompactPassLineage(
                    authoringPassIdentity: chain.artworkRepresentation.context.authoringPassIdentity,
                    constructionPassIdentity: chain.regionModel.context.constructionPassIdentity,
                    refinementPassIdentity: chain.refinedGeometry.context.refinementPassIdentity,
                    evaluationPassIdentity: chain.paintabilityEvaluation.context.evaluationPassIdentity,
                    validationPassIdentity: chain.qualityValidation.context.validationPassIdentity
                )
            )
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Strategy Decision creation

    func testAnnotationAndLabelPlanningStrategyDecisionCreation() throws {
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
        let framework = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "annotationAndLabelPlanningStrategy.planningPriority.overallCoherence.0"
            ),
            category: .planningReadiness,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "annotationAndLabelPlanningStrategy.planningPriority:overallCoherence:validation.overallCoherence.0",
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        let strategyDecision = try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
            kind: .planningPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .planningPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, planningContext)
        XCTAssertEqual(strategyDecision.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.owningDomain,
            .labelPlanning
        )
    }

    func testAnnotationAndLabelPlanningStrategyDecisionRejectsMismatchedCategory() {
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
            category: .labelPlacement,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-strategy",
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
                kind: .planningPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testAnnotationAndLabelPlanningStrategyDecisionRequiresQualityValidationLineage() {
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
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-no-lineage"),
            category: .planningReadiness,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "annotationAndLabelPlanningStrategy.planningPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
                kind: .planningPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testAnnotationAndLabelPlanningStrategyKindCatalogue() {
        let expected: [GenerationEngine3AnnotationAndLabelPlanningStrategyKind] = [
            .planningSequencing,
            .planningPriority,
            .planningOrder,
            .annotationPlanningReadiness,
            .planningConfidence,
        ]
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningStrategyKind.allCases, expected)
    }

    func testAnnotationAndLabelPlanningStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: .planningSequencing),
            .planningReadiness
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: .planningPriority),
            .planningReadiness
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: .planningOrder),
            .planningReadiness
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: .annotationPlanningReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.category(for: .planningConfidence),
            .confidence
        )
    }

    // MARK: - Valid admission

    func testAnnotationCompactAuthorityProducesExactlyFiveDeterministicAnchorProposals() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let sourceBefore = chain.qualityValidation
        let compact = try compactAuthority(for: chain)
        let proposals = try (0..<5).map { _ in
            try GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.default.proposals(
                from: compact
            )
        }
        let first = try XCTUnwrap(proposals.first)
        XCTAssertEqual(first.count, 5)
        XCTAssertEqual(
            first.map(\.kind),
            GenerationEngine3AnnotationAndLabelPlanningStrategyKind.allCases
        )
        XCTAssertTrue(proposals.dropFirst().allSatisfy { $0 == first })
        guard case let .qualityValidation(_, anchorIdentifier) =
            compact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected QV finding-first anchor")
        }
        XCTAssertEqual(
            Set(first.map(\.sourceQualityValidationDecisionIdentifier)),
            Set([anchorIdentifier])
        )
        XCTAssertEqual(chain.qualityValidation, sourceBefore)
    }

    func testAnnotationStrategistRejectsMissingCompactAuthorityWithoutFallback() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisions = chain.planningCollection
        let result = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            compactAuthority: nil,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            planningPassIdentity: chain.planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected missing compact authority rejection")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(error.detail.contains("fallback is prohibited"))
        XCTAssertTrue(decisions.isEmpty)
    }

    func testAnnotationStrategistRejectsInvalidCompactIntegrityReference() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let valid = try compactAuthority(for: chain)
        guard case let .qualityValidation(_, anchorIdentifier) =
            valid.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected QV finding-first anchor")
        }
        let invalid = try GenerationEngine3QualityValidationBoundaryCompactAuthority(
            strategy: valid.strategy,
            integrityDecisionIdentifierSet:
                GenerationEngine3QualityValidationCompactIntegrityIdentifierSet(
                    orderedDecisionIdentifiers: [
                        anchorIdentifier,
                        GenerationEngine3QualityValidationDecisionIdentifier("unresolved-qv"),
                    ]
                )
        )
        var decisions = chain.planningCollection
        let result = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            compactAuthority: invalid,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            planningPassIdentity: chain.planningPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected invalid compact integrity rejection")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisions.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistTransformsQualityValidationIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let qualityBefore = chain.qualityValidation
        let paintabilityBefore = chain.paintabilityEvaluation
        let geometryBefore = chain.refinedGeometry
        let regionBefore = chain.regionModel
        let representationBefore = chain.artworkRepresentation

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, chain.qualityValidation.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.authoringPassIdentity, chain.artworkRepresentation.context.authoringPassIdentity)
        XCTAssertEqual(strategy.constructionPassIdentity, chain.regionModel.context.constructionPassIdentity)
        XCTAssertEqual(strategy.refinementPassIdentity, chain.refinedGeometry.context.refinementPassIdentity)
        XCTAssertEqual(strategy.evaluationPassIdentity, chain.paintabilityEvaluation.context.evaluationPassIdentity)
        XCTAssertEqual(strategy.validationPassIdentity, chain.qualityValidation.context.validationPassIdentity)
        XCTAssertEqual(strategy.planningPassIdentity, chain.planningPass)
        XCTAssertEqual(strategy.validationConfidence, chain.qualityValidation.validationConfidence)
        XCTAssertEqual(strategy.validationState, .validationReady)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .planningReadiness || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourceQualityValidationDecisionIdentifier)
            XCTAssertTrue(decision.descriptor.hasPrefix("annotationAndLabelPlanningStrategy."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(chain.qualityValidation, qualityBefore)
        XCTAssertEqual(chain.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(chain.refinedGeometry, geometryBefore)
        XCTAssertEqual(chain.regionModel, regionBefore)
        XCTAssertEqual(chain.artworkRepresentation, representationBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .labelPlacement).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .labelCollision).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .annotationEligibility).count, 0)
    }

    func testAnnotationAndLabelPlanningStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection
        let policy = GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy(
            kinds: [.planningSequencing, .planningConfidence]
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .planningSequencing && $0 != .planningConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.planningSequencing, .planningConfidence])
        )
    }

    func testAnnotationAndLabelPlanningStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.planningSequencing))
        XCTAssertTrue(strategy.kinds.contains(.planningPriority))
        XCTAssertTrue(strategy.kinds.contains(.planningOrder))
        XCTAssertTrue(strategy.kinds.contains(.annotationPlanningReadiness))
        XCTAssertTrue(strategy.kinds.contains(.planningConfidence))

        XCTAssertEqual(
            strategy.kinds.filter { $0 == .planningSequencing }.count,
            1
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .planningOrder }.count,
            1
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .planningPriority }.count,
            1
        )
        XCTAssertEqual(strategy.kinds.filter { $0 == .annotationPlanningReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .planningConfidence }.count, 1)
        XCTAssertEqual(strategy.count, 5)
    }

    // MARK: - Fail-closed eligibility

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        var chain = try makeAdmittedChain(for: run)

        let emptyValidation = GenerationEngine3QualityValidation(
            context: chain.qualityValidation.context,
            validationConfidence: .strong,
            validationState: .validationReady
        )
        chain = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            qualityValidation: emptyValidation,
            planningCollection: chain.planningCollection,
            planningPass: chain.planningPass
        )
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Quality Validation")
        }

        XCTAssertEqual(error.domain, .labelPlanning)
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsNonValidationReadyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationState: .coherent)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Quality Validation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsWeakQualityValidationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationConfidence: .weak)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Quality Validation Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsAmbiguousQualityValidationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationConfidence: .ambiguous)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for ambiguous Quality Validation Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsConflictingQualityValidationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationConfidence: .conflicting)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for conflicting Quality Validation Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: chain.refinedGeometry.context,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: emptyGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            qualityValidation: chain.qualityValidation,
            planningCollection: chain.planningCollection,
            planningPass: chain.planningPass
        )
        var decisionCollection = mutated.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Refined Geometry")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsNonEvaluationReadyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, refinementState: .coherent)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRegion = GenerationEngine3RegionModel(
            context: chain.regionModel.context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: emptyRegion,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            qualityValidation: chain.qualityValidation,
            planningCollection: chain.planningCollection,
            planningPass: chain.planningPass
        )
        var decisionCollection = mutated.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsNonRefinementReadyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, constructionState: .coherent)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-refinement-ready Region Model")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyEvaluation = GenerationEngine3PaintabilityEvaluation(
            context: chain.paintabilityEvaluation.context,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: emptyEvaluation,
            qualityValidation: chain.qualityValidation,
            planningCollection: chain.planningCollection,
            planningPass: chain.planningPass
        )
        var decisionCollection = mutated.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, evaluationState: .coherent)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: chain.artworkRepresentation.context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: emptyRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            qualityValidation: chain.qualityValidation,
            planningCollection: chain.planningCollection,
            planningPass: chain.planningPass
        )
        var decisionCollection = mutated.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsNonConstructionReadyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, authoringState: .coherent)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-construction-ready Artwork Representation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsMissingProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Intentionally do not admit — missing Source Identity on the Generation Run.

        let fabricatedSource = GenerationEngine3SourceIdentity("fabricated-source-without-admission")
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: fabricatedSource,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-missing"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-missing")
        )
        var authoringCollection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.missing.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:missing"
        )
        let representation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-missing")
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.missing.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:missing"
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-missing")
        )
        var refinementCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.missing.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "refinement.geometryForm:missing"
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: refinementCollection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-missing")
        )
        var evaluationCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.missing.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluation.regionUsability:missing",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.missing.0"
            )
        )
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: authoringContext.authoringPassIdentity,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-missing")
        )
        var validationCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: validationContext
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.missing.0"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "validation.overallCoherence:missing",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.missing.0"
            )
        )
        let qualityValidation = try GenerationEngine3QualityValidation(
            context: validationContext,
            decisions: validationCollection,
            validationConfidence: .strong,
            validationState: .validationReady
        )
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-missing")
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: validationContext,
                planningPassIdentity: planningPass
            )
        )
        let chain = AdmittedChain(
            artworkRepresentation: representation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            planningCollection: decisionCollection,
            planningPass: planningPass
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing provenance")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsMissingLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignPlanningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: chain.planningCollection.context.artworkIdentity,
            runIdentity: chain.planningCollection.context.runIdentity,
            sourceIdentity: chain.planningCollection.context.sourceIdentity,
            configurationIdentity: chain.planningCollection.context.configurationIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-foreign"),
            constructionPassIdentity: chain.planningCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.planningCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.planningCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.planningCollection.context.validationPassIdentity,
            planningPassIdentity: chain.planningPass
        )
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: foreignPlanningContext
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Authoring lineage")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsConfigurationMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignConfig = GenerationEngine3ConfigurationIdentity("config-foreign")
        let foreignContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: chain.planningCollection.context.artworkIdentity,
            runIdentity: chain.planningCollection.context.runIdentity,
            sourceIdentity: chain.planningCollection.context.sourceIdentity,
            configurationIdentity: foreignConfig,
            authoringPassIdentity: chain.planningCollection.context.authoringPassIdentity,
            constructionPassIdentity: chain.planningCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.planningCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.planningCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.planningCollection.context.validationPassIdentity,
            planningPassIdentity: chain.planningPass
        )
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: foreignContext
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for configuration mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: chain.planningCollection.context.artworkIdentity,
            runIdentity: chain.planningCollection.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-foreign"),
            configurationIdentity: chain.planningCollection.context.configurationIdentity,
            authoringPassIdentity: chain.planningCollection.context.authoringPassIdentity,
            constructionPassIdentity: chain.planningCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.planningCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.planningCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.planningCollection.context.validationPassIdentity,
            planningPassIdentity: chain.planningPass
        )
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: foreignContext
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsMismatchedPlanningPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-wrong"),
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched planning pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsDuplicateStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection
        let policy = GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy(
            kinds: [.planningSequencing, .planningSequencing]
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for duplicate strategy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testAnnotationAndLabelPlanningStrategistRejectsEmptyStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection
        let policy = GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy(kinds: [])

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty strategy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Lineage preservation

    func testAnnotationAndLabelPlanningDecisionsPreserveCompletedGenerationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(
            for: run,
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            validationPassID: "validation-pass-lineage",
            planningPassID: "planning-pass-lineage"
        )
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        let validationIDs = Set(chain.qualityValidation.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(
                item.context.preservesArtworkRepresentationLineage(
                    of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesRegionModelLineage(
                    of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesRefinedGeometryLineage(
                    of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesPaintabilityEvaluationLineage(
                    of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesQualityValidationLineage(
                    of: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
                )
            )
            let sourceValidationID = try XCTUnwrap(item.sourceQualityValidationDecisionIdentifier)
            XCTAssertTrue(validationIDs.contains(sourceValidationID))
        }

        XCTAssertEqual(strategy.authoringPassIdentity, GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"))
        XCTAssertEqual(strategy.constructionPassIdentity, GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"))
        XCTAssertEqual(strategy.refinementPassIdentity, GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"))
        XCTAssertEqual(strategy.evaluationPassIdentity, GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"))
        XCTAssertEqual(strategy.validationPassIdentity, GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage"))
        XCTAssertEqual(strategy.planningPassIdentity, GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage"))
    }

    // MARK: - Deterministic ordering / working collection

    func testAnnotationAndLabelPlanningStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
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

        XCTAssertEqual(
            strategy.kinds,
            GenerationEngine3AnnotationAndLabelPlanningStrategyKind.allCases
        )
    }

    func testAnnotationAndLabelPlanningStrategyWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let preexisting = try decisionCollection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("preexisting.decision"),
            category: .planningReadiness,
            confidence: .moderate,
            descriptor: "preexisting.seed",
            sourceQualityValidationDecisionIdentifier: chain.qualityValidation.orderedDecisions.first?.identifier
        )
        let durableBefore = decisionCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-wrong"),
            decisionCollection: &decisionCollection
        )

        guard case .rejected = result else {
            return XCTFail("Expected fail-closed rejection leaving durable collection unchanged")
        }

        XCTAssertEqual(decisionCollection, durableBefore)
        XCTAssertEqual(decisionCollection.count, 1)
        XCTAssertEqual(decisionCollection.ordered.first, preexisting)
    }

    // MARK: - Diagnostics

    func testAnnotationAndLabelPlanningStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection
        let diagnosticsBefore = run.diagnostics.count

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .labelPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["annotationAndLabelPlanningStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["validationConfidence"],
            chain.qualityValidation.validationConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["validationState"],
            chain.qualityValidation.validationState.rawValue
        )
    }

    func testAnnotationAndLabelPlanningStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationState: .incomplete)
        var decisionCollection = chain.planningCollection
        let diagnosticsBefore = run.diagnostics.count

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for incomplete Quality Validation")
        }

        XCTAssertEqual(error.domain, .labelPlanning)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .labelPlanning)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability / confidence / readiness

    func testAnnotationAndLabelPlanningStrategyIsRepeatableAcrossFiveExecutions() throws {
        var strategies: [GenerationEngine3AnnotationAndLabelPlanningStrategy] = []

        for index in 0..<5 {
            var run = makeRun(runID: "run-annotation-planning-strategy-\(index)")
            var diagnostics = makeCollector(for: run)
            try admit(
                &run,
                diagnostics: &diagnostics,
                reference: "fixture-annotation-planning-strategy-repeat"
            )
            let chain = try makeAdmittedChain(
                for: run,
                authoringPassID: "authoring-pass-repeat",
                constructionPassID: "construction-pass-repeat",
                refinementPassID: "refinement-pass-repeat",
                evaluationPassID: "evaluation-pass-repeat",
                validationPassID: "validation-pass-repeat",
                planningPassID: "planning-pass-repeat"
            )
            var decisions = chain.planningCollection

            let result = try strategise(
                run: &run,
                diagnostics: &diagnostics,
                chain: chain,
                decisionCollection: &decisions
            )

            guard case let .strategised(strategy) = result else {
                return XCTFail("Expected successful Annotation & Label Planning Strategy on iteration \(index)")
            }
            strategies.append(strategy)
        }

        let first = try XCTUnwrap(strategies.first)
        for strategy in strategies.dropFirst() {
            XCTAssertEqual(strategy.count, first.count)
            XCTAssertEqual(strategy.kinds, first.kinds)
            XCTAssertEqual(
                strategy.strategyDecisions.map(\.identifier),
                first.strategyDecisions.map(\.identifier)
            )
            XCTAssertEqual(
                strategy.strategyDecisions.map(\.descriptor),
                first.strategyDecisions.map(\.descriptor)
            )
            XCTAssertEqual(
                strategy.strategyDecisions.map(\.confidence),
                first.strategyDecisions.map(\.confidence)
            )
            XCTAssertEqual(strategy.validationConfidence, first.validationConfidence)
            XCTAssertEqual(strategy.validationState, first.validationState)
            XCTAssertEqual(strategy.authoringPassIdentity, first.authoringPassIdentity)
            XCTAssertEqual(strategy.constructionPassIdentity, first.constructionPassIdentity)
            XCTAssertEqual(strategy.refinementPassIdentity, first.refinementPassIdentity)
            XCTAssertEqual(strategy.evaluationPassIdentity, first.evaluationPassIdentity)
            XCTAssertEqual(strategy.validationPassIdentity, first.validationPassIdentity)
            XCTAssertEqual(strategy.planningPassIdentity, first.planningPassIdentity)
        }

        XCTAssertEqual(
            try roundTrip(first.strategyDecisions.map(\.descriptor)),
            first.strategyDecisions.map(\.descriptor)
        )
    }

    func testPlanningConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.planningConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.planningConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.planningConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.planningConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.planningConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .strong,
                validationState: .validationReady
            ),
            "readyForPlanning"
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .moderate,
                validationState: .validationReady
            ),
            "readyForPlanning"
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .weak,
                validationState: .validationReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .ambiguous,
                validationState: .validationReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .strong,
                validationState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyPolicy.readinessToken(
                for: .strong,
                validationState: .incomplete
            ),
            "incomplete"
        )
    }

    // MARK: - Non-mutation / state / ownership boundary

    func testAnnotationAndLabelPlanningStrategyDoesNotMutateUpstreamOrPublishPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection
        let qualityBefore = chain.qualityValidation
        let paintabilityBefore = chain.paintabilityEvaluation
        let geometryBefore = chain.refinedGeometry
        let regionBefore = chain.regionModel
        let representationBefore = chain.artworkRepresentation
        let lifecycleBefore = run.lifecycleStage
        let validationConfidenceBefore = chain.qualityValidation.validationConfidence
        let paintabilityConfidenceBefore = chain.paintabilityEvaluation.evaluationConfidence

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningStrategy.owningDomain, .labelPlanning)
        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(chain.qualityValidation, qualityBefore)
        XCTAssertEqual(chain.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(chain.refinedGeometry, geometryBefore)
        XCTAssertEqual(chain.regionModel, regionBefore)
        XCTAssertEqual(chain.artworkRepresentation, representationBefore)
        XCTAssertEqual(chain.qualityValidation.validationConfidence, validationConfidenceBefore)
        XCTAssertEqual(chain.paintabilityEvaluation.evaluationConfidence, paintabilityConfidenceBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)

        let readiness = strategy.strategyDecisions.first { $0.kind == .annotationPlanningReadiness }
        XCTAssertNotNil(readiness)
        XCTAssertTrue(readiness?.descriptor.contains("readyForPlanning") == true)
        XCTAssertFalse(readiness?.descriptor.contains("planningReady") == true)
        XCTAssertFalse(readiness?.descriptor.contains("publicationReady") == true)
        XCTAssertFalse(readiness?.descriptor.contains(":validationReady:") == true)

        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanningStrategy.self),
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanning.self)
        )
    }

    func testStrategyDoesNotProducePrimaryOrSecondaryPlanningCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.planningCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case .strategised = result else {
            return XCTFail("Expected successful Annotation & Label Planning Strategy")
        }

        let primarySecondaryCategories: [GenerationEngine3AnnotationAndLabelPlanningDecisionCategory] = [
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
        ]
        for category in primarySecondaryCategories {
            XCTAssertEqual(decisionCollection.decisions(in: category).count, 0)
        }

        // Strategy must not attach placement / association result records.
        for decision in decisionCollection.ordered {
            XCTAssertNil(decision.labelPlacement)
            XCTAssertNil(decision.labelAssociation)
        }
    }
}
