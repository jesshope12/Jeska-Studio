//
//  GenerationEngine3PublicationAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Publication Assembly.
//  No Export, rendering, CAM publication readiness writes, or Domain Validation.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PublicationAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPipeline {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
        let strategy: GenerationEngine3PublicationStrategy
        let primary: GenerationEngine3PrimaryPublication
        let secondary: GenerationEngine3SecondaryPublication
        let decisionCollection: GenerationEngine3PublicationDecisionCollection
        let publicationPass: GenerationEngine3PublicationPassIdentity
    }

    private func makeRun(
        runID: String = "run-publication-assembly",
        artworkID: String = "artwork-publication-assembly",
        configID: String = "config-publication-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-publication-assembly"
                )
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func preparePipeline(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-publication-assembly-1",
        constructionPassID: String = "construction-pass-publication-assembly-1",
        refinementPassID: String = "refinement-pass-publication-assembly-1",
        evaluationPassID: String = "evaluation-pass-publication-assembly-1",
        validationPassID: String = "validation-pass-publication-assembly-1",
        planningPassID: String = "planning-pass-publication-assembly-1",
        publicationPassID: String = "publication-pass-publication-assembly-1",
        reference: String = "fixture-publication-assembly-1",
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady
    ) throws -> PreparedPipeline {
        if run.lifecycleStage == .sourced {
            let admission = try GenerationEngine3SourceAdmission.admit(
                descriptor: GenerationEngine3SourceDescriptor(
                    sourceReference: reference,
                    sourceKind: .rasterImage
                ),
                into: &run,
                diagnostics: &diagnostics
            )
            guard case .admitted = admission else {
                throw GenerationEngine3ContractError(
                    domain: .import,
                    kind: .admissionRejected,
                    detail: "Test fixture admission failed for Publication Assembly."
                )
            }
        }

        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-publication-assembly-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        var authoringDecisions = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringDecisions.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.preservation.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:mass-a"
        )
        try authoringDecisions.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
            category: .detail,
            confidence: .moderate,
            descriptor: "authoring.detail:essential-a"
        )
        let artworkRepresentation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringDecisions,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        var constructionDecisions = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionDecisions.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.regionIdentity.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:region-a",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.preservation.0"
            )
        )
        try constructionDecisions.record(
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
            decisions: constructionDecisions,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        var refinementDecisions = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementDecisions.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.regionIdentity.0"
            )
        )
        try refinementDecisions.record(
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
            decisions: refinementDecisions,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )

        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        var evaluationDecisions = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationDecisions.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionUsability.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "primaryPaintabilityEvaluation.regionUsability:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )
        try evaluationDecisions.record(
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
            decisions: evaluationDecisions,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            validationPassIdentity: validationPass
        )
        var validationDecisions = GenerationEngine3QualityValidationDecisionCollection(
            context: validationContext
        )
        try validationDecisions.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.overallCoherence.0"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "primaryQualityValidation.overallCoherence:artwork",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )
        try validationDecisions.record(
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
            decisions: validationDecisions,
            validationConfidence: .strong,
            validationState: .validationReady
        )

        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            validationContext: validationContext,
            planningPassIdentity: planningPass
        )
        var planningDecisions = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: planningContext
        )
        try planningDecisions.record(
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
        try planningDecisions.record(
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
        try planningDecisions.record(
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
        let annotationAndLabelPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: planningContext,
            decisions: planningDecisions,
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
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Test fixture Publication Strategy failed for Publication Assembly."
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
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Test fixture Primary Publication failed for Publication Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary,
            strategy: strategy,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Test fixture Secondary Publication failed for Publication Assembly."
            )
        }

        return PreparedPipeline(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            annotationAndLabelPlanning: annotationAndLabelPlanning,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            decisionCollection: decisionCollection,
            publicationPass: publicationPass
        )
    }

    private func assemble(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: PreparedPipeline,
        strategy: GenerationEngine3PublicationStrategy? = nil,
        primary: GenerationEngine3PrimaryPublication? = nil,
        secondary: GenerationEngine3SecondaryPublication? = nil,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning? = nil,
        qualityValidation: GenerationEngine3QualityValidation? = nil,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation? = nil,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        regionModel: GenerationEngine3RegionModel? = nil,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation? = nil,
        policy: GenerationEngine3PublicationAssemblyPolicy = .default,
        publicationPass: GenerationEngine3PublicationPassIdentity? = nil,
        decisionCollection: GenerationEngine3PublicationDecisionCollection? = nil
    ) throws -> GenerationEngine3PublicationAssemblyResult {
        try GenerationEngine3PublicationAssembler.assemble(
            strategy: strategy ?? prepared.strategy,
            primary: primary ?? prepared.primary,
            secondary: secondary ?? prepared.secondary,
            annotationAndLabelPlanning: annotationAndLabelPlanning ?? prepared.annotationAndLabelPlanning,
            qualityValidation: qualityValidation ?? prepared.qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation ?? prepared.paintabilityEvaluation,
            refinedGeometry: refinedGeometry ?? prepared.refinedGeometry,
            regionModel: regionModel ?? prepared.regionModel,
            artworkRepresentation: artworkRepresentation ?? prepared.artworkRepresentation,
            policy: policy,
            publicationPassIdentity: publicationPass ?? prepared.publicationPass,
            into: &run,
            decisionCollection: decisionCollection ?? prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func assertRejected(
        _ result: GenerationEngine3PublicationAssemblyResult,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard case .rejected = result else {
            return XCTFail("Expected fail-closed Publication Assembly rejection", file: file, line: line)
        }
        XCTAssertNil(result.assembly, file: file, line: line)
    }

    private func emptyStrategy(
        from value: GenerationEngine3PublicationStrategy
    ) -> GenerationEngine3PublicationStrategy {
        GenerationEngine3PublicationStrategy(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            publicationPassIdentity: value.publicationPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            planningConfidence: value.planningConfidence,
            planningState: value.planningState,
            strategyDecisions: []
        )
    }

    private func replacingPrimary(
        _ value: GenerationEngine3PrimaryPublication,
        confidence: GenerationEngine3PublicationConfidence? = nil,
        state: GenerationEngine3PublicationState? = nil,
        decisions: [GenerationEngine3PrimaryPublicationDecision]? = nil
    ) -> GenerationEngine3PrimaryPublication {
        GenerationEngine3PrimaryPublication(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            publicationPassIdentity: value.publicationPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            planningConfidence: value.planningConfidence,
            planningState: value.planningState,
            publicationConfidence: confidence ?? value.publicationConfidence,
            publicationState: state ?? value.publicationState,
            primaryDecisions: decisions ?? value.primaryDecisions
        )
    }

    private func replacingSecondary(
        _ value: GenerationEngine3SecondaryPublication,
        primaryConfidence: GenerationEngine3PublicationConfidence? = nil,
        confidence: GenerationEngine3PublicationConfidence? = nil,
        state: GenerationEngine3PublicationState? = nil,
        decisions: [GenerationEngine3SecondaryPublicationDecision]? = nil
    ) -> GenerationEngine3SecondaryPublication {
        GenerationEngine3SecondaryPublication(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            publicationPassIdentity: value.publicationPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            planningConfidence: value.planningConfidence,
            planningState: value.planningState,
            primaryPublicationConfidence: primaryConfidence ?? value.primaryPublicationConfidence,
            publicationConfidence: confidence ?? value.publicationConfidence,
            publicationState: state ?? value.publicationState,
            secondaryDecisions: decisions ?? value.secondaryDecisions
        )
    }

    // MARK: - Catalogue

    func testAssemblyLineageKindCatalogueAndClassification() {
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyLineageKind.allCases,
            [
                .publicationStrategy,
                .primaryPublication,
                .secondaryPublication,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyLineageKind.publicationDomainLineages,
            GenerationEngine3PublicationAssemblyLineageKind.allCases
        )
    }

    func testAssemblyLineageGroupRejectsDescriptorClassificationMismatch() {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-1"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-1")
        )
        let primaryDecision = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier("decision-1"),
            category: .publicationEligibility,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "primaryPublication.primaryPublicationEligibility:artwork:eligible",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.0")
        )

        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyLineageKind.classifying(primaryDecision),
            .primaryPublication
        )
        XCTAssertThrowsError(
            try GenerationEngine3PublicationAssemblyLineageGroup(
                kind: .publicationStrategy,
                decisions: [primaryDecision]
            )
        )
    }

    // MARK: - Successful assembly

    func testAssemblerProducesExactlyThreeOrderedLineageGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Publication Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .publicationStrategy,
            .primaryPublication,
            .secondaryPublication,
        ])
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertTrue(assembly.lineageGroups.allSatisfy { !$0.isEmpty })
        XCTAssertEqual(assembly.decisionCount, prepared.decisionCollection.count)
        XCTAssertEqual(assembly.publicationState, .publicationReady)
        XCTAssertFalse(assembly.publication.isEmpty)
    }

    func testAssemblerUsesDeterministicStrategyPrimarySecondaryOrder() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful assembly")
        }
        let expected = prepared.strategy.decisions + prepared.primary.decisions + prepared.secondary.decisions
        XCTAssertEqual(assembly.orderedDecisions.map(\.identifier), expected.map(\.identifier))
    }

    func testExactReconciliationPreservesStrategyPrimarySecondaryIDsBodiesAndOrder() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(
            assembly.lineageGroups[0].decisions.map(\.identifier),
            prepared.strategy.decisions.map(\.identifier)
        )
        XCTAssertEqual(assembly.lineageGroups[0].decisions, prepared.strategy.decisions)
        XCTAssertEqual(
            assembly.lineageGroups[1].decisions.map(\.identifier),
            prepared.primary.decisions.map(\.identifier)
        )
        XCTAssertEqual(assembly.lineageGroups[1].decisions, prepared.primary.decisions)
        XCTAssertEqual(
            assembly.lineageGroups[2].decisions.map(\.identifier),
            prepared.secondary.decisions.map(\.identifier)
        )
        XCTAssertEqual(assembly.lineageGroups[2].decisions, prepared.secondary.decisions)
    }

    func testAssemblerCreatesNoDecisionsAndPreservesEveryDecisionField() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)
        XCTAssertEqual(
            Set(assembly.orderedDecisions.map(\.identifier)),
            Set(prepared.decisionCollection.ordered.map(\.identifier))
        )
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.decisionCollection.decision(for: decision.identifier))
            XCTAssertEqual(decision, source)
            XCTAssertEqual(decision.identifier, source.identifier)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.descriptor, source.descriptor)
            XCTAssertEqual(decision.confidence, source.confidence)
            XCTAssertEqual(decision.context, source.context)
            XCTAssertEqual(
                decision.sourceAnnotationAndLabelPlanningDecisionIdentifier,
                source.sourceAnnotationAndLabelPlanningDecisionIdentifier
            )
            XCTAssertEqual(
                decision.sourceQualityValidationDecisionIdentifier,
                source.sourceQualityValidationDecisionIdentifier
            )
        }
    }

    func testAssemblerPreservesStrategyPrimaryAndSecondaryUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        XCTAssertNotNil(result.assembly)
        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)
    }

    // MARK: - Confidence / readiness

    func testAssemblyUsesWeakestConfidenceAndMapsEveryConfidenceToState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)
        let expected = try GenerationEngine3PublicationAssemblyPolicy.publicationConfidence(
            from: prepared.decisionCollection.ordered
        )
        XCTAssertEqual(assembly.publicationConfidence, expected)
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: .strong),
            .publicationReady
        )
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: .moderate),
            .publicationReady
        )
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: .conflicting),
            .incomplete
        )
        XCTAssertThrowsError(
            try GenerationEngine3PublicationAssemblyPolicy.publicationConfidence(from: [])
        )
    }

    func testAssemblyAloneOwnsPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        XCTAssertNotEqual(prepared.primary.publicationState, .publicationReady)
        XCTAssertNotEqual(prepared.secondary.publicationState, .publicationReady)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)
        XCTAssertEqual(assembly.publicationState, .publicationReady)
        XCTAssertEqual(assembly.publication.publicationState, .publicationReady)
        XCTAssertNotEqual(prepared.primary.publicationState, .publicationReady)
        XCTAssertNotEqual(prepared.secondary.publicationState, .publicationReady)
        XCTAssertNotEqual(prepared.primary.publicationConfidence, .conflicting)
        XCTAssertEqual(prepared.annotationAndLabelPlanning.planningConfidence, .strong)
    }

    func testUpstreamConfidenceUnchangedAfterAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let strategyConfidence = prepared.strategy.planningConfidence
        let primaryConfidence = prepared.primary.publicationConfidence
        let secondaryConfidence = prepared.secondary.publicationConfidence
        let planningConfidence = prepared.annotationAndLabelPlanning.planningConfidence
        let qvConfidence = prepared.qualityValidation.validationConfidence
        let peConfidence = prepared.paintabilityEvaluation.evaluationConfidence
        let geometryConfidence = prepared.refinedGeometry.refinementConfidence

        XCTAssertTrue(try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared).isAssembled)
        XCTAssertEqual(prepared.strategy.planningConfidence, strategyConfidence)
        XCTAssertEqual(prepared.primary.publicationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.secondary.publicationConfidence, secondaryConfidence)
        XCTAssertEqual(prepared.annotationAndLabelPlanning.planningConfidence, planningConfidence)
        XCTAssertEqual(prepared.qualityValidation.validationConfidence, qvConfidence)
        XCTAssertEqual(prepared.paintabilityEvaluation.evaluationConfidence, peConfidence)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, geometryConfidence)
    }

    // MARK: - Provenance

    func testAssemblyPreservesFullAuthorityIdentityAndPassLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.sourceIdentity, prepared.strategy.sourceIdentity)
        XCTAssertEqual(assembly.authoringPassIdentity, prepared.artworkRepresentation.context.authoringPassIdentity)
        XCTAssertEqual(assembly.constructionPassIdentity, prepared.regionModel.context.constructionPassIdentity)
        XCTAssertEqual(assembly.refinementPassIdentity, prepared.refinedGeometry.context.refinementPassIdentity)
        XCTAssertEqual(assembly.evaluationPassIdentity, prepared.paintabilityEvaluation.context.evaluationPassIdentity)
        XCTAssertEqual(assembly.validationPassIdentity, prepared.qualityValidation.context.validationPassIdentity)
        XCTAssertEqual(assembly.planningPassIdentity, prepared.annotationAndLabelPlanning.context.planningPassIdentity)
        XCTAssertEqual(assembly.publicationPassIdentity, prepared.publicationPass)
        XCTAssertTrue(
            assembly.publication.preservesArtworkRepresentationLineage(
                of: prepared.artworkRepresentation.context.authoringPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.publication.preservesRegionModelLineage(
                of: prepared.regionModel.context.constructionPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.publication.preservesRefinedGeometryLineage(
                of: prepared.refinedGeometry.context.refinementPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.publication.preservesPaintabilityEvaluationLineage(
                of: prepared.paintabilityEvaluation.context.evaluationPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.publication.preservesQualityValidationLineage(
                of: prepared.qualityValidation.context.validationPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.publication.preservesAnnotationAndLabelPlanningLineage(
                of: prepared.annotationAndLabelPlanning.context.planningPassIdentity
            )
        )
        XCTAssertTrue(assembly.publication.belongs(to: prepared.publicationPass))
    }

    func testDescriptorNamespacesRemainStageIsolated() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertTrue(assembly.lineageGroups[0].decisions.allSatisfy {
            $0.descriptor.hasPrefix("publicationStrategy.")
        })
        XCTAssertTrue(assembly.lineageGroups[1].decisions.allSatisfy {
            $0.descriptor.hasPrefix("primaryPublication.")
        })
        XCTAssertTrue(assembly.lineageGroups[2].decisions.allSatisfy {
            $0.descriptor.hasPrefix("secondaryPublication.")
        })
        XCTAssertFalse(assembly.orderedDecisions.contains {
            $0.descriptor.hasPrefix("publicationStrategy.") == false
                && $0.descriptor.hasPrefix("primaryPublication.") == false
                && $0.descriptor.hasPrefix("secondaryPublication.") == false
        })
    }

    // MARK: - Fail closed

    func testAssemblerRejectsEmptyStrategyPrimaryAndSecondaryWithoutPartialOutput() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)

        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            strategy: emptyStrategy(from: prepared.strategy)
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            primary: replacingPrimary(prepared.primary, decisions: [])
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, decisions: [])
        ))
    }

    func testAssemblerRejectsWrongPublicationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            publicationPass: GenerationEngine3PublicationPassIdentity("publication-pass-wrong")
        ))
    }

    func testAssemblerRejectsMissingOrNonPlanningReadyAnnotation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let coherentPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: prepared.annotationAndLabelPlanning.context,
            decisions: prepared.annotationAndLabelPlanning.decisions,
            planningConfidence: prepared.annotationAndLabelPlanning.planningConfidence,
            planningState: .coherent
        )
        let emptyPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: prepared.annotationAndLabelPlanning.context,
            decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
                context: prepared.annotationAndLabelPlanning.context
            ),
            planningConfidence: .strong,
            planningState: .planningReady
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            annotationAndLabelPlanning: coherentPlanning
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            annotationAndLabelPlanning: emptyPlanning
        ))
    }

    func testAssemblerRejectsNonValidationReadyQualityValidationAndPaintability() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let coherentQV = try GenerationEngine3QualityValidation(
            context: prepared.qualityValidation.context,
            decisions: prepared.qualityValidation.decisions,
            validationConfidence: prepared.qualityValidation.validationConfidence,
            validationState: .coherent
        )
        let coherentPE = try GenerationEngine3PaintabilityEvaluation(
            context: prepared.paintabilityEvaluation.context,
            decisions: prepared.paintabilityEvaluation.decisions,
            evaluationConfidence: prepared.paintabilityEvaluation.evaluationConfidence,
            evaluationState: .coherent
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            qualityValidation: coherentQV
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            paintabilityEvaluation: coherentPE
        ))
    }

    func testAssemblerRejectsWrongGeometryState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let coherentGeometry = try GenerationEngine3RefinedGeometry(
            context: prepared.refinedGeometry.context,
            decisions: prepared.refinedGeometry.decisions,
            refinementConfidence: prepared.refinedGeometry.refinementConfidence,
            refinementState: .coherent
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            refinedGeometry: coherentGeometry
        ))
    }

    func testAssemblerRejectsEmptyRegionAndArtworkAuthorities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let emptyRegion = try GenerationEngine3RegionModel(
            context: prepared.regionModel.context,
            decisions: GenerationEngine3RegionConstructionDecisionCollection(
                context: prepared.regionModel.context
            ),
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let emptyArtwork = try GenerationEngine3ArtworkRepresentation(
            context: prepared.artworkRepresentation.context,
            decisions: GenerationEngine3AuthoringDecisionCollection(
                context: prepared.artworkRepresentation.context
            ),
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            regionModel: emptyRegion
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            artworkRepresentation: emptyArtwork
        ))
    }

    func testAssemblerRejectsForeignSourceAuthority() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        var foreignRun = makeRun(
            runID: "run-publication-assembly-foreign",
            artworkID: "artwork-publication-assembly-foreign",
            configID: "config-publication-assembly-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try preparePipeline(
            into: &foreignRun,
            diagnostics: &foreignDiagnostics,
            reference: "fixture-publication-assembly-foreign"
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            annotationAndLabelPlanning: foreign.annotationAndLabelPlanning
        ))
    }

    func testAssemblerRejectsEmptyDuplicateAndMalformedPolicyLineages() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let empty = GenerationEngine3PublicationAssemblyPolicy(includedLineages: [])
        let duplicate = GenerationEngine3PublicationAssemblyPolicy(
            includedLineages: [
                .publicationStrategy,
                .primaryPublication,
                .primaryPublication,
                .secondaryPublication,
            ]
        )
        let missingRequired = GenerationEngine3PublicationAssemblyPolicy(
            includedLineages: [.publicationStrategy],
            requiredLineages: [.secondaryPublication]
        )
        assertRejected(try assemble(
            run: &run, diagnostics: &diagnostics, prepared: prepared, policy: empty
        ))
        assertRejected(try assemble(
            run: &run, diagnostics: &diagnostics, prepared: prepared, policy: duplicate
        ))
        assertRejected(try assemble(
            run: &run, diagnostics: &diagnostics, prepared: prepared, policy: missingRequired
        ))
    }

    func testAssemblerRejectsUnrelatedDescriptorAndBodyMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let original = try XCTUnwrap(prepared.strategy.strategyDecisions.first)
        let unrelatedBody = GenerationEngine3PublicationDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "unrelatedPublicationSubsystem.decision",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                original.sourceAnnotationAndLabelPlanningDecisionIdentifier,
            sourceQualityValidationDecisionIdentifier:
                original.sourceQualityValidationDecisionIdentifier
        )
        let malformedWrapped = try GenerationEngine3PublicationStrategyDecision(
            kind: original.kind,
            decision: unrelatedBody
        )
        let malformedStrategy = GenerationEngine3PublicationStrategy(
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
            strategyDecisions: [malformedWrapped] + Array(prepared.strategy.strategyDecisions.dropFirst())
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            strategy: malformedStrategy
        ))

        var bodyMismatch = GenerationEngine3PublicationDecisionCollection(
            context: prepared.decisionCollection.context
        )
        for decision in prepared.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                let changed = GenerationEngine3PublicationDecision(
                    identifier: decision.identifier,
                    category: decision.category,
                    confidence: decision.confidence,
                    context: decision.context,
                    ordinal: decision.ordinal,
                    descriptor: decision.descriptor + ":changed",
                    sourceAnnotationAndLabelPlanningDecisionIdentifier:
                        decision.sourceAnnotationAndLabelPlanningDecisionIdentifier,
                    sourceQualityValidationDecisionIdentifier:
                        decision.sourceQualityValidationDecisionIdentifier
                )
                try bodyMismatch.append(changed)
            } else {
                try bodyMismatch.append(decision)
            }
        }
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            decisionCollection: bodyMismatch
        ))
    }

    func testAssemblerRejectsIncompleteMissingAndExtraCollectionDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        var incomplete = GenerationEngine3PublicationDecisionCollection(
            context: prepared.decisionCollection.context
        )
        for decision in prepared.decisionCollection.ordered.dropLast() {
            try incomplete.append(decision)
        }
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            decisionCollection: incomplete
        ))

        var extra = prepared.decisionCollection
        let authoritativeExtra = GenerationEngine3PublicationDecision(
            identifier: GenerationEngine3PublicationDecisionIdentifier("strategy.extra.999"),
            category: prepared.strategy.decisions[0].category,
            confidence: .moderate,
            context: extra.context,
            ordinal: UInt64(extra.count + 100),
            descriptor: "publicationStrategy.extra:authoritative",
            sourceAnnotationAndLabelPlanningDecisionIdentifier: prepared.strategy.decisions[0]
                .sourceAnnotationAndLabelPlanningDecisionIdentifier
        )
        try extra.append(authoritativeExtra)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            decisionCollection: extra
        ))
        XCTAssertThrowsError(try extra.append(authoritativeExtra))
    }

    func testAssemblerRejectsCollectionOrderMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let reorderedStrategy = GenerationEngine3PublicationStrategy(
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
            strategyDecisions: Array(prepared.strategy.strategyDecisions.reversed())
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            strategy: reorderedStrategy
        ))
    }

    func testAssemblerRejectsInvalidPrimaryAndSecondaryConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            primary: replacingPrimary(prepared.primary, confidence: .conflicting)
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, confidence: .conflicting)
        ))
    }

    func testAssemblerRejectsSecondaryPrimaryConfidenceMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let mismatched: GenerationEngine3PublicationConfidence =
            prepared.primary.publicationConfidence == .strong ? .weak : .strong
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, primaryConfidence: mismatched)
        ))
    }

    func testAssemblerRejectsEarlyPublicationReadyClaims() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            primary: replacingPrimary(prepared.primary, state: .publicationReady)
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, state: .publicationReady)
        ))
    }

    // MARK: - Mutation / diagnostics / boundary / determinism

    func testAssemblerMutatesNoInputsCollectionOrCanonicalArtwork() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary
        let planningBefore = prepared.annotationAndLabelPlanning
        let qvBefore = prepared.qualityValidation
        let peBefore = prepared.paintabilityEvaluation
        let geometryBefore = prepared.refinedGeometry
        let regionBefore = prepared.regionModel
        let artworkBefore = prepared.artworkRepresentation
        let collectionBefore = prepared.decisionCollection
        let camBefore = run.canonicalArtwork
        let lifecycleBefore = run.lifecycleStage
        let provenanceBefore = run.provenance

        XCTAssertTrue(try assemble(
            run: &run, diagnostics: &diagnostics, prepared: prepared
        ).isAssembled)
        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)
        XCTAssertEqual(prepared.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(prepared.qualityValidation, qvBefore)
        XCTAssertEqual(prepared.paintabilityEvaluation, peBefore)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.regionModel, regionBefore)
        XCTAssertEqual(prepared.artworkRepresentation, artworkBefore)
        XCTAssertEqual(prepared.decisionCollection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork, camBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
    }

    func testRejectionHasNoPartialOutputMutatesNoInputsAndRecordsDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let collectionBefore = prepared.decisionCollection
        let camBefore = run.canonicalArtwork
        let before = run.diagnostics.count

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            publicationPass: GenerationEngine3PublicationPassIdentity("wrong-pass")
        )
        assertRejected(result)
        XCTAssertEqual(prepared.decisionCollection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork, camBefore)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(run.diagnostics.contains { $0.severity == .error })
    }

    func testAssemblyPerformsNoExportRenderingOrCAMPublicationWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let bodiesBefore = prepared.decisionCollection.ordered
        let facetsBefore = run.canonicalArtwork.facets
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.orderedDecisions, bodiesBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(assembly.decisionCount, bodiesBefore.count)
        XCTAssertTrue(assembly.orderedDecisions.allSatisfy {
            GenerationEngine3PublicationAssemblyLineageKind.classifying($0) != nil
        })
    }

    func testAssemblerRecordsSuccessDiagnostic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        XCTAssertTrue(result.isAssembled)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(
            run.diagnostics.contains {
                $0.detail.contains("Publication assembled")
            }
        )
    }

    func testAssemblyIsRepeatableAcrossFiveExecutions() throws {
        var referenceDescriptors: [String]?
        var referenceKinds: [GenerationEngine3PublicationAssemblyLineageKind]?
        var referenceConfidence: GenerationEngine3PublicationConfidence?
        var referenceState: GenerationEngine3PublicationState?
        var referenceIDs: [GenerationEngine3PublicationDecisionIdentifier]?

        for iteration in 0..<5 {
            var run = makeRun(runID: "run-publication-assembly-repeat-\(iteration)")
            var diagnostics = makeCollector(for: run)
            let prepared = try preparePipeline(
                into: &run,
                diagnostics: &diagnostics,
                reference: "fixture-publication-assembly-repeat-\(iteration)"
            )
            let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
            let assembly = try XCTUnwrap(result.assembly)
            if let referenceDescriptors {
                XCTAssertEqual(assembly.orderedDecisions.map(\.descriptor), referenceDescriptors)
                XCTAssertEqual(assembly.orderedDecisions.map(\.identifier), referenceIDs)
                XCTAssertEqual(assembly.kinds, referenceKinds)
                XCTAssertEqual(assembly.publicationConfidence, referenceConfidence)
                XCTAssertEqual(assembly.publicationState, referenceState)
            } else {
                referenceDescriptors = assembly.orderedDecisions.map(\.descriptor)
                referenceIDs = assembly.orderedDecisions.map(\.identifier)
                referenceKinds = assembly.kinds
                referenceConfidence = assembly.publicationConfidence
                referenceState = assembly.publicationState
            }
        }
    }

    func testIdenticalInputsProduceIdenticalAssembly() throws {
        var runA = makeRun(runID: "run-publication-assembly-identical")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try preparePipeline(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-publication-assembly-identical"
        )
        let resultA = try assemble(run: &runA, diagnostics: &diagnosticsA, prepared: preparedA)

        var runB = makeRun(runID: "run-publication-assembly-identical")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try preparePipeline(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-publication-assembly-identical"
        )
        let resultB = try assemble(run: &runB, diagnostics: &diagnosticsB, prepared: preparedB)

        let assemblyA = try XCTUnwrap(resultA.assembly)
        let assemblyB = try XCTUnwrap(resultB.assembly)
        XCTAssertEqual(assemblyA, assemblyB)
        XCTAssertEqual(assemblyA.orderedDecisions, assemblyB.orderedDecisions)
        XCTAssertEqual(assemblyA.publication, assemblyB.publication)
        XCTAssertEqual(assemblyA.lineageGroups, assemblyB.lineageGroups)
    }
}
