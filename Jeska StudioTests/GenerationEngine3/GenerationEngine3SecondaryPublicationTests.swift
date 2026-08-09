//
//  GenerationEngine3SecondaryPublicationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Publication.
//  No Assembly, publicationReady, Export, rendering, or CAM mutation.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryPublicationTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPrimary {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
        let strategy: GenerationEngine3PublicationStrategy
        let primary: GenerationEngine3PrimaryPublication
        var decisionCollection: GenerationEngine3PublicationDecisionCollection
        let publicationPass: GenerationEngine3PublicationPassIdentity
    }

    private func makeRun(
        runID: String = "run-secondary-publication",
        artworkID: String = "artwork-secondary-publication",
        configID: String = "config-secondary-publication"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-publication"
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
        reference: String = "fixture-secondary-publication-1"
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
                detail: "Test fixture admission failed for Secondary Publication."
            )
        }
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-secondary-publication-1",
        constructionPassID: String = "construction-pass-secondary-publication-1",
        refinementPassID: String = "refinement-pass-secondary-publication-1",
        evaluationPassID: String = "evaluation-pass-secondary-publication-1",
        validationPassID: String = "validation-pass-secondary-publication-1",
        planningPassID: String = "planning-pass-secondary-publication-1",
        publicationPassID: String = "publication-pass-secondary-publication-1",
        reference: String = "fixture-secondary-publication-1",
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        strategyPolicy: GenerationEngine3PublicationStrategyPolicy = .default,
        primaryPolicy: GenerationEngine3PrimaryPublicationPolicy = .default,
        includePlanningDecisions: Bool = true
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
                "artwork-planning-pass-secondary-publication-1"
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
                detail: "Test fixture Publication Strategy failed for Secondary Publication."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: primaryPolicy,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Test fixture Primary Publication failed for Secondary Publication."
            )
        }

        return PreparedPrimary(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            strategy: strategy,
            primary: primary,
            decisionCollection: decisionCollection,
            publicationPass: publicationPass
        )
    }

    private func evaluateSecondary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: inout PreparedPrimary,
        policy: GenerationEngine3SecondaryPublicationPolicy = .default,
        publicationPass: GenerationEngine3PublicationPassIdentity? = nil,
        primary: GenerationEngine3PrimaryPublication? = nil,
        strategy: GenerationEngine3PublicationStrategy? = nil,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning? = nil,
        qualityValidation: GenerationEngine3QualityValidation? = nil,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation? = nil,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        regionModel: GenerationEngine3RegionModel? = nil,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation? = nil
    ) throws -> GenerationEngine3SecondaryPublicationResult {
        try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary ?? prepared.primary,
            strategy: strategy ?? prepared.strategy,
            annotationAndLabelPlanning: annotationAndLabelPlanning ?? prepared.annotationAndLabelPlanning,
            qualityValidation: qualityValidation ?? prepared.qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation ?? prepared.paintabilityEvaluation,
            refinedGeometry: refinedGeometry ?? prepared.refinedGeometry,
            regionModel: regionModel ?? prepared.regionModel,
            artworkRepresentation: artworkRepresentation ?? prepared.artworkRepresentation,
            policy: policy,
            publicationPassIdentity: publicationPass ?? prepared.publicationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision / catalogue

    func testSecondaryPublicationDecisionCreation() throws {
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
        let sourcePrimary = GenerationEngine3PublicationDecisionIdentifier(
            "primaryPublication.primaryPublicationComponentIntegrity.satisfied.0"
        )
        let framework = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier(
                "secondaryPublication.secondaryCrossComponentConsistency.pair.primaryPublicationEligibility.primaryPublicationCompleteness.componentConsistent.0"
            ),
            category: .publicationConsistency,
            confidence: .moderate,
            context: publicationContext,
            ordinal: 0,
            descriptor: "secondaryPublication.secondaryCrossComponentConsistency:pair.primaryPublicationEligibility.primaryPublicationCompleteness.componentConsistent:strategy",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: sourcePlanning
        )
        let decision = try GenerationEngine3SecondaryPublicationDecision(
            kind: .secondaryCrossComponentConsistency,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourcePrimaryDecisionIdentifier: sourcePrimary
        )

        XCTAssertEqual(decision.kind, .secondaryCrossComponentConsistency)
        XCTAssertEqual(decision.category, .publicationConsistency)
        XCTAssertEqual(decision.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(decision.sourcePrimaryDecisionIdentifier, sourcePrimary)
        XCTAssertEqual(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier, sourcePlanning)
        XCTAssertEqual(GenerationEngine3SecondaryPublicationDecision.owningDomain, .publication)
    }

    func testSecondaryPublicationDecisionRejectsMismatchedCategory() {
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
            identifier: GenerationEngine3PublicationDecisionIdentifier("secondary.mismatch.0"),
            category: .publicationEligibility,
            confidence: .strong,
            context: publicationContext,
            ordinal: 0,
            descriptor: "mismatch",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.0")
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryPublicationDecision(
                kind: .secondaryCrossComponentConsistency,
                decision: framework,
                sourceStrategyDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier(
                    "strategy.0"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3PublicationDecisionIdentifier(
                    "primary.0"
                )
            )
        )
    }

    func testSecondaryPublicationKindCatalogue() {
        let expected: [GenerationEngine3SecondaryPublicationKind] = [
            .secondaryCrossComponentConsistency,
            .secondaryCrossRepresentationConsistency,
            .secondaryPublicationLayoutRelationship,
            .secondaryProjectionCompatibility,
            .secondaryPackageConsistency,
            .secondaryAnnotationPublicationRelationship,
            .secondaryPublicationDependencyConsistency,
            .secondaryPublicationOrdering,
            .secondaryPublicationPriority,
            .secondaryPublicationReadiness,
            .secondaryPublicationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3SecondaryPublicationKind.allCases, expected)
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.relationshipDimensionKinds.count,
            7
        )

        for kind in GenerationEngine3SecondaryPublicationDecision.relationshipDimensionKinds {
            XCTAssertEqual(
                GenerationEngine3SecondaryPublicationDecision.category(for: kind),
                .publicationConsistency
            )
        }
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.category(for: .secondaryPublicationOrdering),
            .publicationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.category(for: .secondaryPublicationPriority),
            .publicationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.category(for: .secondaryPublicationReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.category(for: .secondaryPublicationConfidence),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3SecondaryPublicationDecision.supportedStrategyKinds,
            Set(GenerationEngine3PublicationStrategyKind.allCases)
        )
    }

    // MARK: - Happy path

    func testSecondaryEvaluatesComplementaryRelationships() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primaryBefore = prepared.primary
        let primaryConfidenceBefore = prepared.primary.publicationConfidence

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Publication")
        }

        XCTAssertFalse(secondary.isEmpty)
        XCTAssertTrue(
            secondary.secondaryDecisions.contains { $0.category == .publicationConsistency }
        )
        XCTAssertEqual(Set(secondary.kinds), Set(GenerationEngine3SecondaryPublicationKind.allCases))

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryPublication."))
            XCTAssertTrue(
                prepared.strategy.strategyDecisions
                    .map(\.identifier)
                    .contains(decision.sourceStrategyDecisionIdentifier)
            )
            XCTAssertTrue(
                primaryBefore.primaryDecisions
                    .map(\.identifier)
                    .contains(decision.sourcePrimaryDecisionIdentifier)
            )
        }

        XCTAssertEqual(secondary.publicationState, .coherent)
        XCTAssertNotEqual(secondary.publicationState, .publicationReady)
        XCTAssertEqual(secondary.primaryPublicationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(prepared.primary.publicationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
    }

    func testSecondaryRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3SecondaryPublicationPolicy(
            kinds: [
                .secondaryCrossRepresentationConsistency,
                .secondaryPublicationReadiness,
            ]
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: policy
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Publication with configured kinds")
        }

        XCTAssertEqual(
            Set(secondary.kinds),
            Set([
                GenerationEngine3SecondaryPublicationKind.secondaryCrossRepresentationConsistency,
                .secondaryPublicationReadiness,
            ])
        )
        XCTAssertFalse(secondary.kinds.contains(.secondaryPublicationOrdering))
    }

    func testSecondaryFollowsStrategyOrdering() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Publication")
        }

        let ordering = secondary.secondaryDecisions.filter { $0.kind == .secondaryPublicationOrdering }
        let strategyOrdering = prepared.strategy.strategyDecisions.filter {
            $0.kind == .publicationSequencing || $0.kind == .publicationOrder
        }
        XCTAssertEqual(ordering.count, strategyOrdering.count)
        XCTAssertEqual(
            ordering.map(\.sourceStrategyDecisionIdentifier),
            strategyOrdering.map(\.identifier)
        )
    }

    func testSecondaryPairCanonicalisationIsDeterministic() throws {
        var runA = makeRun(runID: "run-secondary-publication-pair-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-secondary-publication-pair"
        )
        let resultA = try evaluateSecondary(
            run: &runA,
            diagnostics: &diagnosticsA,
            prepared: &preparedA,
            policy: GenerationEngine3SecondaryPublicationPolicy(
                kinds: [
                    .secondaryCrossComponentConsistency,
                    .secondaryPublicationLayoutRelationship,
                ]
            )
        )

        var runB = makeRun(runID: "run-secondary-publication-pair-a")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-secondary-publication-pair"
        )
        let resultB = try evaluateSecondary(
            run: &runB,
            diagnostics: &diagnosticsB,
            prepared: &preparedB,
            policy: GenerationEngine3SecondaryPublicationPolicy(
                kinds: [
                    .secondaryCrossComponentConsistency,
                    .secondaryPublicationLayoutRelationship,
                ]
            )
        )

        guard case let .evaluated(secondaryA) = resultA,
              case let .evaluated(secondaryB) = resultB
        else {
            return XCTFail("Expected both Secondary pair evaluations to succeed")
        }

        let pairKinds: Set<GenerationEngine3SecondaryPublicationKind> = [
            .secondaryCrossComponentConsistency,
            .secondaryPublicationLayoutRelationship,
        ]
        let pairsA = secondaryA.secondaryDecisions.filter { pairKinds.contains($0.kind) }
        let pairsB = secondaryB.secondaryDecisions.filter { pairKinds.contains($0.kind) }

        XCTAssertFalse(pairsA.isEmpty)
        XCTAssertTrue(pairsA.allSatisfy { $0.descriptor.contains("pair.") })
        XCTAssertTrue(
            pairsA.allSatisfy {
                $0.descriptor.contains("pair.") || String(describing: $0.identifier).contains("pair.")
            }
        )

        for decision in pairsA {
            // Descriptor form: secondaryPublication.<kind>:<token>:<strategyDescriptor>
            let parts = decision.descriptor.split(separator: ":", maxSplits: 2).map(String.init)
            XCTAssertGreaterThanOrEqual(parts.count, 2)
            let tokenPart = parts.count >= 2 ? parts[1] : decision.descriptor
            XCTAssertTrue(tokenPart.hasPrefix("pair."), "Expected pair token, got \(tokenPart)")
            // No self-links: pair tokens order two distinct primary kinds.
            let components = tokenPart
                .replacingOccurrences(of: "pair.", with: "")
                .split(separator: ".")
                .map(String.init)
            XCTAssertGreaterThanOrEqual(components.count, 2)
            if components.count >= 2 {
                XCTAssertNotEqual(components[0], components[1], "Self-link pair token: \(tokenPart)")
            }
        }

        let relationshipKeys = pairsA.map { "\($0.kind.rawValue)|\($0.descriptor)" }
        XCTAssertEqual(relationshipKeys.count, Set(relationshipKeys).count)

        XCTAssertEqual(pairsA.map(\.descriptor), pairsB.map(\.descriptor))
        XCTAssertEqual(pairsA.map(\.identifier), pairsB.map(\.identifier))
        XCTAssertEqual(pairsA.map(\.confidence), pairsB.map(\.confidence))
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
        let collectionCountBefore = prepared.decisionCollection.count
        let primaryConfidenceBefore = prepared.primary.publicationConfidence
        let primaryStateBefore = prepared.primary.publicationState

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        XCTAssertTrue(result.isEvaluated)

        XCTAssertEqual(prepared.primary, primarySnapshot)
        XCTAssertEqual(prepared.primary.publicationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(prepared.primary.publicationState, primaryStateBefore)
        for (identifier, body) in primaryBodies {
            XCTAssertEqual(prepared.decisionCollection.decision(for: identifier), body)
        }
        XCTAssertGreaterThan(prepared.decisionCollection.count, collectionCountBefore)
    }

    // MARK: - Confidence

    func testSecondaryConfidenceIsConservativeAndDoesNotMutateUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            planningConfidence: .moderate
        )

        let primaryConfidence = prepared.primary.publicationConfidence
        let planningConfidence = prepared.annotationAndLabelPlanning.planningConfidence
        let strategyPlanningConfidence = prepared.strategy.planningConfidence

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Publication")
        }

        let expected = try GenerationEngine3SecondaryPublicationPolicy.publicationConfidence(
            from: secondary.secondaryDecisions
        )
        XCTAssertEqual(secondary.publicationConfidence, expected)
        XCTAssertEqual(secondary.primaryPublicationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.primary.publicationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.annotationAndLabelPlanning.planningConfidence, planningConfidence)
        XCTAssertEqual(prepared.strategy.planningConfidence, strategyPlanningConfidence)
    }

    // MARK: - Determinism

    func testSecondaryIsRepeatableAcrossFiveExecutions() throws {
        var snapshots: [GenerationEngine3SecondaryPublication] = []

        for _ in 0..<5 {
            var run = makeRun()
            var diagnostics = makeCollector(for: run)
            var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
            let result = try evaluateSecondary(
                run: &run,
                diagnostics: &diagnostics,
                prepared: &prepared
            )
            guard case let .evaluated(secondary) = result else {
                return XCTFail("Expected successful Secondary Publication on each execution")
            }
            snapshots.append(secondary)
        }

        let first = try XCTUnwrap(snapshots.first)
        for snapshot in snapshots.dropFirst() {
            XCTAssertEqual(snapshot, first)
            XCTAssertEqual(
                snapshot.secondaryDecisions.map(\.identifier),
                first.secondaryDecisions.map(\.identifier)
            )
            XCTAssertEqual(
                snapshot.secondaryDecisions.map(\.descriptor),
                first.secondaryDecisions.map(\.descriptor)
            )
            XCTAssertEqual(snapshot.publicationConfidence, first.publicationConfidence)
            XCTAssertEqual(snapshot.publicationState, first.publicationState)
            XCTAssertEqual(try roundTrip(snapshot), try roundTrip(first))
        }
    }

    // MARK: - Fail-closed

    func testSecondaryRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            planningConfidence: prepared.strategy.planningConfidence,
            planningState: prepared.strategy.planningState,
            strategyDecisions: []
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: emptyStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyPrimary = GenerationEngine3PrimaryPublication(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            planningPassIdentity: prepared.primary.planningPassIdentity,
            publicationPassIdentity: prepared.primary.publicationPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            planningConfidence: prepared.primary.planningConfidence,
            planningState: prepared.primary.planningState,
            publicationConfidence: .moderate,
            publicationState: .coherent,
            primaryDecisions: []
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            primary: emptyPrimary
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Primary")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsPrimaryThatClaimsPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let readyPrimary = GenerationEngine3PrimaryPublication(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            planningPassIdentity: prepared.primary.planningPassIdentity,
            publicationPassIdentity: prepared.primary.publicationPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            planningConfidence: prepared.primary.planningConfidence,
            planningState: prepared.primary.planningState,
            publicationConfidence: prepared.primary.publicationConfidence,
            publicationState: .publicationReady,
            primaryDecisions: prepared.primary.primaryDecisions
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            primary: readyPrimary
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Primary claims publicationReady")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("publicationReady"))
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsWrongPlanningState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let coherentPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: prepared.annotationAndLabelPlanning.context,
            decisions: prepared.annotationAndLabelPlanning.decisions,
            planningConfidence: prepared.annotationAndLabelPlanning.planningConfidence,
            planningState: .coherent
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            annotationAndLabelPlanning: coherentPlanning
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for wrong planning state")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsInsufficientPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let weakPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: prepared.annotationAndLabelPlanning.context,
            decisions: prepared.annotationAndLabelPlanning.decisions,
            planningConfidence: .weak,
            planningState: .planningReady
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            annotationAndLabelPlanning: weakPlanning
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for insufficient planning confidence")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMissingAuthority() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let emptyRegion = GenerationEngine3RegionModel(
            context: prepared.regionModel.context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            regionModel: emptyRegion
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing authority")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        var otherRun = makeRun(
            runID: "run-secondary-publication-other",
            artworkID: "artwork-secondary-publication",
            configID: "config-secondary-publication"
        )
        var otherDiagnostics = makeCollector(for: otherRun)
        try admit(
            &otherRun,
            diagnostics: &otherDiagnostics,
            reference: "fixture-secondary-publication-other"
        )
        let durableBefore = prepared.decisionCollection

        let result = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            annotationAndLabelPlanning: prepared.annotationAndLabelPlanning,
            qualityValidation: prepared.qualityValidation,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            publicationPassIdentity: prepared.publicationPass,
            into: &otherRun,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &otherDiagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for identity mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsRunMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: GenerationEngine3RunIdentity("run-secondary-publication-mismatched"),
            planningConfidence: prepared.strategy.planningConfidence,
            planningState: prepared.strategy.planningState,
            strategyDecisions: prepared.strategy.strategyDecisions
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for run mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsConfigurationMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-mismatched"),
            runIdentity: prepared.strategy.runIdentity,
            planningConfidence: prepared.strategy.planningConfidence,
            planningState: prepared.strategy.planningState,
            strategyDecisions: prepared.strategy.strategyDecisions
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for configuration mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsPassMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            publicationPass: GenerationEngine3PublicationPassIdentity("publication-pass-other")
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for pass mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsProvenanceMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched"),
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            planningConfidence: prepared.strategy.planningConfidence,
            planningState: prepared.strategy.planningState,
            strategyDecisions: prepared.strategy.strategyDecisions
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for provenance mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsLineageMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let mismatchedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-other"),
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            planningConfidence: prepared.strategy.planningConfidence,
            planningState: prepared.strategy.planningState,
            strategyDecisions: prepared.strategy.strategyDecisions
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: mismatchedStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for lineage mismatch")
        }
        XCTAssertEqual(error.kind, .ownershipViolation)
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
            policy: GenerationEngine3SecondaryPublicationPolicy(kinds: [])
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty policy kinds")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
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
            policy: GenerationEngine3SecondaryPublicationPolicy(
                kinds: [
                    .secondaryCrossComponentConsistency,
                    .secondaryCrossComponentConsistency,
                ]
            )
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for duplicate policy kinds")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsUnauthorizedStrategyKind() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            strategyPolicy: GenerationEngine3PublicationStrategyPolicy(
                kinds: [.publicationConfidence]
            ),
            primaryPolicy: GenerationEngine3PrimaryPublicationPolicy(
                kinds: [.primaryPublicationConfidence]
            )
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: GenerationEngine3SecondaryPublicationPolicy(
                kinds: [.secondaryPublicationOrdering]
            )
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for unauthorized Strategy kind")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("not Strategy-authorized") || error.detail.contains("ordering"))
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMissingPrimaryAnchor() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            primaryPolicy: GenerationEngine3PrimaryPublicationPolicy(
                kinds: [.primaryPublicationEligibility]
            )
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: GenerationEngine3SecondaryPublicationPolicy(
                kinds: [.secondaryCrossRepresentationConsistency]
            )
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Primary anchor")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("missing Primary") || error.detail.contains("anchor"))
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsContradictoryEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let contradictoryStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            planningPassIdentity: prepared.strategy.planningPassIdentity,
            publicationPassIdentity: prepared.strategy.publicationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            planningConfidence: .moderate,
            planningState: .planningReady,
            strategyDecisions: prepared.strategy.strategyDecisions
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            strategy: contradictoryStrategy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for contradictory Strategy/planning confidence")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(error.detail.contains("contradictory"))
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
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
            policy: GenerationEngine3SecondaryPublicationPolicy(kinds: [])
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
    }

    // MARK: - Diagnostics / boundary

    func testSecondaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )

        XCTAssertTrue(result.isEvaluated)
        XCTAssertTrue(
            diagnostics.records.contains {
                $0.severity == .info && $0.detail.contains("Secondary Publication complete")
            }
        )
    }

    func testSecondaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: GenerationEngine3SecondaryPublicationPolicy(kinds: [])
        )

        XCTAssertFalse(result.isEvaluated)
        XCTAssertTrue(
            diagnostics.records.contains {
                $0.severity == .error && $0.detail.contains("no secondary publication kinds")
            }
        )
    }

    func testSecondaryDoesNotProducePublicationReadyOrAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let primaryBodies = Dictionary(
            uniqueKeysWithValues: prepared.primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Publication")
        }

        XCTAssertNotEqual(secondary.publicationState, .publicationReady)
        XCTAssertTrue(
            secondary.publicationState == .coherent || secondary.publicationState == .incomplete
        )
        XCTAssertTrue(
            secondary.secondaryDecisions.contains { $0.category == .publicationConsistency }
        )
        XCTAssertNil(NSClassFromString("GenerationEngine3PublicationAssembler"))
        for (identifier, body) in primaryBodies {
            XCTAssertEqual(prepared.decisionCollection.decision(for: identifier), body)
        }
    }
}
