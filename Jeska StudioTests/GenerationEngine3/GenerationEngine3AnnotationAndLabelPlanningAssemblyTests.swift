//
//  GenerationEngine3AnnotationAndLabelPlanningAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Annotation & Label Planning Assembly.
//  No Publication, Export, rendering, painting, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3AnnotationAndLabelPlanningAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPipeline {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
        let primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning
        let secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning
        let decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
        let planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    }

    private func makeRun(
        runID: String = "run-annotation-label-planning-assembly",
        artworkID: String = "artwork-annotation-label-planning-assembly",
        configID: String = "config-annotation-label-planning-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-annotation-label-planning-assembly"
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
        authoringPassID: String = "authoring-pass-annotation-label-planning-assembly-1",
        constructionPassID: String = "construction-pass-annotation-label-planning-assembly-1",
        refinementPassID: String = "refinement-pass-annotation-label-planning-assembly-1",
        evaluationPassID: String = "evaluation-pass-annotation-label-planning-assembly-1",
        validationPassID: String = "validation-pass-annotation-label-planning-assembly-1",
        planningPassID: String = "planning-pass-annotation-label-planning-assembly-1",
        reference: String = "fixture-annotation-label-planning-assembly-1"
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
                    detail: "Test fixture admission failed for Annotation & Label Planning Assembly."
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
                "artwork-planning-pass-annotation-label-planning-assembly-1"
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
            descriptor: "construction.boundaryParticipation:edge-region-a-region-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )
        try constructionDecisions.record(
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
        try evaluationDecisions.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionReadability.0"),
            category: .regionReadability,
            confidence: .moderate,
            descriptor: "primaryPaintabilityEvaluation.regionReadability:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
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
        var planningDecisions = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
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
            decisionCollection: &planningDecisions,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Strategy failed for Annotation & Label Planning Assembly."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &planningDecisions,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Primary failed for Annotation & Label Planning Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: primary,
            strategy: strategy,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &planningDecisions,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Secondary failed for Annotation & Label Planning Assembly."
            )
        }

        return PreparedPipeline(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            decisionCollection: planningDecisions,
            planningPass: planningPass
        )
    }

    private func assemble(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: PreparedPipeline,
        strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy? = nil,
        primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning? = nil,
        secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning? = nil,
        qualityValidation: GenerationEngine3QualityValidation? = nil,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation? = nil,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        regionModel: GenerationEngine3RegionModel? = nil,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation? = nil,
        policy: GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy = .default,
        planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil,
        decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection? = nil
    ) throws -> GenerationEngine3AnnotationAndLabelPlanningAssemblyResult {
        try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: strategy ?? prepared.strategy,
            primary: primary ?? prepared.primary,
            secondary: secondary ?? prepared.secondary,
            qualityValidation: qualityValidation ?? prepared.qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation ?? prepared.paintabilityEvaluation,
            refinedGeometry: refinedGeometry ?? prepared.refinedGeometry,
            regionModel: regionModel ?? prepared.regionModel,
            artworkRepresentation: artworkRepresentation ?? prepared.artworkRepresentation,
            policy: policy,
            planningPassIdentity: planningPass ?? prepared.planningPass,
            into: &run,
            decisionCollection: decisionCollection ?? prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func assertRejected(
        _ result: GenerationEngine3AnnotationAndLabelPlanningAssemblyResult,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard case .rejected = result else {
            return XCTFail("Expected fail-closed Annotation & Label Planning Assembly rejection", file: file, line: line)
        }
        XCTAssertNil(result.assembly, file: file, line: line)
    }

    private func emptyStrategy(
        from value: GenerationEngine3AnnotationAndLabelPlanningStrategy
    ) -> GenerationEngine3AnnotationAndLabelPlanningStrategy {
        GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            validationConfidence: value.validationConfidence,
            validationState: value.validationState,
            strategyDecisions: []
        )
    }

    private func replacingPrimary(
        _ value: GenerationEngine3PrimaryAnnotationAndLabelPlanning,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil,
        state: GenerationEngine3AnnotationAndLabelPlanningState? = nil,
        decisions: [GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision]? = nil
    ) -> GenerationEngine3PrimaryAnnotationAndLabelPlanning {
        GenerationEngine3PrimaryAnnotationAndLabelPlanning(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            validationConfidence: value.validationConfidence,
            validationState: value.validationState,
            planningConfidence: confidence ?? value.planningConfidence,
            planningState: state ?? value.planningState,
            primaryDecisions: decisions ?? value.primaryDecisions
        )
    }

    private func replacingSecondary(
        _ value: GenerationEngine3SecondaryAnnotationAndLabelPlanning,
        primaryConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence? = nil,
        state: GenerationEngine3AnnotationAndLabelPlanningState? = nil,
        decisions: [GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision]? = nil
    ) -> GenerationEngine3SecondaryAnnotationAndLabelPlanning {
        GenerationEngine3SecondaryAnnotationAndLabelPlanning(
            sourceIdentity: value.sourceIdentity,
            authoringPassIdentity: value.authoringPassIdentity,
            constructionPassIdentity: value.constructionPassIdentity,
            refinementPassIdentity: value.refinementPassIdentity,
            evaluationPassIdentity: value.evaluationPassIdentity,
            validationPassIdentity: value.validationPassIdentity,
            planningPassIdentity: value.planningPassIdentity,
            configurationIdentity: value.configurationIdentity,
            runIdentity: value.runIdentity,
            validationConfidence: value.validationConfidence,
            validationState: value.validationState,
            primaryPlanningConfidence: primaryConfidence ?? value.primaryPlanningConfidence,
            planningConfidence: confidence ?? value.planningConfidence,
            planningState: state ?? value.planningState,
            secondaryDecisions: decisions ?? value.secondaryDecisions
        )
    }

    // MARK: - Catalogue

    func testAssemblyLineageKindCatalogueAndClassification() {
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.allCases,
            [
                .annotationAndLabelPlanningStrategy,
                .primaryAnnotationAndLabelPlanning,
                .secondaryAnnotationAndLabelPlanning,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind
                .annotationAndLabelPlanningDomainLineages,
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.allCases
        )
    }

    func testAssemblyLineageGroupRejectsDescriptorClassificationMismatch() {
        let context = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-1")
        )
        let primaryDecision = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-1"),
            category: .labelPlacement,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "primaryAnnotationAndLabelPlanning.primaryLabelPlacement:region-a:satisfied"
        )

        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying(primaryDecision),
            .primaryAnnotationAndLabelPlanning
        )
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageGroup(
                kind: .annotationAndLabelPlanningStrategy,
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
            return XCTFail("Expected successful Annotation & Label Planning Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .annotationAndLabelPlanningStrategy,
            .primaryAnnotationAndLabelPlanning,
            .secondaryAnnotationAndLabelPlanning,
        ])
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertTrue(assembly.lineageGroups.allSatisfy { !$0.isEmpty })
        XCTAssertEqual(assembly.decisionCount, prepared.decisionCollection.count)
        XCTAssertEqual(assembly.planningState, .planningReady)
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
            XCTAssertEqual(decision.sourceQualityValidationDecisionIdentifier, source.sourceQualityValidationDecisionIdentifier)
            XCTAssertEqual(decision.labelAssociation, source.labelAssociation)
            XCTAssertEqual(decision.labelPlacement, source.labelPlacement)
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
        let assembly = try XCTUnwrap(result.assembly)
        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)
        XCTAssertEqual(
            assembly.lineageGroups[0].decisions.map(\.identifier),
            prepared.strategy.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            assembly.lineageGroups[1].decisions.map(\.identifier),
            prepared.primary.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            assembly.lineageGroups[2].decisions.map(\.identifier),
            prepared.secondary.decisions.map(\.identifier)
        )
    }

    // MARK: - Confidence / readiness

    func testAssemblyUsesWeakestConfidenceAndMapsEveryConfidenceToState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)
        let expected = try GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningConfidence(
            from: prepared.decisionCollection.ordered
        )
        XCTAssertEqual(assembly.planningConfidence, expected)
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: .strong),
            .planningReady
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: .moderate),
            .planningReady
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: .conflicting),
            .incomplete
        )
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningConfidence(from: [])
        )
    }

    func testAssemblyAloneOwnsPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        XCTAssertNotEqual(prepared.primary.planningState, .planningReady)
        XCTAssertNotEqual(prepared.secondary.planningState, .planningReady)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)
        XCTAssertEqual(assembly.planningState, .planningReady)
        XCTAssertEqual(assembly.planning.planningState, .planningReady)
        XCTAssertNotEqual(prepared.primary.planningState, .planningReady)
        XCTAssertNotEqual(prepared.secondary.planningState, .planningReady)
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
        XCTAssertEqual(assembly.planningPassIdentity, prepared.planningPass)
        XCTAssertTrue(
            assembly.planning.preservesArtworkRepresentationLineage(
                of: prepared.artworkRepresentation.context.authoringPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.planning.preservesRegionModelLineage(
                of: prepared.regionModel.context.constructionPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.planning.preservesRefinedGeometryLineage(
                of: prepared.refinedGeometry.context.refinementPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.planning.preservesPaintabilityEvaluationLineage(
                of: prepared.paintabilityEvaluation.context.evaluationPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.planning.preservesQualityValidationLineage(
                of: prepared.qualityValidation.context.validationPassIdentity
            )
        )
        XCTAssertTrue(assembly.planning.belongs(to: prepared.planningPass))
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

    func testAssemblerRejectsWrongPlanningPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-wrong")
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
            runID: "run-annotation-label-planning-assembly-foreign",
            artworkID: "artwork-annotation-label-planning-assembly-foreign",
            configID: "config-annotation-label-planning-assembly-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try preparePipeline(
            into: &foreignRun,
            diagnostics: &foreignDiagnostics,
            reference: "fixture-annotation-label-planning-assembly-foreign"
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            qualityValidation: foreign.qualityValidation
        ))
    }

    func testAssemblerRejectsEmptyDuplicateAndMalformedPolicyLineages() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let empty = GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy(
            includedLineages: []
        )
        let duplicate = GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy(
            includedLineages: [
                .annotationAndLabelPlanningStrategy,
                .primaryAnnotationAndLabelPlanning,
                .primaryAnnotationAndLabelPlanning,
                .secondaryAnnotationAndLabelPlanning,
            ]
        )
        let missingRequired = GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy(
            includedLineages: [.annotationAndLabelPlanningStrategy],
            requiredLineages: [.secondaryAnnotationAndLabelPlanning]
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
        let unrelatedBody = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "unrelatedPlanningSubsystem.decision",
            labelAssociation: original.decision.labelAssociation,
            labelPlacement: original.decision.labelPlacement,
            sourceQualityValidationDecisionIdentifier: original.sourceQualityValidationDecisionIdentifier
        )
        let malformedWrapped = try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
            kind: original.kind,
            decision: unrelatedBody
        )
        let malformedStrategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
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
            strategyDecisions: [malformedWrapped] + Array(prepared.strategy.strategyDecisions.dropFirst())
        )
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            strategy: malformedStrategy
        ))

        var bodyMismatch = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: prepared.decisionCollection.context
        )
        for decision in prepared.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                let changed = GenerationEngine3AnnotationAndLabelPlanningDecision(
                    identifier: decision.identifier,
                    category: decision.category,
                    confidence: decision.confidence,
                    context: decision.context,
                    ordinal: decision.ordinal,
                    descriptor: decision.descriptor + ":changed",
                    labelAssociation: decision.labelAssociation,
                    labelPlacement: decision.labelPlacement,
                    sourceQualityValidationDecisionIdentifier: decision.sourceQualityValidationDecisionIdentifier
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
        var incomplete = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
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
        let authoritativeExtra = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("strategy.extra.999"),
            category: prepared.strategy.decisions[0].category,
            confidence: .moderate,
            context: extra.context,
            ordinal: UInt64(extra.count + 100),
            descriptor: "annotationAndLabelPlanningStrategy.extra:authoritative",
            sourceQualityValidationDecisionIdentifier: prepared.strategy.decisions[0]
                .sourceQualityValidationDecisionIdentifier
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
        let reorderedStrategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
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
        let mismatched: GenerationEngine3AnnotationAndLabelPlanningConfidence =
            prepared.primary.planningConfidence == .strong ? .weak : .strong
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, primaryConfidence: mismatched)
        ))
    }

    func testAssemblerRejectsPrimaryOrSecondaryClaimingPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            primary: replacingPrimary(prepared.primary, state: .planningReady)
        ))
        assertRejected(try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: replacingSecondary(prepared.secondary, state: .planningReady)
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
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("wrong-pass")
        )
        assertRejected(result)
        XCTAssertEqual(prepared.decisionCollection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork, camBefore)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(run.diagnostics.contains { $0.severity == .error })
    }

    func testAssemblyPerformsNoPlacementCollisionReadabilityPublicationOrRenderingWork() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePipeline(into: &run, diagnostics: &diagnostics)
        let bodiesBefore = prepared.decisionCollection.ordered
        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        let assembly = try XCTUnwrap(result.assembly)

        XCTAssertEqual(assembly.orderedDecisions, bodiesBefore)
        XCTAssertTrue(assembly.orderedDecisions.allSatisfy {
            let descriptor = $0.descriptor.lowercased()
            return !descriptor.contains("publication")
                && !descriptor.contains("export")
                && !descriptor.contains("rendering")
                && !descriptor.contains("painting")
        })
        XCTAssertEqual(
            assembly.orderedDecisions.map(\.labelPlacement),
            bodiesBefore.map(\.labelPlacement)
        )
        XCTAssertEqual(
            assembly.orderedDecisions.map(\.labelAssociation),
            bodiesBefore.map(\.labelAssociation)
        )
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
                $0.detail.contains("Annotation & Label Planning assembled")
            }
        )
    }

    func testAssemblyIsRepeatableAcrossFiveExecutions() throws {
        var referenceDescriptors: [String]?
        var referenceKinds: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind]?
        var referenceConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence?
        var referenceState: GenerationEngine3AnnotationAndLabelPlanningState?

        for iteration in 0..<5 {
            var run = makeRun(runID: "run-annotation-label-planning-assembly-repeat-\(iteration)")
            var diagnostics = makeCollector(for: run)
            let prepared = try preparePipeline(
                into: &run,
                diagnostics: &diagnostics,
                reference: "fixture-annotation-label-planning-assembly-repeat-\(iteration)"
            )
            let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
            let assembly = try XCTUnwrap(result.assembly)
            if let referenceDescriptors {
                XCTAssertEqual(assembly.orderedDecisions.map(\.descriptor), referenceDescriptors)
                XCTAssertEqual(assembly.kinds, referenceKinds)
                XCTAssertEqual(assembly.planningConfidence, referenceConfidence)
                XCTAssertEqual(assembly.planningState, referenceState)
            } else {
                referenceDescriptors = assembly.orderedDecisions.map(\.descriptor)
                referenceKinds = assembly.kinds
                referenceConfidence = assembly.planningConfidence
                referenceState = assembly.planningState
            }
        }
    }

    func testIdenticalInputsProduceIdenticalAssembly() throws {
        var runA = makeRun(runID: "run-annotation-label-planning-assembly-identical")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try preparePipeline(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-annotation-label-planning-assembly-identical"
        )
        let resultA = try assemble(run: &runA, diagnostics: &diagnosticsA, prepared: preparedA)

        var runB = makeRun(runID: "run-annotation-label-planning-assembly-identical")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try preparePipeline(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-annotation-label-planning-assembly-identical"
        )
        let resultB = try assemble(run: &runB, diagnostics: &diagnosticsB, prepared: preparedB)

        let assemblyA = try XCTUnwrap(resultA.assembly)
        let assemblyB = try XCTUnwrap(resultB.assembly)
        XCTAssertEqual(assemblyA, assemblyB)
        XCTAssertEqual(assemblyA.orderedDecisions, assemblyB.orderedDecisions)
        XCTAssertEqual(assemblyA.planning, assemblyB.planning)
    }
}
