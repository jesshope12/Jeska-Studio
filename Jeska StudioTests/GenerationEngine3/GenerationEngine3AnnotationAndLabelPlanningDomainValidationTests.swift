//
//  GenerationEngine3AnnotationAndLabelPlanningDomainValidationTests.swift
//  Jeska StudioTests
//
//  E3.51 — Annotation & Label Planning domain validation.
//
//  Proves the implemented Annotation & Label Planning pipeline (E3.46–E3.50)
//  satisfies ANNOTATION_AND_LABEL_PLANNING_ARCHITECTURE.md. No Publication,
//  Export, rendering, or painting behaviour is exercised. No new Annotation &
//  Label Planning functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3AnnotationAndLabelPlanningDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private struct SuccessfulPipeline {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
        let strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
        let primary: GenerationEngine3PrimaryAnnotationAndLabelPlanning
        let secondary: GenerationEngine3SecondaryAnnotationAndLabelPlanning
        let assembly: GenerationEngine3AnnotationAndLabelPlanningAssembly
        let planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    }

    private func makeRun(
        runID: String = "run-annotation-label-planning-domain",
        artworkID: String = "artwork-annotation-label-planning-domain",
        configID: String = "config-annotation-label-planning-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-annotation-label-planning-domain"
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
        reference: String = "annotation-label-planning-domain-source"
    ) throws -> GenerationEngine3SourceIdentity {
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: GenerationEngine3SourceDescriptor(
                sourceReference: reference,
                sourceKind: .rasterImage
            ),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    /// Authoritative completed-generation inputs admitted by Annotation & Label Planning Strategy.
    private func makeAuthoritativeInputs(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-annotation-label-planning-domain",
        constructionPassID: String = "construction-pass-annotation-label-planning-domain",
        refinementPassID: String = "refinement-pass-annotation-label-planning-domain",
        evaluationPassID: String = "evaluation-pass-annotation-label-planning-domain",
        validationPassID: String = "validation-pass-annotation-label-planning-domain",
        validationConfidence: GenerationEngine3QualityValidationConfidence = .strong,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
    ) throws -> (
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        regionModel: GenerationEngine3RegionModel,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        qualityValidation: GenerationEngine3QualityValidation
    ) {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-annotation-label-planning-domain"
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
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.boundaryParticipation.0"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "construction.boundaryParticipation:edge-a-b",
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
        try evaluationCollection.record(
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
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: evaluationState
        )

        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(validationPassID)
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
            validationConfidence: validationConfidence,
            validationState: validationState
        )

        return (
            artworkRepresentation,
            regionModel,
            refinedGeometry,
            paintabilityEvaluation,
            qualityValidation
        )
    }

    /// Full Annotation & Label Planning pipeline through Assembly.
    private func runSuccessfulAnnotationAndLabelPlanning(
        reference: String = "annotation-label-planning-domain-source",
        authoringPassID: String = "authoring-pass-annotation-label-planning-domain",
        constructionPassID: String = "construction-pass-annotation-label-planning-domain",
        refinementPassID: String = "refinement-pass-annotation-label-planning-domain",
        evaluationPassID: String = "evaluation-pass-annotation-label-planning-domain",
        validationPassID: String = "validation-pass-annotation-label-planning-domain",
        planningPassID: String = "planning-pass-annotation-label-planning-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> SuccessfulPipeline {
        let sourceIdentity: GenerationEngine3SourceIdentity
        if run.lifecycleStage == .sourced {
            sourceIdentity = try admit(&run, diagnostics: &diagnostics, reference: reference)
        } else {
            sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        }

        let inputs = try makeAuthoritativeInputs(
            for: run,
            authoringPassID: authoringPassID,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID,
            evaluationPassID: evaluationPassID,
            validationPassID: validationPassID
        )

        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning domain validation expected Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning domain validation expected Primary success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: primary,
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning domain validation expected Secondary success."
            )
        }

        let assemblyResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Annotation & Label Planning domain validation expected Assembly success."
            )
        }

        return SuccessfulPipeline(
            sourceIdentity: sourceIdentity,
            artworkRepresentation: inputs.artworkRepresentation,
            regionModel: inputs.regionModel,
            refinedGeometry: inputs.refinedGeometry,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            qualityValidation: inputs.qualityValidation,
            decisionCollection: collection,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            assembly: assembly,
            planningPass: planningPass
        )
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

    private func emptyPrimary(
        from value: GenerationEngine3PrimaryAnnotationAndLabelPlanning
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
            planningConfidence: .ambiguous,
            planningState: .coherent,
            primaryDecisions: []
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

    private func assertDownstreamPublicationFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // E3.46–E3.50 organise Annotation & Label Planning Decisions without writing CAM
        // facets or advancing lifecycle. Publication remains unstarted.
        let slots: [GenerationEngine3FacetSlot] = [
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .qualityRecord,
            .labelPlan,
            .publicationReadiness,
        ]
        for slot in slots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Annotation & Label Planning E3.46–E3.50.",
                file: file,
                line: line
            )
        }
    }

    private func assertLifecycleRemainsAdmitted(
        _ run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(run.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .understood, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .interpreted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .planned, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .constructed, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .evaluated, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .refined, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .labelled, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .validated, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .published, file: file, line: line)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Full Annotation & Label Planning pipeline

    func testSuccessfulAnnotationAndLabelPlanningPipelineCompletesWithPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertDownstreamPublicationFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.strategy.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.primary.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.secondary.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)

        XCTAssertEqual(
            pipeline.decisionCollection.count,
            pipeline.strategy.count
                + pipeline.primary.count
                + pipeline.secondary.count
        )
        XCTAssertEqual(pipeline.assembly.decisionCount, pipeline.decisionCollection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind
                .annotationAndLabelPlanningDomainLineages
        )
        XCTAssertEqual(pipeline.assembly.planningState, .planningReady)
        XCTAssertEqual(pipeline.assembly.planning.planningState, .planningReady)
        XCTAssertFalse(pipeline.assembly.planning.isEmpty)

        // Strategy / Primary / Secondary remain intermediate.
        XCTAssertNotEqual(pipeline.primary.planningState, .planningReady)
        XCTAssertNotEqual(pipeline.secondary.planningState, .planningReady)
    }

    // MARK: - Annotation & Label Planning Representation Framework integrity (E3.46)

    func testAnnotationAndLabelPlanningFrameworkInvariants() throws {
        let context = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-fw"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningDecision.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningDecisionCollection.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningDecisionContext.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .labelPlanning)

        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningDecisionCategory.allCases,
            [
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
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningState.allCases,
            [.incomplete, .coherent, .planningReady, .invalidated]
        )

        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("framework.labelAssociation"),
            category: .labelAssociation,
            confidence: .moderate,
            descriptor: "primaryAnnotationAndLabelPlanning.primaryLabelAssociation:framework",
            labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                regionIdentityDescriptor: "region-a",
                labelIdentityDescriptor: "1",
                colourIdentityDescriptor: "colour-a"
            ),
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation.overallCoherence.0"
            )
        )

        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .moderate,
            planningState: .planningReady
        )

        XCTAssertEqual(decision.category, .labelAssociation)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(planning.decisionCount, 1)
        XCTAssertTrue(
            planning.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-fw")
            )
        )
        XCTAssertTrue(
            planning.belongs(
                to: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-fw")
            )
        )
        XCTAssertEqual(try roundTrip(planning), planning)
        XCTAssertEqual(try roundTrip(decision), decision)
        XCTAssertEqual(try roundTrip(collection), collection)
    }

    // MARK: - Ownership boundaries

    func testAnnotationAndLabelPlanningOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningStrategist.domain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3PrimaryAnnotationAndLabelPlanner.domain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3SecondaryAnnotationAndLabelPlanner.domain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningAssembler.domain, .labelPlanning)

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningStrategy.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3PrimaryAnnotationAndLabelPlanning.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3SecondaryAnnotationAndLabelPlanning.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningAssembly.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanningStrategyDecision.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision.owningDomain, .labelPlanning)
        XCTAssertEqual(GenerationEngine3SecondaryAnnotationAndLabelPlanningDecision.owningDomain, .labelPlanning)

        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .labelPlan,
                by: .labelPlanning
            )
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )

        let forbidden: [GenerationEngine3FacetSlot] = [
            .sourceIdentity,
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .qualityRecord,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .labelPlanning),
                "Annotation & Label Planning must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .paintabilityFindings),
            [.paintabilityEvaluation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.qualityValidation, .publication]
        )
    }

    // MARK: - Input / downstream boundaries

    func testPipelineDoesNotConsumeUpstreamLeakageOrProducePublicationArtefacts() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        assertDownstreamPublicationFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)

        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.lowercased().contains("publication"))
            XCTAssertFalse(decision.descriptor.lowercased().contains("export"))
            XCTAssertFalse(decision.descriptor.contains("visualEvidence"))
            XCTAssertFalse(decision.descriptor.contains("artisticIntent"))
            XCTAssertFalse(decision.descriptor.contains("artworkPlan"))
            XCTAssertFalse(decision.descriptor.contains("sceneObservation"))
            let classified = GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Non-mutation

    func testAnnotationAndLabelPlanningDoesNotMutateUpstreamAuthoritiesOrConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let artworkBefore = inputs.artworkRepresentation
        let regionBefore = inputs.regionModel
        let geometryBefore = inputs.refinedGeometry
        let peBefore = inputs.paintabilityEvaluation
        let qvBefore = inputs.qualityValidation
        let qvConfidenceBefore = qvBefore.validationConfidence
        let peConfidenceBefore = peBefore.evaluationConfidence
        let geometryConfidenceBefore = geometryBefore.refinementConfidence
        let regionConfidenceBefore = regionBefore.constructionConfidence
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(pipeline.artworkRepresentation, artworkBefore)
        XCTAssertEqual(pipeline.regionModel, regionBefore)
        XCTAssertEqual(pipeline.refinedGeometry, geometryBefore)
        XCTAssertEqual(pipeline.paintabilityEvaluation, peBefore)
        XCTAssertEqual(pipeline.qualityValidation, qvBefore)

        XCTAssertEqual(pipeline.qualityValidation.validationConfidence, qvConfidenceBefore)
        XCTAssertEqual(pipeline.paintabilityEvaluation.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, geometryConfidenceBefore)
        XCTAssertEqual(pipeline.regionModel.constructionConfidence, regionConfidenceBefore)

        XCTAssertEqual(pipeline.strategy.validationConfidence, qvConfidenceBefore)
        XCTAssertEqual(pipeline.primary.validationConfidence, qvConfidenceBefore)
        XCTAssertEqual(pipeline.secondary.validationConfidence, qvConfidenceBefore)

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Provenance / lineage

    func testAnnotationAndLabelPlanningPreservesProvenanceAndLineageChain() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "prov-source",
            authoringPassID: "authoring-pass-prov",
            constructionPassID: "construction-pass-prov",
            refinementPassID: "refinement-pass-prov",
            evaluationPassID: "evaluation-pass-prov",
            validationPassID: "validation-pass-prov",
            planningPassID: "planning-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.sourceIdentity)

        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-prov")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-prov")
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-prov")
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-prov")
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-prov")
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-prov")

        XCTAssertEqual(pipeline.assembly.authoringPassIdentity, authoringPass)
        XCTAssertEqual(pipeline.assembly.constructionPassIdentity, constructionPass)
        XCTAssertEqual(pipeline.assembly.refinementPassIdentity, refinementPass)
        XCTAssertEqual(pipeline.assembly.evaluationPassIdentity, evaluationPass)
        XCTAssertEqual(pipeline.assembly.validationPassIdentity, validationPass)
        XCTAssertEqual(pipeline.assembly.planningPassIdentity, planningPass)

        XCTAssertTrue(pipeline.assembly.planning.preservesArtworkRepresentationLineage(of: authoringPass))
        XCTAssertTrue(pipeline.assembly.planning.preservesRegionModelLineage(of: constructionPass))
        XCTAssertTrue(pipeline.assembly.planning.preservesRefinedGeometryLineage(of: refinementPass))
        XCTAssertTrue(pipeline.assembly.planning.preservesPaintabilityEvaluationLineage(of: evaluationPass))
        XCTAssertTrue(pipeline.assembly.planning.preservesQualityValidationLineage(of: validationPass))
        XCTAssertTrue(pipeline.assembly.planning.belongs(to: planningPass))

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.planning.context, expectedContext)

        let qvIDs = Set(pipeline.qualityValidation.orderedDecisions.map(\.identifier))
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(decision.context.belongs(to: planningPass))
            XCTAssertTrue(decision.context.preservesQualityValidationLineage(of: validationPass))
            XCTAssertTrue(decision.context.preservesPaintabilityEvaluationLineage(of: evaluationPass))
            XCTAssertTrue(decision.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            let sourceValidation = try XCTUnwrap(decision.sourceQualityValidationDecisionIdentifier)
            XCTAssertTrue(qvIDs.contains(sourceValidation))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourceQualityValidationDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourceQualityValidationDecisionIdentifier)
        }
    }

    // MARK: - Strategy validation

    func testStrategyRejectsNonValidationReadyQualityValidationAndDoesNotPlan() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run, validationState: .coherent)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for non-validationReady Quality Validation")
        }

        XCTAssertEqual(error.domain, .labelPlanning)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testStrategyRejectsEmptyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let emptyQV = GenerationEngine3QualityValidation(
            context: inputs.qualityValidation.context,
            validationConfidence: .strong,
            validationState: .validationReady
        )
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: emptyQV.context,
                planningPassIdentity: planningPass
            )
        )

        let result = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: emptyQV,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for empty Quality Validation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
    }

    func testStrategyDoesNotProducePlanningReadyOrMutateAuthorities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let qvBefore = inputs.qualityValidation
        let peBefore = inputs.paintabilityEvaluation
        let geometryBefore = inputs.refinedGeometry
        let regionBefore = inputs.regionModel
        let artworkBefore = inputs.artworkRepresentation
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let result = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected Strategy success")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertTrue(
            strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("annotationAndLabelPlanningStrategy.")
            }
        )
        XCTAssertEqual(inputs.qualityValidation, qvBefore)
        XCTAssertEqual(inputs.paintabilityEvaluation, peBefore)
        XCTAssertEqual(inputs.refinedGeometry, geometryBefore)
        XCTAssertEqual(inputs.regionModel, regionBefore)
        XCTAssertEqual(inputs.artworkRepresentation, artworkBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Primary validation

    func testPrimaryProducesEstablishedPlanningDimensionsWithoutPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )
        let qvBefore = inputs.qualityValidation

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        let strategyBodiesBefore = Dictionary(
            uniqueKeysWithValues: strategy.strategyDecisions.map { ($0.identifier, $0.decision) }
        )

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryKinds = Set(primary.kinds)
        XCTAssertTrue(primaryKinds.contains(.primaryAnnotationEligibility))
        XCTAssertTrue(primaryKinds.contains(.primaryAnnotationAssociation))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelEligibility))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelAssociation))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelPlacement))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelReadability))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelOrdering))
        XCTAssertTrue(primaryKinds.contains(.primaryLabelPriority))

        XCTAssertTrue(
            primary.primaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning.")
            }
        )
        XCTAssertFalse(
            primary.primaryDecisions.contains {
                $0.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning.")
            }
        )
        XCTAssertNotEqual(primary.planningState, .planningReady)
        XCTAssertFalse(primary.primaryDecisions.filter { $0.labelAssociation != nil }.isEmpty)
        XCTAssertFalse(primary.primaryDecisions.filter { $0.labelPlacement != nil }.isEmpty)

        for (identifier, bodyBefore) in strategyBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        XCTAssertEqual(inputs.qualityValidation, qvBefore)
        XCTAssertEqual(primary.validationConfidence, qvBefore.validationConfidence)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testPrimaryFailsClosedOnEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let empty = GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: inputs.qualityValidation.context.sourceIdentity,
            authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: inputs.regionModel.context.constructionPassIdentity,
            refinementPassIdentity: inputs.refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: inputs.paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: inputs.qualityValidation.context.validationPassIdentity,
            planningPassIdentity: planningPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            validationConfidence: inputs.qualityValidation.validationConfidence,
            validationState: inputs.qualityValidation.validationState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: empty,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Primary fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Secondary validation

    func testSecondaryIsComplementaryAndPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let primaryConfidenceBefore = primary.planningConfidence
        let collectionCountAfterPrimary = collection.count
        let qvBefore = inputs.qualityValidation

        let secondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: primary,
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        XCTAssertEqual(collection.count, collectionCountAfterPrimary + secondary.count)
        XCTAssertEqual(secondary.primaryPlanningConfidence, primaryConfidenceBefore)
        XCTAssertEqual(
            secondary.planningConfidence,
            try GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(primary.planningConfidence, primaryConfidenceBefore)
        XCTAssertNotEqual(secondary.planningState, .planningReady)

        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }

        let secondaryKinds = Set(secondary.kinds)
        XCTAssertTrue(secondaryKinds.contains(.secondaryLabelRelationship))
        XCTAssertTrue(secondaryKinds.contains(.secondaryLabelCollision))
        XCTAssertTrue(secondaryKinds.contains(.secondaryLabelNeighbourhood)
            || secondaryKinds.contains(.secondaryAnnotationNeighbourhood)
            || secondaryKinds.contains(.secondaryLabelLayout)
            || secondaryKinds.contains(.secondaryAnnotationLayout))
        XCTAssertFalse(secondaryKinds.contains(where: { $0.rawValue.hasPrefix("primary") }))

        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning.")
            }
        )
        XCTAssertEqual(inputs.qualityValidation, qvBefore)
        XCTAssertEqual(secondary.validationConfidence, qvBefore.validationConfidence)
        assertLifecycleRemainsAdmitted(run)
    }

    func testSecondaryFailsClosedOnEmptyPrimaryLeavingCollectionUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let countBefore = collection.count
        let empty = emptyPrimary(
            from: GenerationEngine3PrimaryAnnotationAndLabelPlanning(
                sourceIdentity: strategy.sourceIdentity,
                authoringPassIdentity: strategy.authoringPassIdentity,
                constructionPassIdentity: strategy.constructionPassIdentity,
                refinementPassIdentity: strategy.refinementPassIdentity,
                evaluationPassIdentity: strategy.evaluationPassIdentity,
                validationPassIdentity: strategy.validationPassIdentity,
                planningPassIdentity: strategy.planningPassIdentity,
                configurationIdentity: strategy.configurationIdentity,
                runIdentity: strategy.runIdentity,
                validationConfidence: strategy.validationConfidence,
                validationState: strategy.validationState,
                planningConfidence: .ambiguous,
                planningState: .coherent,
                primaryDecisions: []
            )
        )

        let result = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: empty,
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Secondary fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Primary / Secondary isolation

    func testPrimarySecondaryIsolationAndAssemblyIsFirstConsolidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        XCTAssertEqual(collection.count, strategy.count + primary.count)
        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning."))
            XCTAssertFalse(decision.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning."))
        }
        XCTAssertNotEqual(primary.planningState, .planningReady)

        let secondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: primary,
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning."))
        }
        XCTAssertNotEqual(secondary.planningState, .planningReady)

        let assemblyResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.planningState, .planningReady)
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryAnnotationAndLabelPlanning }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryAnnotationAndLabelPlanning }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(secondary.secondaryDecisions.map(\.identifier))
        )
    }

    // MARK: - Assembly integrity & confidence

    func testAssemblyConsolidatesWithoutCreatingOrRewritingDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .annotationAndLabelPlanningStrategy,
                .primaryAnnotationAndLabelPlanning,
                .secondaryAnnotationAndLabelPlanning,
            ]
        )

        let expectedOrder =
            pipeline.strategy.decisions.map(\.identifier)
            + pipeline.primary.decisions.map(\.identifier)
            + pipeline.secondary.decisions.map(\.identifier)
        XCTAssertEqual(pipeline.assembly.orderedDecisions.map(\.identifier), expectedOrder)
        XCTAssertEqual(
            pipeline.assembly.decisionCount,
            pipeline.decisionCollection.count
        )

        for decision in pipeline.assembly.orderedDecisions {
            let source = try XCTUnwrap(pipeline.decisionCollection.decision(for: decision.identifier))
            XCTAssertEqual(decision, source)
        }

        for group in pipeline.assembly.lineageGroups {
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }
    }

    func testAggregateAnnotationAndLabelPlanningConfidenceIsWeakestAndDoesNotFalselyPlan() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.planningConfidence, expected)
        XCTAssertEqual(pipeline.assembly.planning.planningConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.planningState,
            GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningState(from: expected)
        )

        XCTAssertEqual(
            pipeline.strategy.validationConfidence,
            pipeline.qualityValidation.validationConfidence
        )
        XCTAssertEqual(
            pipeline.primary.planningConfidence,
            try GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: pipeline.primary.primaryDecisions
            )
        )
        XCTAssertEqual(
            pipeline.secondary.planningConfidence,
            try GenerationEngine3SecondaryAnnotationAndLabelPlanningPolicy.planningConfidence(
                from: pipeline.secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(pipeline.qualityValidation.validationConfidence, .strong)
        XCTAssertEqual(pipeline.paintabilityEvaluation.evaluationConfidence, .strong)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, .strong)
        XCTAssertEqual(pipeline.regionModel.constructionConfidence, .strong)

        XCTAssertEqual(
            try GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningConfidence(
                from: [
                    GenerationEngine3AnnotationAndLabelPlanningDecision(
                        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "annotationAndLabelPlanningStrategy.planningConfidence:strong:token",
                        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                            "validation.1"
                        )
                    ),
                    GenerationEngine3AnnotationAndLabelPlanningDecision(
                        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryAnnotationAndLabelPlanning.primaryPlanningConfidence:moderate:token",
                        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                            "validation.2"
                        )
                    ),
                ]
            ),
            .moderate
        )
        XCTAssertEqual(
            try GenerationEngine3AnnotationAndLabelPlanningAssemblyPolicy.planningConfidence(
                from: [
                    GenerationEngine3AnnotationAndLabelPlanningDecision(
                        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("strong-b"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "annotationAndLabelPlanningStrategy.planningConfidence:strong:token-b",
                        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                            "validation.3"
                        )
                    ),
                    GenerationEngine3AnnotationAndLabelPlanningDecision(
                        identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "secondaryAnnotationAndLabelPlanning.secondaryPlanningConfidence:weak:token",
                        sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                            "validation.4"
                        )
                    ),
                ]
            ),
            .weak
        )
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
    }

    // MARK: - Assembly owns planningReady

    func testOnlyAssemblyAdvancesDomainStateToPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        assertLifecycleRemainsAdmitted(run)

        let primaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }
        XCTAssertNotEqual(primary.planningState, .planningReady)
        assertLifecycleRemainsAdmitted(run)

        let secondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: primary,
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }
        XCTAssertNotEqual(secondary.planningState, .planningReady)
        assertLifecycleRemainsAdmitted(run)

        let assemblyResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.planningState, .planningReady)
        XCTAssertEqual(assembly.planning.planningState, .planningReady)
        XCTAssertNotEqual(primary.planningState, .planningReady)
        XCTAssertNotEqual(secondary.planningState, .planningReady)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics

    func testAnnotationAndLabelPlanningPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let planningDiagnostics = run.diagnostics.filter { $0.domain == .labelPlanning }
        XCTAssertGreaterThanOrEqual(planningDiagnostics.count, 4)

        XCTAssertTrue(planningDiagnostics.contains {
            $0.detail.contains("Annotation & Label Planning Strategy complete")
        })
        XCTAssertTrue(planningDiagnostics.contains {
            $0.detail.contains("Primary Annotation & Label Planning complete")
        })
        XCTAssertTrue(planningDiagnostics.contains {
            $0.detail.contains("Secondary Annotation & Label Planning complete")
        })
        XCTAssertTrue(planningDiagnostics.contains {
            $0.detail.contains("Annotation & Label Planning assembled")
        })
        XCTAssertTrue(planningDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(planningDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(planningDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })

        let assemblyDiagnostic = try XCTUnwrap(
            planningDiagnostics.first { $0.detail.contains("Annotation & Label Planning assembled") }
        )
        XCTAssertEqual(assemblyDiagnostic.metadata.entries["planningState"], "planningReady")
    }

    // MARK: - Determinism

    func testDeterministicAnnotationAndLabelPlanningPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-alp", configID: "config-det-alp")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulAnnotationAndLabelPlanning(
                reference: "deterministic-alp",
                authoringPassID: "authoring-pass-det-alp",
                constructionPassID: "construction-pass-det-alp",
                refinementPassID: "refinement-pass-det-alp",
                evaluationPassID: "evaluation-pass-det-alp",
                validationPassID: "validation-pass-det-alp",
                planningPassID: "planning-pass-det-alp",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return AnnotationAndLabelPlanningDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                planningConfidence: pipeline.assembly.planningConfidence,
                planningState: pipeline.assembly.planningState,
                validationConfidence: pipeline.qualityValidation.validationConfidence,
                evaluationConfidence: pipeline.paintabilityEvaluation.evaluationConfidence,
                refinementConfidence: pipeline.refinedGeometry.refinementConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Annotation & Label Planning determinism checks.
    nonisolated private struct AnnotationAndLabelPlanningDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind]
        let assemblyIdentifiers: [GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3AnnotationAndLabelPlanningDecisionCategory]
        let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
        let planningState: GenerationEngine3AnnotationAndLabelPlanningState
        let validationConfidence: GenerationEngine3QualityValidationConfidence
        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        let refinementConfidence: GenerationEngine3GeometryRefinementConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let labelPlanPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testPrimaryFailsClosedOnPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
                    "planning-pass-a"
                )
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-a"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let countBefore = collection.count
        let result = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: strategy,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-b"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Primary rejection for pass mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(collection.count, countBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMismatchedPlanningPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            planningPassID: "planning-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-b"),
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched planning pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedWhenPlanningLineagesIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(
            "planning-pass-annotation-label-planning-domain"
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: inputs.qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let emptyPri = emptyPrimary(
            from: GenerationEngine3PrimaryAnnotationAndLabelPlanning(
                sourceIdentity: strategy.sourceIdentity,
                authoringPassIdentity: strategy.authoringPassIdentity,
                constructionPassIdentity: strategy.constructionPassIdentity,
                refinementPassIdentity: strategy.refinementPassIdentity,
                evaluationPassIdentity: strategy.evaluationPassIdentity,
                validationPassIdentity: strategy.validationPassIdentity,
                planningPassIdentity: strategy.planningPassIdentity,
                configurationIdentity: strategy.configurationIdentity,
                runIdentity: strategy.runIdentity,
                validationConfidence: strategy.validationConfidence,
                validationState: strategy.validationState,
                planningConfidence: .ambiguous,
                planningState: .coherent,
                primaryDecisions: []
            )
        )
        let emptySec = GenerationEngine3SecondaryAnnotationAndLabelPlanning(
            sourceIdentity: strategy.sourceIdentity,
            authoringPassIdentity: strategy.authoringPassIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            validationPassIdentity: strategy.validationPassIdentity,
            planningPassIdentity: strategy.planningPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            validationConfidence: strategy.validationConfidence,
            validationState: strategy.validationState,
            primaryPlanningConfidence: .ambiguous,
            planningConfidence: .ambiguous,
            planningState: .coherent,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: strategy,
            primary: emptyPri,
            secondary: emptySec,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection when lineages are incomplete")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        var foreignRun = makeRun(
            runID: "run-annotation-label-planning-domain-foreign",
            artworkID: "artwork-annotation-label-planning-domain-foreign",
            configID: "config-annotation-label-planning-domain-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "annotation-label-planning-domain-source-foreign",
            into: &foreignRun,
            diagnostics: &foreignDiagnostics
        )

        let result = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            qualityValidation: foreign.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: pipeline.planningPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for source identity mismatch")
        }

        XCTAssertEqual(error.domain, .labelPlanning)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
    }

    func testAssemblyFailsClosedOnDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        var corruptedDecisions = pipeline.strategy.strategyDecisions
        let original = corruptedDecisions[0]
        let corruptedFramework = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "notAValidAssemblyLineage.descriptor",
            sourceQualityValidationDecisionIdentifier: original.sourceQualityValidationDecisionIdentifier
        )
        corruptedDecisions[0] = try GenerationEngine3AnnotationAndLabelPlanningStrategyDecision(
            kind: original.kind,
            decision: corruptedFramework
        )
        let corruptedStrategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: pipeline.strategy.sourceIdentity,
            authoringPassIdentity: pipeline.strategy.authoringPassIdentity,
            constructionPassIdentity: pipeline.strategy.constructionPassIdentity,
            refinementPassIdentity: pipeline.strategy.refinementPassIdentity,
            evaluationPassIdentity: pipeline.strategy.evaluationPassIdentity,
            validationPassIdentity: pipeline.strategy.validationPassIdentity,
            planningPassIdentity: pipeline.strategy.planningPassIdentity,
            configurationIdentity: pipeline.strategy.configurationIdentity,
            runIdentity: pipeline.strategy.runIdentity,
            validationConfidence: pipeline.strategy.validationConfidence,
            validationState: pipeline.strategy.validationState,
            strategyDecisions: corruptedDecisions
        )

        var rebuilt = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: pipeline.decisionCollection.context
        )
        for decision in pipeline.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }

        let result = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: corruptedStrategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: pipeline.planningPass,
            into: &run,
            decisionCollection: rebuilt,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched descriptor lineage")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMissingStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: emptyStrategy(from: pipeline.strategy),
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: pipeline.planningPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected Assembly rejection for missing Strategy")
        }
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
    }

    func testAssemblyFailsClosedWhenPrimaryOrSecondaryClaimsPlanningReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        let primaryReady = replacingPrimary(pipeline.primary, state: .planningReady)
        let secondaryReady = replacingSecondary(pipeline.secondary, state: .planningReady)

        let primaryResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: pipeline.strategy,
            primary: primaryReady,
            secondary: pipeline.secondary,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: pipeline.planningPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = primaryResult else {
            return XCTFail("Expected Assembly rejection when Primary claims planningReady")
        }
        XCTAssertNil(primaryResult.assembly)

        let secondaryResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: secondaryReady,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            planningPassIdentity: pipeline.planningPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = secondaryResult else {
            return XCTFail("Expected Assembly rejection when Secondary claims planningReady")
        }
        XCTAssertNil(secondaryResult.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Downstream boundary

    func testPlanningReadyExposesOnlyAnnotationAndLabelPlanningAuthoritativeOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(pipeline.assembly.planningState, .planningReady)
        XCTAssertFalse(pipeline.assembly.planning.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.planningConfidence,
            pipeline.assembly.planning.planningConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        // planningReady means Annotation & Label Planning completed for Publication to begin —
        // not published, exported, or rendered.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        assertLifecycleRemainsAdmitted(run)

        let encoded = try JSONEncoder().encode(pipeline.assembly)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("PublicationReadiness"))
        XCTAssertFalse(json.contains("ExportPackage"))
        XCTAssertFalse(json.contains("RenderedLabel"))
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy {
                !$0.descriptor.lowercased().contains("publication")
                    && !$0.descriptor.lowercased().contains("export")
            }
        )

        XCTAssertEqual(GenerationEngine3AnnotationAndLabelPlanning.owningDomain, .labelPlanning)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(
            pipeline.assembly.validationPassIdentity,
            pipeline.qualityValidation.context.validationPassIdentity
        )
        XCTAssertFalse(run.diagnostics.filter { $0.domain == .labelPlanning }.isEmpty)
    }

    // MARK: - Regression coverage E3.46 – E3.50

    func testRegressionE346AnnotationAndLabelPlanningFramework() throws {
        let context = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-e346"),
            runIdentity: GenerationEngine3RunIdentity("run-e346"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-e346"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-e346"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-e346"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e346"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e346"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-e346"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-e346"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-e346")
        )
        var collection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("framework.labelAssociation"),
            category: .labelAssociation,
            confidence: .moderate,
            descriptor: "primaryAnnotationAndLabelPlanning.primaryLabelAssociation:framework",
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation.overallCoherence.0"
            )
        )

        let planning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: context,
            decisions: collection,
            planningConfidence: .moderate,
            planningState: .planningReady
        )

        XCTAssertEqual(decision.category, .labelAssociation)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(planning.decisionCount, 1)
        XCTAssertTrue(
            planning.preservesQualityValidationLineage(
                of: GenerationEngine3QualityValidationPassIdentity("validation-pass-e346")
            )
        )
        XCTAssertEqual(try roundTrip(planning), planning)
    }

    func testRegressionE347AnnotationAndLabelPlanningStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "e347",
            constructionPassID: "construction-pass-e347",
            refinementPassID: "refinement-pass-e347",
            evaluationPassID: "evaluation-pass-e347",
            validationPassID: "validation-pass-e347",
            planningPassID: "planning-pass-e347",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("annotationAndLabelPlanningStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourceQualityValidationDecisionIdentifier != nil
            }
        )
        XCTAssertEqual(
            GenerationEngine3AnnotationAndLabelPlanningStrategyKind.allCases,
            [
                .planningSequencing,
                .planningPriority,
                .planningOrder,
                .annotationPlanningReadiness,
                .planningConfidence,
            ]
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testRegressionE348PrimaryAnnotationAndLabelPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "e348",
            constructionPassID: "construction-pass-e348",
            refinementPassID: "refinement-pass-e348",
            evaluationPassID: "evaluation-pass-e348",
            validationPassID: "validation-pass-e348",
            planningPassID: "planning-pass-e348",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning.")
            }
        )
        XCTAssertNotEqual(pipeline.primary.planningState, .planningReady)
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testRegressionE349SecondaryAnnotationAndLabelPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "e349",
            constructionPassID: "construction-pass-e349",
            refinementPassID: "refinement-pass-e349",
            evaluationPassID: "evaluation-pass-e349",
            validationPassID: "validation-pass-e349",
            planningPassID: "planning-pass-e349",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryAnnotationAndLabelPlanning.")
            }
        )
        XCTAssertEqual(
            pipeline.secondary.primaryPlanningConfidence,
            pipeline.primary.planningConfidence
        )
        XCTAssertNotEqual(pipeline.secondary.planningState, .planningReady)
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testRegressionE350AnnotationAndLabelPlanningAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(
            reference: "e350",
            constructionPassID: "construction-pass-e350",
            refinementPassID: "refinement-pass-e350",
            evaluationPassID: "evaluation-pass-e350",
            validationPassID: "validation-pass-e350",
            planningPassID: "planning-pass-e350",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3AnnotationAndLabelPlanningAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind
                .annotationAndLabelPlanningDomainLineages
        )
        XCTAssertFalse(pipeline.assembly.planning.isEmpty)
        XCTAssertEqual(pipeline.assembly.planningState, .planningReady)
        XCTAssertEqual(
            pipeline.assembly.planningConfidence,
            pipeline.assembly.planning.planningConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamPublicationFacetsAbsent(on: run)
    }

    // MARK: - Domain bindings

    func testAnnotationAndLabelPlanningDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulAnnotationAndLabelPlanning(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0.decision)
                    == .annotationAndLabelPlanningStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0.decision)
                    == .primaryAnnotationAndLabelPlanning
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3AnnotationAndLabelPlanningAssemblyLineageKind.classifying($0.decision)
                    == .secondaryAnnotationAndLabelPlanning
            }
        )
    }
}
