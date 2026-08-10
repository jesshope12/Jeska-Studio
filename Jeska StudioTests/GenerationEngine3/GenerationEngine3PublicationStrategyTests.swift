//
//  GenerationEngine3PublicationStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Publication Strategy.
//  No Primary / Secondary Publication, Assembly, publicationReady publication,
//  Export, rendering, or CAM mutation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PublicationStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedChain {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
        let publicationCollection: GenerationEngine3PublicationDecisionCollection
        let publicationPass: GenerationEngine3PublicationPassIdentity
    }

    private func makeRun(
        runID: String = "run-publication-strategy",
        artworkID: String = "artwork-publication-strategy",
        configID: String = "config-publication-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-publication-strategy"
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
        reference: String = "fixture-publication-strategy-1"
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
                detail: "Test fixture admission failed for Publication Strategy."
            )
        }
    }

    private func makeAdmittedChain(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-publication-strategy-1",
        constructionPassID: String = "construction-pass-publication-strategy-1",
        refinementPassID: String = "refinement-pass-publication-strategy-1",
        evaluationPassID: String = "evaluation-pass-publication-strategy-1",
        validationPassID: String = "validation-pass-publication-strategy-1",
        planningPassID: String = "planning-pass-publication-strategy-1",
        publicationPassID: String = "publication-pass-publication-strategy-1",
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includeGroupedPlanningDecisions: Bool = true,
        includePlanningDecisions: Bool = true
    ) throws -> AdmittedChain {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-publication-strategy-1"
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
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            validationContext: validationContext,
            planningPassIdentity: planningPass
        )
        var planningCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: planningContext
        )
        if includePlanningDecisions {
            if includeGroupedPlanningDecisions {
                try planningCollection.record(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                        "planning.annotationEligibility.0"
                    ),
                    category: .annotationEligibility,
                    confidence: .strong,
                    descriptor: "primaryAnnotationAndLabelPlanning.annotationEligibility:artwork",
                    sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                        "validation.overallCoherence.0"
                    )
                )
                try planningCollection.record(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                        "planning.labelAssociation.0"
                    ),
                    category: .labelAssociation,
                    confidence: .moderate,
                    descriptor: "primaryAnnotationAndLabelPlanning.labelAssociation:region-a",
                    sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                        "validation.regionCompleteness.0"
                    )
                )
            } else {
                try planningCollection.record(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.flat.0"),
                    category: .annotationEligibility,
                    confidence: .strong,
                    descriptor: "flat.annotationEligibility:token-0",
                    sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                        "validation.overallCoherence.0"
                    )
                )
            }
        }
        let annotationAndLabelPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: planningContext,
            decisions: planningCollection,
            planningConfidence: planningConfidence,
            planningState: planningState
        )

        let publicationPass = GenerationEngine3PublicationPassIdentity(publicationPassID)
        let publicationContext = GenerationEngine3PublicationDecisionContext(
            planningContext: planningContext,
            publicationPassIdentity: publicationPass
        )
        let publicationCollection = GenerationEngine3PublicationDecisionCollection(
            context: publicationContext
        )

        return AdmittedChain(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            publicationCollection: publicationCollection,
            publicationPass: publicationPass
        )
    }

    private func strategise(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        chain: AdmittedChain,
        policy: GenerationEngine3PublicationStrategyPolicy = .default,
        publicationPass: GenerationEngine3PublicationPassIdentity? = nil,
        decisionCollection: inout GenerationEngine3PublicationDecisionCollection,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning? = nil
    ) throws -> GenerationEngine3PublicationStrategyResult {
        try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: annotationAndLabelPlanning ?? chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            policy: policy,
            publicationPassIdentity: publicationPass ?? chain.publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func compactAuthority(
        for chain: AdmittedChain
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority {
        try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
            chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                sourceDomain: .labelPlanning,
                identity: GenerationEngine3LateStageCompactIdentityBinding(
                    artworkIdentity: chain.annotationAndLabelPlanning.context.artworkIdentity,
                    runIdentity: chain.annotationAndLabelPlanning.context.runIdentity,
                    sourceIdentity: chain.annotationAndLabelPlanning.context.sourceIdentity,
                    configurationIdentity: chain.annotationAndLabelPlanning.context.configurationIdentity
                ),
                passLineage: GenerationEngine3LateStageCompactPassLineage(
                    authoringPassIdentity: chain.artworkRepresentation.context.authoringPassIdentity,
                    constructionPassIdentity: chain.regionModel.context.constructionPassIdentity,
                    refinementPassIdentity: chain.refinedGeometry.context.refinementPassIdentity,
                    evaluationPassIdentity: chain.paintabilityEvaluation.context.evaluationPassIdentity,
                    validationPassIdentity: chain.qualityValidation.context.validationPassIdentity,
                    planningPassIdentity: chain.annotationAndLabelPlanning.context.planningPassIdentity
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

    func testPublicationStrategyDecisionCreation() throws {
        let publicationContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-1")
        )
        let sourcePlanning = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
            "planning.annotationEligibility.0"
        )
        let framework = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "publicationStrategy.publicationPriority.annotationEligibility.0"
            ),
            category: .publicationReadiness,
            confidence: .moderate,
            context: publicationContext,
            ordinal: 0,
            descriptor: "publicationStrategy.publicationPriority:annotationEligibility:planning.annotationEligibility.0",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning
        )
        let decision = try GenerationEngine3PublicationStrategyDecision(
            kind: .publicationPriority,
            decision: framework
        )

        XCTAssertEqual(decision.kind, .publicationPriority)
        XCTAssertEqual(decision.category, .publicationReadiness)
        XCTAssertEqual(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(GenerationEngine3PublicationStrategyDecision.owningDomain, .publication)
    }

    func testPublicationStrategyDecisionRejectsMismatchedCategory() {
        let publicationContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-1")
        )
        let framework = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-mismatch"),
            category: .publicationEligibility,
            confidence: .strong,
            context: publicationContext,
            ordinal: 0,
            descriptor: "mismatch",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PublicationStrategyDecision(
                kind: .publicationSequencing,
                decision: framework
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .publication)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPublicationStrategyDecisionRequiresAnnotationLineage() {
        let publicationContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-1")
        )
        let framework = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-no-lineage"),
            category: .publicationReadiness,
            confidence: .strong,
            context: publicationContext,
            ordinal: 0,
            descriptor: "no-lineage"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PublicationStrategyDecision(
                kind: .publicationSequencing,
                decision: framework
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPublicationStrategyKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyKind.allCases,
            [
                .publicationSequencing,
                .publicationPriority,
                .publicationOrder,
                .publicationReadiness,
                .publicationConfidence,
            ]
        )
    }

    func testPublicationStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyDecision.category(for: .publicationSequencing),
            .publicationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyDecision.category(for: .publicationPriority),
            .publicationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyDecision.category(for: .publicationOrder),
            .publicationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyDecision.category(for: .publicationReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyDecision.category(for: .publicationConfidence),
            .confidence
        )
    }

    // MARK: - Admission / success

    func testPublicationCompactAuthorityProducesExactlyFiveDeterministicAnchorProposals() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let sourceBefore = chain.annotationAndLabelPlanning
        let compact = try compactAuthority(for: chain)
        let proposals = try (0..<5).map { _ in
            try GenerationEngine3PublicationStrategyPolicy.default.proposals(from: compact)
        }
        let first = try XCTUnwrap(proposals.first)
        XCTAssertEqual(first.count, 5)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3PublicationStrategyKind.allCases)
        XCTAssertTrue(proposals.dropFirst().allSatisfy { $0 == first })
        guard case let .labelPlanning(_, anchorIdentifier) =
            compact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected Annotation finding-first anchor")
        }
        XCTAssertEqual(
            Set(first.map(\.sourceAnnotationAndLabelPlanningDecisionIdentifier)),
            Set([anchorIdentifier])
        )
        XCTAssertEqual(chain.annotationAndLabelPlanning, sourceBefore)
    }

    func testPublicationStrategistRejectsMissingCompactAuthorityWithoutFallback() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisions = chain.publicationCollection
        let result = try GenerationEngine3PublicationStrategist.strategise(
            compactAuthority: nil,
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            publicationPassIdentity: chain.publicationPass,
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

    func testPublicationStrategistRejectsInvalidCompactIntegrityReference() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let valid = try compactAuthority(for: chain)
        guard case let .labelPlanning(_, anchorIdentifier) =
            valid.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected Annotation finding-first anchor")
        }
        let invalid =
            try GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority(
                strategy: valid.strategy,
                integrityDecisionIdentifierSet:
                    GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet(
                        orderedDecisionIdentifiers: [
                            anchorIdentifier,
                            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                                "unresolved-planning"
                            ),
                        ]
                    ),
                evidence: valid.evidence
            )
        var decisions = chain.publicationCollection
        let result = try GenerationEngine3PublicationStrategist.strategise(
            compactAuthority: invalid,
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            publicationPassIdentity: chain.publicationPass,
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

    func testPublicationStrategistTransformsPlanningReadyIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.planningState, .planningReady)
        XCTAssertEqual(strategy.planningConfidence, .strong)
        XCTAssertEqual(strategy.publicationPassIdentity, chain.publicationPass)
        XCTAssertEqual(
            strategy.planningPassIdentity,
            chain.annotationAndLabelPlanning.context.planningPassIdentity
        )
        XCTAssertFalse(decisionCollection.isEmpty)
        XCTAssertEqual(decisionCollection.count, strategy.count)
        XCTAssertTrue(
            strategy.strategyDecisions.allSatisfy {
                $0.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil
            }
        )
        XCTAssertTrue(
            strategy.strategyDecisions.allSatisfy {
                $0.descriptor.hasPrefix("publicationStrategy.")
            }
        )
    }

    func testPublicationStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection
        let policy = GenerationEngine3PublicationStrategyPolicy(
            kinds: [.publicationConfidence, .publicationReadiness]
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy with configured kinds")
        }

        XCTAssertEqual(Set(strategy.kinds), [.publicationConfidence, .publicationReadiness])
        XCTAssertEqual(strategy.count, 2)
    }

    func testPublicationStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        let kinds = Set(strategy.kinds)
        XCTAssertTrue(kinds.contains(.publicationSequencing))
        XCTAssertTrue(kinds.contains(.publicationPriority))
        XCTAssertTrue(kinds.contains(.publicationOrder))
        XCTAssertTrue(kinds.contains(.publicationReadiness))
        XCTAssertTrue(kinds.contains(.publicationConfidence))
        XCTAssertEqual(strategy.count, 5)
        for kind in GenerationEngine3PublicationStrategyKind.allCases {
            XCTAssertEqual(strategy.kinds.filter { $0 == kind }.count, 1)
        }

        let readiness = strategy.strategyDecisions.first { $0.kind == .publicationReadiness }
        XCTAssertTrue(readiness?.descriptor.contains("readyForPrimaryPublication") == true)
        XCTAssertFalse(readiness?.descriptor.contains("publicationReady") == true)
    }

    // MARK: - Fail-closed admission

    func testPublicationStrategistRejectsEmptyAnnotationAndLabelPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, includePlanningDecisions: false)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Annotation & Label Planning")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonPlanningReadyAnnotationAndLabelPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, planningState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-planningReady Annotation & Label Planning")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsWeakPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, planningConfidence: .weak)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak planning confidence")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsAmbiguousPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, planningConfidence: .ambiguous)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for ambiguous planning confidence")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsConflictingPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, planningConfidence: .conflicting)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for conflicting planning confidence")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyGeometry = try GenerationEngine3RefinedGeometry(
            context: chain.refinedGeometry.context,
            decisions: GenerationEngine3GeometryRefinementDecisionCollection(
                context: chain.refinedGeometry.context
            ),
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var decisionCollection = chain.publicationCollection

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: emptyGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            publicationPassIdentity: chain.publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Refined Geometry")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonEvaluationReadyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, refinementState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluationReady Refined Geometry")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRegion = try GenerationEngine3RegionModel(
            context: chain.regionModel.context,
            decisions: GenerationEngine3RegionConstructionDecisionCollection(
                context: chain.regionModel.context
            ),
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        var decisionCollection = chain.publicationCollection

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: emptyRegion,
            artworkRepresentation: chain.artworkRepresentation,
            publicationPassIdentity: chain.publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonRefinementReadyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, constructionState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-refinementReady Region Model")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsEmptyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: chain.paintabilityEvaluation.context,
            decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection(
                context: chain.paintabilityEvaluation.context
            ),
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        var decisionCollection = chain.publicationCollection

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: emptyEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            publicationPassIdentity: chain.publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Paintability Evaluation")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, evaluationState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validationReady Paintability Evaluation")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRepresentation = try GenerationEngine3ArtworkRepresentation(
            context: chain.artworkRepresentation.context,
            decisions: GenerationEngine3AuthoringDecisionCollection(
                context: chain.artworkRepresentation.context
            ),
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        var decisionCollection = chain.publicationCollection

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: chain.annotationAndLabelPlanning,
            qualityValidation: chain.qualityValidation,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: emptyRepresentation,
            publicationPassIdentity: chain.publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonConstructionReadyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, authoringState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-constructionReady Artwork Representation")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsNonValidationReadyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, validationState: .coherent)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validationReady Quality Validation")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsMissingProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Intentionally do not admit — missing Source Identity.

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
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            validationContext: validationContext,
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-missing")
        )
        var planningCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: planningContext
        )
        try planningCollection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.missing.0"),
            category: .annotationEligibility,
            confidence: .strong,
            descriptor: "planning.annotationEligibility:missing",
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation.missing.0"
            )
        )
        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: planningContext,
            decisions: planningCollection,
            planningConfidence: .strong,
            planningState: .planningReady
        )
        let publicationPass = GenerationEngine3PublicationPassIdentity("publication-pass-missing")
        var decisionCollection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: planningContext,
                publicationPassIdentity: publicationPass
            )
        )

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: planning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: representation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing provenance")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsMissingLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignPublicationContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: chain.publicationCollection.context.artworkIdentity,
            runIdentity: chain.publicationCollection.context.runIdentity,
            sourceIdentity: chain.publicationCollection.context.sourceIdentity,
            configurationIdentity: chain.publicationCollection.context.configurationIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-foreign"),
            constructionPassIdentity: chain.publicationCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.publicationCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.publicationCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.publicationCollection.context.validationPassIdentity,
            planningPassIdentity: chain.publicationCollection.context.planningPassIdentity,
            publicationPassIdentity: chain.publicationPass
        )
        var decisionCollection = GenerationEngine3PublicationDecisionCollection(
            context: foreignPublicationContext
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

    func testPublicationStrategistRejectsConfigurationMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: chain.publicationCollection.context.artworkIdentity,
            runIdentity: chain.publicationCollection.context.runIdentity,
            sourceIdentity: chain.publicationCollection.context.sourceIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-foreign"),
            authoringPassIdentity: chain.publicationCollection.context.authoringPassIdentity,
            constructionPassIdentity: chain.publicationCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.publicationCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.publicationCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.publicationCollection.context.validationPassIdentity,
            planningPassIdentity: chain.publicationCollection.context.planningPassIdentity,
            publicationPassIdentity: chain.publicationPass
        )
        var decisionCollection = GenerationEngine3PublicationDecisionCollection(context: foreignContext)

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

    func testPublicationStrategistRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let foreignContext = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: chain.publicationCollection.context.artworkIdentity,
            runIdentity: chain.publicationCollection.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-foreign"),
            configurationIdentity: chain.publicationCollection.context.configurationIdentity,
            authoringPassIdentity: chain.publicationCollection.context.authoringPassIdentity,
            constructionPassIdentity: chain.publicationCollection.context.constructionPassIdentity,
            refinementPassIdentity: chain.publicationCollection.context.refinementPassIdentity,
            evaluationPassIdentity: chain.publicationCollection.context.evaluationPassIdentity,
            validationPassIdentity: chain.publicationCollection.context.validationPassIdentity,
            planningPassIdentity: chain.publicationCollection.context.planningPassIdentity,
            publicationPassIdentity: chain.publicationPass
        )
        var decisionCollection = GenerationEngine3PublicationDecisionCollection(context: foreignContext)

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

    func testPublicationStrategistRejectsMismatchedPublicationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            publicationPass: GenerationEngine3PublicationPassIdentity("publication-pass-foreign"),
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched publication pass")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPublicationStrategistRejectsDuplicateStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection
        let policy = GenerationEngine3PublicationStrategyPolicy(
            kinds: [.publicationConfidence, .publicationConfidence]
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

    func testPublicationStrategistRejectsEmptyStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection
        let policy = GenerationEngine3PublicationStrategyPolicy(kinds: [])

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

    // MARK: - Lineage / ordering / working collection

    func testPublicationDecisionsPreserveCompletedGenerationLineage() throws {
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
            planningPassID: "planning-pass-lineage",
            publicationPassID: "publication-pass-lineage"
        )
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        XCTAssertEqual(
            strategy.authoringPassIdentity,
            GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        )
        XCTAssertEqual(
            strategy.constructionPassIdentity,
            GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        )
        XCTAssertEqual(
            strategy.refinementPassIdentity,
            GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
        )
        XCTAssertEqual(
            strategy.evaluationPassIdentity,
            GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
        )
        XCTAssertEqual(
            strategy.validationPassIdentity,
            GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
        )
        XCTAssertEqual(
            strategy.planningPassIdentity,
            GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
        )
        XCTAssertEqual(
            strategy.publicationPassIdentity,
            GenerationEngine3PublicationPassIdentity("publication-pass-lineage")
        )

        let first = try XCTUnwrap(strategy.strategyDecisions.first)
        XCTAssertNotNil(first.sourceAnnotationAndLabelPlanningDecisionIdentifier)
        XCTAssertTrue(
            decisionCollection.context.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-lineage")
            )
        )
    }

    func testPublicationStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        let ordered = strategy.strategyDecisions.map(\.ordinal)
        XCTAssertEqual(ordered, ordered.sorted())
        XCTAssertEqual(
            decisionCollection.ordered.map(\.identifier),
            strategy.strategyDecisions.map(\.identifier)
        )
    }

    func testPublicationStrategyWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection
        try decisionCollection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("pre-existing.decision"),
            category: .publicationEligibility,
            confidence: .strong,
            descriptor: "pre-existing",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.pre")
        )
        let countBefore = decisionCollection.count
        let identifiersBefore = decisionCollection.ordered.map(\.identifier)

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: GenerationEngine3PublicationStrategyPolicy(kinds: []),
            decisionCollection: &decisionCollection
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection")
        }
        XCTAssertEqual(decisionCollection.count, countBefore)
        XCTAssertEqual(decisionCollection.ordered.map(\.identifier), identifiersBefore)
    }

    func testPublicationStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case .strategised = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        XCTAssertTrue(
            run.diagnostics.contains {
                $0.domain == .publication && $0.detail.contains("Publication Strategy complete")
            }
        )
    }

    func testPublicationStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, planningState: .incomplete)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection")
        }

        XCTAssertTrue(
            run.diagnostics.contains {
                $0.domain == .publication && $0.severity == .error
            }
        )
    }

    // MARK: - Repeatability / confidence / readiness

    func testPublicationStrategyIsRepeatableAcrossFiveExecutions() throws {
        var strategies: [GenerationEngine3PublicationStrategy] = []

        for index in 0..<5 {
            var run = makeRun(runID: "run-publication-strategy-\(index)")
            var diagnostics = makeCollector(for: run)
            try admit(
                &run,
                diagnostics: &diagnostics,
                reference: "fixture-publication-strategy-repeat"
            )
            let chain = try makeAdmittedChain(
                for: run,
                authoringPassID: "authoring-pass-repeat",
                constructionPassID: "construction-pass-repeat",
                refinementPassID: "refinement-pass-repeat",
                evaluationPassID: "evaluation-pass-repeat",
                validationPassID: "validation-pass-repeat",
                planningPassID: "planning-pass-repeat",
                publicationPassID: "publication-pass-repeat"
            )
            var decisions = chain.publicationCollection

            let result = try strategise(
                run: &run,
                diagnostics: &diagnostics,
                chain: chain,
                decisionCollection: &decisions
            )

            guard case let .strategised(strategy) = result else {
                return XCTFail("Expected successful Publication Strategy on iteration \(index)")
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
            XCTAssertEqual(strategy.planningConfidence, first.planningConfidence)
            XCTAssertEqual(strategy.planningState, first.planningState)
            XCTAssertEqual(strategy.authoringPassIdentity, first.authoringPassIdentity)
            XCTAssertEqual(strategy.constructionPassIdentity, first.constructionPassIdentity)
            XCTAssertEqual(strategy.refinementPassIdentity, first.refinementPassIdentity)
            XCTAssertEqual(strategy.evaluationPassIdentity, first.evaluationPassIdentity)
            XCTAssertEqual(strategy.validationPassIdentity, first.validationPassIdentity)
            XCTAssertEqual(strategy.planningPassIdentity, first.planningPassIdentity)
            XCTAssertEqual(strategy.publicationPassIdentity, first.publicationPassIdentity)
        }

        XCTAssertEqual(
            try roundTrip(first.strategyDecisions.map(\.descriptor)),
            first.strategyDecisions.map(\.descriptor)
        )
    }

    func testPublicationConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.publicationConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .strong,
                planningState: .planningReady
            ),
            "readyForPrimaryPublication"
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .moderate,
                planningState: .planningReady
            ),
            "readyForPrimaryPublication"
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .weak,
                planningState: .planningReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .ambiguous,
                planningState: .planningReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .strong,
                planningState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3PublicationStrategyPolicy.readinessToken(
                for: .strong,
                planningState: .incomplete
            ),
            "incomplete"
        )
    }

    // MARK: - Non-mutation / boundary

    func testPublicationStrategyDoesNotMutateUpstreamOrPublishPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection
        let planningBefore = chain.annotationAndLabelPlanning
        let qualityBefore = chain.qualityValidation
        let paintabilityBefore = chain.paintabilityEvaluation
        let geometryBefore = chain.refinedGeometry
        let regionBefore = chain.regionModel
        let representationBefore = chain.artworkRepresentation
        let lifecycleBefore = run.lifecycleStage
        let planningConfidenceBefore = chain.annotationAndLabelPlanning.planningConfidence

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        XCTAssertEqual(GenerationEngine3PublicationStrategy.owningDomain, .publication)
        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(chain.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(chain.qualityValidation, qualityBefore)
        XCTAssertEqual(chain.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(chain.refinedGeometry, geometryBefore)
        XCTAssertEqual(chain.regionModel, regionBefore)
        XCTAssertEqual(chain.artworkRepresentation, representationBefore)
        XCTAssertEqual(chain.annotationAndLabelPlanning.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        let readiness = strategy.strategyDecisions.first { $0.kind == .publicationReadiness }
        XCTAssertNotNil(readiness)
        XCTAssertTrue(readiness?.descriptor.contains("readyForPrimaryPublication") == true)
        XCTAssertFalse(readiness?.descriptor.contains("publicationReady") == true)
        XCTAssertFalse(readiness?.descriptor.contains("planningReady") == true)

        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PublicationStrategy.self),
            ObjectIdentifier(GenerationEngine3Publication.self)
        )
    }

    func testStrategyDoesNotProducePrimaryOrSecondaryPublicationCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.publicationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case .strategised = result else {
            return XCTFail("Expected successful Publication Strategy")
        }

        let primarySecondaryCategories: [GenerationEngine3PublicationDecisionCategory] = [
            .publicationEligibility,
            .publicationCompleteness,
            .publicationStructure,
            .publicationConsistency,
            .publicationProjectionReadiness,
            .publicationComponentIntegrity,
            .publicationRepresentationIntegrity,
            .publicationOrdering,
            .publicationPriority,
        ]
        for category in primarySecondaryCategories {
            XCTAssertEqual(decisionCollection.decisions(in: category).count, 0)
        }

        for decision in decisionCollection.ordered {
            XCTAssertTrue(
                decision.category == .publicationReadiness || decision.category == .confidence
            )
        }
    }
}
