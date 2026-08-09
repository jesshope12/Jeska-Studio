//
//  GenerationEngine3PrimaryPublicationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Publication.
//  No Secondary, Assembly, publicationReady publication, Export, rendering,
//  or CAM mutation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryPublicationTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedBundle {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
        let strategy: GenerationEngine3PublicationStrategy
        var decisionCollection: GenerationEngine3PublicationDecisionCollection
        let publicationPass: GenerationEngine3PublicationPassIdentity
    }

    private func makeRun(
        runID: String = "run-primary-publication",
        artworkID: String = "artwork-primary-publication",
        configID: String = "config-primary-publication"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-publication"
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
        reference: String = "fixture-primary-publication-1"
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
                detail: "Test fixture admission failed for Primary Publication."
            )
        }
    }

    private func prepareStrategyBundle(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-primary-publication-1",
        constructionPassID: String = "construction-pass-primary-publication-1",
        refinementPassID: String = "refinement-pass-primary-publication-1",
        evaluationPassID: String = "evaluation-pass-primary-publication-1",
        validationPassID: String = "validation-pass-primary-publication-1",
        planningPassID: String = "planning-pass-primary-publication-1",
        publicationPassID: String = "publication-pass-primary-publication-1",
        reference: String = "fixture-primary-publication-1",
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        strategyPolicy: GenerationEngine3PublicationStrategyPolicy = .default,
        includePlanningDecisions: Bool = true
    ) throws -> AdmittedBundle {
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
                "artwork-planning-pass-primary-publication-1"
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
                labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                    regionIdentityDescriptor: "region-a",
                    labelIdentityDescriptor: "1",
                    colourIdentityDescriptor: "palette-a"
                ),
                sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                    "validation.regionCompleteness.0"
                )
            )
            try planningCollection.record(
                identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "planning.labelPlacement.0"
                ),
                category: .labelPlacement,
                confidence: .moderate,
                descriptor: "primaryAnnotationAndLabelPlanning.labelPlacement:region-a",
                labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                    regionIdentityDescriptor: "region-a",
                    labelIdentityDescriptor: "1",
                    colourIdentityDescriptor: "palette-a"
                ),
                labelPlacement: GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
                    status: .planned,
                    positionDescriptor: "region-interior:region-a",
                    orientationDescriptor: "upright",
                    rationaleDescriptor: "primary-direct-region-placement",
                    confidence: .moderate
                ),
                sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                    "validation.regionCompleteness.0"
                )
            )
        }
        let annotationAndLabelPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: planningContext,
            decisions: planningCollection,
            planningConfidence: planningConfidence,
            planningState: planningState
        )

        let publicationPass = GenerationEngine3PublicationPassIdentity(publicationPassID)
        var decisionCollection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: planningContext,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: strategyPolicy,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Test fixture Publication Strategy failed for Primary Publication."
            )
        }

        return AdmittedBundle(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            strategy: strategy,
            decisionCollection: decisionCollection,
            publicationPass: publicationPass
        )
    }

    private func evaluatePrimary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        bundle: inout AdmittedBundle,
        policy: GenerationEngine3PrimaryPublicationPolicy = .default,
        publicationPass: GenerationEngine3PublicationPassIdentity? = nil,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning? = nil,
        strategy: GenerationEngine3PublicationStrategy? = nil
    ) throws -> GenerationEngine3PrimaryPublicationResult {
        try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy ?? bundle.strategy,
            annotationAndLabelPlanning: annotationAndLabelPlanning ?? bundle.annotationAndLabelPlanning,
            qualityValidation: bundle.qualityValidation,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            refinedGeometry: bundle.refinedGeometry,
            regionModel: bundle.regionModel,
            artworkRepresentation: bundle.artworkRepresentation,
            policy: policy,
            publicationPassIdentity: publicationPass ?? bundle.publicationPass,
            into: &run,
            decisionCollection: &bundle.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision creation

    func testPrimaryPublicationDecisionCreation() throws {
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
        let sourceStrategy = GenerationEngine3PublicationDecisionIdentifier(
            "publicationStrategy.publicationReadiness.readyForPrimaryPublication.0"
        )
        let framework = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "primaryPublication.primaryPublicationEligibility.satisfied.0"
            ),
            category: .publicationEligibility,
            confidence: .moderate,
            context: publicationContext,
            ordinal: 0,
            descriptor: "primaryPublication.primaryPublicationEligibility:satisfied:strategy",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning
        )
        let decision = try GenerationEngine3PrimaryPublicationDecision(
            kind: .primaryPublicationEligibility,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(decision.kind, .primaryPublicationEligibility)
        XCTAssertEqual(decision.category, .publicationEligibility)
        XCTAssertEqual(decision.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(GenerationEngine3PrimaryPublicationDecision.owningDomain, .publication)
    }

    func testPrimaryPublicationDecisionRejectsMismatchedCategory() {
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
            identifier: GenerationEngine3PublicationDecisionIdentifier("primary.mismatch.0"),
            category: .publicationCompleteness,
            confidence: .strong,
            context: publicationContext,
            ordinal: 0,
            descriptor: "mismatch",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.0")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryPublicationDecision(
                kind: .primaryPublicationEligibility,
                decision: framework,
                sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier(
                    "strategy.0"
                )
            )
        )
    }

    func testPrimaryPublicationKindCatalogue() {
        let expected: [GenerationEngine3PrimaryPublicationKind] = [
            .primaryPublicationEligibility,
            .primaryPublicationCompleteness,
            .primaryPublicationStructure,
            .primaryPublicationRepresentationIntegrity,
            .primaryPublicationComponentIntegrity,
            .primaryPublicationProjectionReadiness,
            .primaryPublicationOrdering,
            .primaryPublicationPriority,
            .primaryPublicationReadiness,
            .primaryPublicationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryPublicationKind.allCases, expected)
        XCTAssertEqual(
            GenerationEngine3PrimaryPublicationDecision.publicationDimensionKinds.count,
            6
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryPublicationDecision.supportedStrategyKinds,
            Set(GenerationEngine3PublicationStrategyKind.allCases)
        )
    }

    // MARK: - Happy path / dimensions

    func testPrimaryPublisherEvaluatesPublicationDimensions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication")
        }

        XCTAssertFalse(primary.isEmpty)
        XCTAssertEqual(Set(primary.kinds), Set(GenerationEngine3PrimaryPublicationKind.allCases))
        XCTAssertEqual(primary.publicationState, .coherent)
        XCTAssertNotEqual(primary.publicationState, .publicationReady)
        XCTAssertEqual(primary.planningState, .planningReady)
        XCTAssertEqual(primary.planningPassIdentity, bundle.annotationAndLabelPlanning.context.planningPassIdentity)
        XCTAssertEqual(primary.publicationPassIdentity, bundle.publicationPass)
        XCTAssertEqual(primary.authoringPassIdentity, bundle.artworkRepresentation.context.authoringPassIdentity)
        XCTAssertEqual(primary.constructionPassIdentity, bundle.regionModel.context.constructionPassIdentity)
        XCTAssertEqual(primary.refinementPassIdentity, bundle.refinedGeometry.context.refinementPassIdentity)
        XCTAssertEqual(primary.evaluationPassIdentity, bundle.paintabilityEvaluation.context.evaluationPassIdentity)
        XCTAssertEqual(primary.validationPassIdentity, bundle.qualityValidation.context.validationPassIdentity)

        for kind in GenerationEngine3PrimaryPublicationDecision.publicationDimensionKinds {
            let decisions = primary.primaryDecisions.filter { $0.kind == kind }
            XCTAssertEqual(decisions.count, 1, "Expected one decision for \(kind.rawValue)")
            XCTAssertTrue(decisions[0].descriptor.contains("satisfied"))
            XCTAssertEqual(
                decisions[0].category,
                GenerationEngine3PrimaryPublicationDecision.category(for: kind)
            )
        }

        for decision in primary.primaryDecisions {
            XCTAssertTrue(
                bundle.strategy.strategyDecisions
                    .map(\.identifier)
                    .contains(decision.sourceStrategyDecisionIdentifier)
            )
            XCTAssertNotNil(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier)
        }

        XCTAssertTrue(
            primary.primaryDecisions.contains { $0.kind == .primaryPublicationOrdering }
        )
        XCTAssertTrue(
            primary.primaryDecisions.contains { $0.kind == .primaryPublicationPriority }
        )
        XCTAssertTrue(
            primary.primaryDecisions.contains { $0.kind == .primaryPublicationReadiness }
        )
        XCTAssertTrue(
            primary.primaryDecisions.contains { $0.kind == .primaryPublicationConfidence }
        )
    }

    func testPrimaryPublisherRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryPublicationPolicy(
            kinds: [
                .primaryPublicationEligibility,
                .primaryPublicationProjectionReadiness,
            ]
        )

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication with configured kinds")
        }

        XCTAssertEqual(
            Set(primary.kinds),
            Set([
                GenerationEngine3PrimaryPublicationKind.primaryPublicationEligibility,
                .primaryPublicationProjectionReadiness,
            ])
        )
    }

    func testPrimaryPreservesStrategyDecisionsInCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let strategyIDsBefore = Set(bundle.strategy.strategyDecisions.map(\.identifier))
        let collectionCountBefore = bundle.decisionCollection.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication")
        }

        let collectionIDs = Set(bundle.decisionCollection.ordered.map(\.identifier))
        XCTAssertTrue(strategyIDsBefore.isSubset(of: collectionIDs))
        XCTAssertEqual(
            bundle.decisionCollection.count,
            collectionCountBefore + primary.count
        )
    }

    func testPrimaryFollowsStrategyOrdering() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication")
        }

        let ordering = primary.primaryDecisions.filter { $0.kind == .primaryPublicationOrdering }
        let strategyOrdering = bundle.strategy.strategyDecisions.filter {
            $0.kind == .publicationSequencing || $0.kind == .publicationOrder
        }
        XCTAssertEqual(ordering.count, strategyOrdering.count)
        XCTAssertEqual(
            ordering.map(\.sourceStrategyDecisionIdentifier),
            strategyOrdering.map(\.identifier)
        )
    }

    // MARK: - Confidence

    func testPrimaryConfidenceIsWeakestAndDoesNotUpgradeUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            planningConfidence: .moderate
        )
        let planningConfidenceBefore = bundle.annotationAndLabelPlanning.planningConfidence
        let strategyConfidenceBefore = bundle.strategy.planningConfidence

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication")
        }

        let expected = try GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(
            from: primary.primaryDecisions
        )
        XCTAssertEqual(primary.publicationConfidence, expected)
        XCTAssertEqual(bundle.annotationAndLabelPlanning.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(bundle.strategy.planningConfidence, strategyConfidenceBefore)
        XCTAssertEqual(
            GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(from: .moderate),
            .moderate
        )
        XCTAssertNotEqual(primary.publicationConfidence, .strong)
    }

    // MARK: - Admission / fail-closed

    func testPrimaryRejectsWhenStrategyEmpty() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let emptyStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: bundle.strategy.planningConfidence,
            planningState: bundle.strategy.planningState,
            strategyDecisions: []
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: emptyStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsRejectedStrategyGrounding() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let rejectedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: .strong,
            planningState: .incomplete,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: rejectedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for Strategy not grounded in planningReady")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsIncompleteStrategyMissingRequiredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            strategyPolicy: GenerationEngine3PublicationStrategyPolicy(
                kinds: [.publicationConfidence]
            )
        )
        let durableBefore = bundle.decisionCollection
        let policy = GenerationEngine3PrimaryPublicationPolicy(
            kinds: [
                .primaryPublicationOrdering,
                .primaryPublicationConfidence,
            ]
        )

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for incomplete Strategy missing ordering kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("missing Publication Strategy Decision"))
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMissingPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let emptyPlanning = GenerationEngine3AnnotationAndLabelPlanning(
            context: bundle.annotationAndLabelPlanning.context,
            planningConfidence: .strong,
            planningState: .planningReady
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            annotationAndLabelPlanning: emptyPlanning
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing planning")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsWrongPlanningState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let coherentPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: bundle.annotationAndLabelPlanning.context,
            decisions: bundle.annotationAndLabelPlanning.decisions,
            planningConfidence: .strong,
            planningState: .coherent
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            annotationAndLabelPlanning: coherentPlanning
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for wrong planning state")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsInsufficientPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let weakPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: bundle.annotationAndLabelPlanning.context,
            decisions: bundle.annotationAndLabelPlanning.decisions,
            planningConfidence: .weak,
            planningState: .planningReady
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            annotationAndLabelPlanning: weakPlanning
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for insufficient planning confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMissingAuthority() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let emptyRegion = GenerationEngine3RegionModel(
            context: bundle.regionModel.context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: emptyRegion,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: bundle.qualityValidation,
            annotationAndLabelPlanning: bundle.annotationAndLabelPlanning,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            publicationPass: bundle.publicationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing authority")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsLifecycleMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        // Fresh run shares fixture identities but remains lifecycle `.sourced`.
        let sourcedRun = makeRun()
        XCTAssertEqual(sourcedRun.lifecycleStage, .sourced)

        let error = GenerationEngine3PrimaryPublicationPolicy.default.evaluateEligibility(
            strategy: bundle.strategy,
            annotationAndLabelPlanning: bundle.annotationAndLabelPlanning,
            qualityValidation: bundle.qualityValidation,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            refinedGeometry: bundle.refinedGeometry,
            regionModel: bundle.regionModel,
            artworkRepresentation: bundle.artworkRepresentation,
            publicationContext: bundle.decisionCollection.context,
            against: sourcedRun
        )

        XCTAssertNotNil(error)
        XCTAssertEqual(error?.kind, .missingRequiredFacet)
        XCTAssertTrue(error?.detail.contains("admitted Generation Run") == true)
    }

    func testPrimaryRejectsIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        var otherRun = makeRun(
            runID: "run-primary-publication-other",
            artworkID: "artwork-primary-publication",
            configID: "config-primary-publication"
        )
        var otherDiagnostics = makeCollector(for: otherRun)
        try admit(&otherRun, diagnostics: &otherDiagnostics, reference: "fixture-primary-publication-other")
        let durableBefore = bundle.decisionCollection

        let result = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: bundle.strategy,
            annotationAndLabelPlanning: bundle.annotationAndLabelPlanning,
            qualityValidation: bundle.qualityValidation,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            refinedGeometry: bundle.refinedGeometry,
            regionModel: bundle.regionModel,
            artworkRepresentation: bundle.artworkRepresentation,
            publicationPassIdentity: bundle.publicationPass,
            into: &otherRun,
            decisionCollection: &bundle.decisionCollection,
            diagnostics: &otherDiagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsRunMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: GenerationEngine3RunIdentity("run-primary-publication-mismatched"),
            planningConfidence: bundle.strategy.planningConfidence,
            planningState: bundle.strategy.planningState,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for run mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsConfigurationMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-mismatched"),
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: bundle.strategy.planningConfidence,
            planningState: bundle.strategy.planningState,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for configuration mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsPassMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            publicationPass: GenerationEngine3PublicationPassIdentity("publication-pass-other")
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for pass mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsProvenanceMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched"),
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: bundle.strategy.planningConfidence,
            planningState: bundle.strategy.planningState,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for provenance mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsLineageMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-other"),
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: bundle.strategy.planningConfidence,
            planningState: bundle.strategy.planningState,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for lineage mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyPolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: GenerationEngine3PrimaryPublicationPolicy(kinds: [])
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty policy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsDuplicatePolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: GenerationEngine3PrimaryPublicationPolicy(
                kinds: [
                    .primaryPublicationEligibility,
                    .primaryPublicationEligibility,
                ]
            )
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for duplicate policy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMissingStrategyDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            strategyPolicy: GenerationEngine3PublicationStrategyPolicy(
                kinds: [.publicationSequencing, .publicationOrder, .publicationPriority]
            )
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: GenerationEngine3PrimaryPublicationPolicy(
                kinds: [.primaryPublicationReadiness]
            )
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Strategy readiness decision")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("missing Publication Strategy Decision"))
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsUnsupportedStrategyKindsCatalogueInvariant() {
        XCTAssertEqual(
            GenerationEngine3PrimaryPublicationDecision.supportedStrategyKinds,
            Set(GenerationEngine3PublicationStrategyKind.allCases)
        )
        // Primary rejects any Strategy kind outside supportedStrategyKinds during admission.
        // With the current closed Strategy catalogue, every known kind is supported.
        XCTAssertTrue(
            GenerationEngine3PrimaryPublicationDecision.supportedStrategyKinds.contains(
                .publicationReadiness
            )
        )
    }

    func testPrimaryRejectsContradictoryEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let contradictoryStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            publicationPassIdentity: bundle.strategy.publicationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            planningConfidence: .moderate,
            planningState: .planningReady,
            strategyDecisions: bundle.strategy.strategyDecisions
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            strategy: contradictoryStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for contradictory Strategy/planning confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("contradictory"))
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    // MARK: - Working collection / diagnostics / non-mutation

    func testPrimaryWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let durableBefore = bundle.decisionCollection
        let strategyBefore = bundle.strategy

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: GenerationEngine3PrimaryPublicationPolicy(kinds: [])
        )

        XCTAssertTrue(result.isEvaluated == false)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
        XCTAssertEqual(bundle.strategy, strategyBefore)
    }

    func testPrimaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        XCTAssertTrue(result.isEvaluated)
        XCTAssertTrue(
            diagnostics.records.contains {
                $0.severity == .info && $0.detail.contains("Primary Publication complete")
            }
        )
    }

    func testPrimaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: GenerationEngine3PrimaryPublicationPolicy(kinds: [])
        )

        XCTAssertFalse(result.isEvaluated)
        XCTAssertTrue(
            diagnostics.records.contains {
                $0.severity == .error && $0.detail.contains("no primary publication kinds")
            }
        )
    }

    func testPrimaryDoesNotMutateUpstreamAuthoritiesOrStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance
        let strategyBefore = bundle.strategy
        let planningBefore = bundle.annotationAndLabelPlanning
        let qualityBefore = bundle.qualityValidation
        let paintabilityBefore = bundle.paintabilityEvaluation
        let geometryBefore = bundle.refinedGeometry
        let regionBefore = bundle.regionModel
        let artworkBefore = bundle.artworkRepresentation

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        XCTAssertTrue(result.isEvaluated)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(bundle.strategy, strategyBefore)
        XCTAssertEqual(bundle.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(bundle.qualityValidation, qualityBefore)
        XCTAssertEqual(bundle.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(bundle.refinedGeometry, geometryBefore)
        XCTAssertEqual(bundle.regionModel, regionBefore)
        XCTAssertEqual(bundle.artworkRepresentation, artworkBefore)
    }

    func testPrimaryDoesNotProducePublicationReadyOrSecondary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Publication")
        }

        XCTAssertNotEqual(primary.publicationState, .publicationReady)
        XCTAssertTrue(
            primary.publicationState == .coherent || primary.publicationState == .incomplete
        )
        XCTAssertFalse(
            primary.primaryDecisions.contains { $0.category == .publicationConsistency }
        )
        XCTAssertNil(
            NSClassFromString("GenerationEngine3SecondaryPublication")
        )
        XCTAssertNil(
            NSClassFromString("GenerationEngine3PublicationAssembler")
        )
    }

    // MARK: - Determinism

    func testPrimaryPublicationIsRepeatableAcrossFiveExecutions() throws {
        var snapshots: [GenerationEngine3PrimaryPublication] = []
        var collectionSnapshots: [[GenerationEngine3PublicationDecision]] = []

        for _ in 0..<5 {
            var run = makeRun()
            var diagnostics = makeCollector(for: run)
            var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
            let result = try evaluatePrimary(
                run: &run,
                diagnostics: &diagnostics,
                bundle: &bundle
            )
            guard case let .evaluated(primary) = result else {
                return XCTFail("Expected successful Primary Publication on each execution")
            }
            snapshots.append(primary)
            collectionSnapshots.append(bundle.decisionCollection.ordered)
        }

        let first = try XCTUnwrap(snapshots.first)
        for snapshot in snapshots.dropFirst() {
            XCTAssertEqual(snapshot, first)
            XCTAssertEqual(snapshot.primaryDecisions.map(\.identifier), first.primaryDecisions.map(\.identifier))
            XCTAssertEqual(snapshot.primaryDecisions.map(\.descriptor), first.primaryDecisions.map(\.descriptor))
            XCTAssertEqual(snapshot.primaryDecisions.map(\.confidence), first.primaryDecisions.map(\.confidence))
            XCTAssertEqual(
                snapshot.primaryDecisions.map(\.sourceStrategyDecisionIdentifier),
                first.primaryDecisions.map(\.sourceStrategyDecisionIdentifier)
            )
            XCTAssertEqual(snapshot.publicationConfidence, first.publicationConfidence)
            XCTAssertEqual(snapshot.publicationState, first.publicationState)
            XCTAssertEqual(try roundTrip(snapshot), try roundTrip(first))
        }

        let firstCollection = try XCTUnwrap(collectionSnapshots.first)
        for collection in collectionSnapshots.dropFirst() {
            XCTAssertEqual(collection, firstCollection)
        }
    }
}
