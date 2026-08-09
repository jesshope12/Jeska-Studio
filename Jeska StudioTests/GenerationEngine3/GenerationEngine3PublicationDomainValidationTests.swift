//
//  GenerationEngine3PublicationDomainValidationTests.swift
//  Jeska StudioTests
//
//  E3.58 — Publication domain validation.
//
//  Proves the implemented Publication pipeline (E3.53–E3.57)
//  satisfies PUBLICATION_ARCHITECTURE.md. No Export, rendering, CAM
//  publication readiness writes, or new Publication functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PublicationDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private struct SuccessfulPipeline {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
        let decisionCollection: GenerationEngine3PublicationDecisionCollection
        let strategy: GenerationEngine3PublicationStrategy
        let primary: GenerationEngine3PrimaryPublication
        let secondary: GenerationEngine3SecondaryPublication
        let assembly: GenerationEngine3PublicationAssembly
        let publicationPass: GenerationEngine3PublicationPassIdentity
    }

    private func makeRun(
        runID: String = "run-publication-domain",
        artworkID: String = "artwork-publication-domain",
        configID: String = "config-publication-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-publication-domain"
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
        reference: String = "publication-domain-source"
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
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    /// Authoritative completed-generation + planningReady Annotation inputs admitted by Publication Strategy.
    private func makeAuthoritativeInputs(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-publication-domain",
        constructionPassID: String = "construction-pass-publication-domain",
        refinementPassID: String = "refinement-pass-publication-domain",
        evaluationPassID: String = "evaluation-pass-publication-domain",
        validationPassID: String = "validation-pass-publication-domain",
        planningPassID: String = "planning-pass-publication-domain",
        planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        planningState: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady,
        validationConfidence: GenerationEngine3QualityValidationConfidence = .strong,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
    ) throws -> (
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        regionModel: GenerationEngine3RegionModel,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation,
        qualityValidation: GenerationEngine3QualityValidation,
        annotationAndLabelPlanning: GenerationEngine3AnnotationAndLabelPlanning
    ) {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-publication-domain"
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

        return (
            artworkRepresentation,
            regionModel,
            refinedGeometry,
            paintabilityEvaluation,
            qualityValidation,
            annotationAndLabelPlanning
        )
    }

    /// Full Publication pipeline through Assembly.
    private func runSuccessfulPublication(
        reference: String = "publication-domain-source",
        authoringPassID: String = "authoring-pass-publication-domain",
        constructionPassID: String = "construction-pass-publication-domain",
        refinementPassID: String = "refinement-pass-publication-domain",
        evaluationPassID: String = "evaluation-pass-publication-domain",
        validationPassID: String = "validation-pass-publication-domain",
        planningPassID: String = "planning-pass-publication-domain",
        publicationPassID: String = "publication-pass-publication-domain",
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
            validationPassID: validationPassID,
            planningPassID: planningPassID
        )

        let publicationPass = GenerationEngine3PublicationPassIdentity(publicationPassID)
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication domain validation expected Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication domain validation expected Primary success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary,
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication domain validation expected Secondary success."
            )
        }

        let assemblyResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .publication,
                kind: .contractUnmet,
                detail: "Publication domain validation expected Assembly success."
            )
        }

        return SuccessfulPipeline(
            sourceIdentity: sourceIdentity,
            artworkRepresentation: inputs.artworkRepresentation,
            regionModel: inputs.regionModel,
            refinedGeometry: inputs.refinedGeometry,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            qualityValidation: inputs.qualityValidation,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            decisionCollection: collection,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            assembly: assembly,
            publicationPass: publicationPass
        )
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

    private func emptyPrimary(
        from value: GenerationEngine3PrimaryPublication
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
            publicationConfidence: .ambiguous,
            publicationState: .coherent,
            primaryDecisions: []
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

    private func assertExportAndCAMFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // E3.53–E3.57 organise Publication Decisions without writing CAM facets,
        // advancing lifecycle, or producing Export / rendering artefacts.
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
                "Facet \(slot.rawValue) must remain absent after Publication E3.53–E3.57.",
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


    // MARK: - Full Publication pipeline

    func testSuccessfulPublicationPipelineCompletesWithPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertExportAndCAMFacetsAbsent(on: run)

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
            GenerationEngine3PublicationAssemblyLineageKind.publicationDomainLineages
        )
        XCTAssertEqual(pipeline.assembly.publicationState, .publicationReady)
        XCTAssertEqual(pipeline.assembly.publication.publicationState, .publicationReady)
        XCTAssertFalse(pipeline.assembly.publication.isEmpty)

        // Strategy cannot claim publicationReady; Primary / Secondary remain intermediate.
        XCTAssertNotEqual(pipeline.primary.publicationState, .publicationReady)
        XCTAssertNotEqual(pipeline.secondary.publicationState, .publicationReady)
        XCTAssertEqual(pipeline.strategy.planningState, .planningReady)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    // MARK: - Publication Representation Framework integrity (E3.53)

    func testPublicationFrameworkInvariants() throws {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-fw"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-fw"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3PublicationDecision.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationDecisionCollection.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationDecisionContext.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)

        XCTAssertEqual(
            GenerationEngine3PublicationDecisionCategory.allCases,
            [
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
        )
        XCTAssertEqual(
            GenerationEngine3PublicationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3PublicationState.allCases,
            [.incomplete, .coherent, .publicationReady, .invalidated]
        )

        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("framework.publicationEligibility"),
            category: .publicationEligibility,
            confidence: .moderate,
            descriptor: "primaryPublication.primaryPublicationEligibility:framework",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "planning.annotationEligibility.0"
                )
        )

        let publication = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .moderate,
            publicationState: .publicationReady
        )

        XCTAssertEqual(decision.category, .publicationEligibility)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(publication.decisionCount, 1)
        XCTAssertTrue(
            publication.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-fw")
            )
        )
        XCTAssertTrue(
            publication.belongs(
                to: GenerationEngine3PublicationPassIdentity("publication-pass-fw")
            )
        )
        XCTAssertEqual(try roundTrip(publication), publication)
        XCTAssertEqual(try roundTrip(decision), decision)
        XCTAssertEqual(try roundTrip(collection), collection)
    }

    // MARK: - Ownership boundaries

    func testPublicationOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3PublicationStrategist.domain, .publication)
        XCTAssertEqual(GenerationEngine3PrimaryPublisher.domain, .publication)
        XCTAssertEqual(GenerationEngine3SecondaryPublisher.domain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationAssembler.domain, .publication)

        XCTAssertEqual(GenerationEngine3PublicationStrategy.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PrimaryPublication.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3SecondaryPublication.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationAssembly.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PublicationStrategyDecision.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3PrimaryPublicationDecision.owningDomain, .publication)
        XCTAssertEqual(GenerationEngine3SecondaryPublicationDecision.owningDomain, .publication)

        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .publication
            )
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
        XCTAssertFalse(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .publicationReadiness,
                by: .qualityValidation
            )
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
            .labelPlan,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .publication),
                "Publication must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )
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
    }

    // MARK: - Input / downstream boundaries

    func testPipelineDoesNotMutateCAMOrProduceExportArtefacts() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulPublication(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        assertExportAndCAMFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)

        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.lowercased().contains("export"))
            XCTAssertFalse(decision.descriptor.lowercased().contains("render"))
            XCTAssertFalse(decision.descriptor.contains("visualEvidence"))
            XCTAssertFalse(decision.descriptor.contains("artisticIntent"))
            XCTAssertFalse(decision.descriptor.contains("artworkPlan"))
            XCTAssertFalse(decision.descriptor.contains("sceneObservation"))
            let classified = GenerationEngine3PublicationAssemblyLineageKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Non-mutation

    func testPublicationDoesNotMutateUpstreamAuthoritiesOrStageOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let artworkBefore = inputs.artworkRepresentation
        let regionBefore = inputs.regionModel
        let geometryBefore = inputs.refinedGeometry
        let peBefore = inputs.paintabilityEvaluation
        let qvBefore = inputs.qualityValidation
        let planningBefore = inputs.annotationAndLabelPlanning
        let planningConfidenceBefore = planningBefore.planningConfidence
        let qvConfidenceBefore = qvBefore.validationConfidence
        let peConfidenceBefore = peBefore.evaluationConfidence
        let geometryConfidenceBefore = geometryBefore.refinementConfidence
        let regionConfidenceBefore = regionBefore.constructionConfidence
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        let pipeline = try runSuccessfulPublication(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(pipeline.artworkRepresentation, artworkBefore)
        XCTAssertEqual(pipeline.regionModel, regionBefore)
        XCTAssertEqual(pipeline.refinedGeometry, geometryBefore)
        XCTAssertEqual(pipeline.paintabilityEvaluation, peBefore)
        XCTAssertEqual(pipeline.qualityValidation, qvBefore)
        XCTAssertEqual(pipeline.annotationAndLabelPlanning, planningBefore)

        XCTAssertEqual(pipeline.annotationAndLabelPlanning.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(pipeline.qualityValidation.validationConfidence, qvConfidenceBefore)
        XCTAssertEqual(pipeline.paintabilityEvaluation.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, geometryConfidenceBefore)
        XCTAssertEqual(pipeline.regionModel.constructionConfidence, regionConfidenceBefore)

        XCTAssertEqual(pipeline.strategy.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(pipeline.primary.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(pipeline.secondary.planningConfidence, planningConfidenceBefore)
        XCTAssertEqual(
            pipeline.secondary.primaryPublicationConfidence,
            pipeline.primary.publicationConfidence
        )
        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertNotEqual(pipeline.primary.publicationState, .publicationReady)
        XCTAssertNotEqual(pipeline.secondary.publicationState, .publicationReady)

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    // MARK: - Provenance / lineage

    func testPublicationPreservesProvenanceAndLineageChain() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulPublication(
            reference: "prov-source",
            authoringPassID: "authoring-pass-prov",
            constructionPassID: "construction-pass-prov",
            refinementPassID: "refinement-pass-prov",
            evaluationPassID: "evaluation-pass-prov",
            validationPassID: "validation-pass-prov",
            planningPassID: "planning-pass-prov",
            publicationPassID: "publication-pass-prov",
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
        let publicationPass = GenerationEngine3PublicationPassIdentity("publication-pass-prov")

        XCTAssertEqual(pipeline.assembly.authoringPassIdentity, authoringPass)
        XCTAssertEqual(pipeline.assembly.constructionPassIdentity, constructionPass)
        XCTAssertEqual(pipeline.assembly.refinementPassIdentity, refinementPass)
        XCTAssertEqual(pipeline.assembly.evaluationPassIdentity, evaluationPass)
        XCTAssertEqual(pipeline.assembly.validationPassIdentity, validationPass)
        XCTAssertEqual(pipeline.assembly.planningPassIdentity, planningPass)
        XCTAssertEqual(pipeline.assembly.publicationPassIdentity, publicationPass)

        XCTAssertTrue(pipeline.assembly.publication.preservesArtworkRepresentationLineage(of: authoringPass))
        XCTAssertTrue(pipeline.assembly.publication.preservesRegionModelLineage(of: constructionPass))
        XCTAssertTrue(pipeline.assembly.publication.preservesRefinedGeometryLineage(of: refinementPass))
        XCTAssertTrue(pipeline.assembly.publication.preservesPaintabilityEvaluationLineage(of: evaluationPass))
        XCTAssertTrue(pipeline.assembly.publication.preservesQualityValidationLineage(of: validationPass))
        XCTAssertTrue(pipeline.assembly.publication.preservesAnnotationAndLabelPlanningLineage(of: planningPass))
        XCTAssertTrue(pipeline.assembly.publication.belongs(to: publicationPass))

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.publication.context, expectedContext)

        let planningIDs = Set(pipeline.annotationAndLabelPlanning.orderedDecisions.map(\.identifier))
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(decision.context.belongs(to: publicationPass))
            XCTAssertTrue(decision.context.preservesAnnotationAndLabelPlanningLineage(of: planningPass))
            XCTAssertTrue(decision.context.preservesQualityValidationLineage(of: validationPass))
            XCTAssertTrue(decision.context.preservesPaintabilityEvaluationLineage(of: evaluationPass))
            XCTAssertTrue(decision.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            let sourcePlanning = try XCTUnwrap(decision.sourceAnnotationAndLabelPlanningDecisionIdentifier)
            XCTAssertTrue(planningIDs.contains(sourcePlanning))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourceAnnotationAndLabelPlanningDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourceAnnotationAndLabelPlanningDecisionIdentifier)
        }
    }


    // MARK: - Strategy validation

    func testStrategyRejectsNonPlanningReadyAnnotationAndDoesNotPublish() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run, planningState: .coherent)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for non-planningReady Annotation & Label Planning")
        }

        XCTAssertEqual(error.domain, .publication)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testStrategyRejectsWeakPlanningConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run, planningConfidence: .weak)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for weak planning confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testStrategyRejectsEmptyAnnotationAndLabelPlanning() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let emptyPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: inputs.annotationAndLabelPlanning.context,
            decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
                context: inputs.annotationAndLabelPlanning.context
            ),
            planningConfidence: .strong,
            planningState: .planningReady
        )
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: emptyPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: emptyPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for empty Annotation & Label Planning")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
    }

    func testStrategyDoesNotProducePublicationReadyOrMutateAuthorities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let planningBefore = inputs.annotationAndLabelPlanning
        let qvBefore = inputs.qualityValidation
        let peBefore = inputs.paintabilityEvaluation
        let geometryBefore = inputs.refinedGeometry
        let regionBefore = inputs.regionModel
        let artworkBefore = inputs.artworkRepresentation
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let result = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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
                $0.decision.descriptor.hasPrefix("publicationStrategy.")
            }
        )
        XCTAssertEqual(strategy.planningConfidence, planningBefore.planningConfidence)
        XCTAssertEqual(strategy.planningState, planningBefore.planningState)
        // Strategy carries planningConfidence/planningState only — cannot claim publicationReady.
        XCTAssertFalse(
            strategy.strategyDecisions.contains {
                $0.decision.descriptor.contains("publicationReady")
            }
        )
        XCTAssertEqual(inputs.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(inputs.qualityValidation, qvBefore)
        XCTAssertEqual(inputs.paintabilityEvaluation, peBefore)
        XCTAssertEqual(inputs.refinedGeometry, geometryBefore)
        XCTAssertEqual(inputs.regionModel, regionBefore)
        XCTAssertEqual(inputs.artworkRepresentation, artworkBefore)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    // MARK: - Primary validation

    func testPrimaryProducesEstablishedPublicationDimensionsWithoutPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )
        let planningBefore = inputs.annotationAndLabelPlanning

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryKinds = Set(primary.kinds)
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationEligibility))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationCompleteness))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationStructure))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationRepresentationIntegrity))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationComponentIntegrity))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationProjectionReadiness))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationOrdering))
        XCTAssertTrue(primaryKinds.contains(.primaryPublicationPriority))

        XCTAssertTrue(
            primary.primaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("primaryPublication.")
            }
        )
        XCTAssertFalse(
            primary.primaryDecisions.contains {
                $0.descriptor.hasPrefix("secondaryPublication.")
            }
        )
        XCTAssertNotEqual(primary.publicationState, .publicationReady)
        XCTAssertTrue([.coherent, .incomplete].contains(primary.publicationState))

        for (identifier, bodyBefore) in strategyBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        XCTAssertEqual(inputs.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(primary.planningConfidence, planningBefore.planningConfidence)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testPrimaryFailsClosedOnEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let empty = GenerationEngine3PublicationStrategy(
            sourceIdentity: inputs.annotationAndLabelPlanning.context.sourceIdentity,
            authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: inputs.regionModel.context.constructionPassIdentity,
            refinementPassIdentity: inputs.refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: inputs.paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: inputs.qualityValidation.context.validationPassIdentity,
            planningPassIdentity: inputs.annotationAndLabelPlanning.context.planningPassIdentity,
            publicationPassIdentity: publicationPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            planningConfidence: inputs.annotationAndLabelPlanning.planningConfidence,
            planningState: inputs.annotationAndLabelPlanning.planningState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: empty,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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
        assertExportAndCAMFacetsAbsent(on: run)
    }

    // MARK: - Secondary validation

    func testSecondaryIsComplementaryAndPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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
        let primaryConfidenceBefore = primary.publicationConfidence
        let collectionCountAfterPrimary = collection.count
        let planningBefore = inputs.annotationAndLabelPlanning

        let secondaryResult = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary,
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        XCTAssertEqual(collection.count, collectionCountAfterPrimary + secondary.count)
        XCTAssertEqual(secondary.primaryPublicationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(
            secondary.publicationConfidence,
            try GenerationEngine3SecondaryPublicationPolicy.publicationConfidence(
                from: secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(primary.publicationConfidence, primaryConfidenceBefore)
        XCTAssertNotEqual(secondary.publicationState, .publicationReady)

        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }

        let secondaryKinds = Set(secondary.kinds)
        XCTAssertTrue(secondaryKinds.contains(.secondaryCrossComponentConsistency))
        XCTAssertTrue(secondaryKinds.contains(.secondaryCrossRepresentationConsistency))
        XCTAssertTrue(
            secondaryKinds.contains(.secondaryPublicationLayoutRelationship)
                || secondaryKinds.contains(.secondaryProjectionCompatibility)
                || secondaryKinds.contains(.secondaryPackageConsistency)
                || secondaryKinds.contains(.secondaryAnnotationPublicationRelationship)
        )
        XCTAssertFalse(secondaryKinds.contains(where: { $0.rawValue.hasPrefix("primary") }))

        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("secondaryPublication.")
            }
        )
        XCTAssertEqual(inputs.annotationAndLabelPlanning, planningBefore)
        XCTAssertEqual(secondary.planningConfidence, planningBefore.planningConfidence)
        assertLifecycleRemainsAdmitted(run)
    }

    func testSecondaryFailsClosedOnEmptyPrimaryLeavingCollectionUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let countBefore = collection.count
        let empty = emptyPrimary(
            from: GenerationEngine3PrimaryPublication(
                sourceIdentity: strategy.sourceIdentity,
                authoringPassIdentity: strategy.authoringPassIdentity,
                constructionPassIdentity: strategy.constructionPassIdentity,
                refinementPassIdentity: strategy.refinementPassIdentity,
                evaluationPassIdentity: strategy.evaluationPassIdentity,
                validationPassIdentity: strategy.validationPassIdentity,
                planningPassIdentity: strategy.planningPassIdentity,
                publicationPassIdentity: strategy.publicationPassIdentity,
                configurationIdentity: strategy.configurationIdentity,
                runIdentity: strategy.runIdentity,
                planningConfidence: strategy.planningConfidence,
                planningState: strategy.planningState,
                publicationConfidence: .ambiguous,
                publicationState: .coherent,
                primaryDecisions: []
            )
        )

        let result = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: empty,
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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
        assertExportAndCAMFacetsAbsent(on: run)
    }


    // MARK: - Primary / Secondary isolation

    func testPrimarySecondaryIsolationAndAssemblyIsFirstConsolidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        XCTAssertEqual(collection.count, strategy.count + primary.count)
        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryPublication."))
            XCTAssertFalse(decision.descriptor.hasPrefix("secondaryPublication."))
        }
        XCTAssertNotEqual(primary.publicationState, .publicationReady)

        let secondaryResult = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary,
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryPublication."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryPublication."))
        }
        XCTAssertNotEqual(secondary.publicationState, .publicationReady)

        let assemblyResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.publicationState, .publicationReady)
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryPublication }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryPublication }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(secondary.secondaryDecisions.map(\.identifier))
        )
    }

    // MARK: - Assembly integrity & confidence

    func testAssemblyConsolidatesWithoutCreatingOrRewritingDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .publicationStrategy,
                .primaryPublication,
                .secondaryPublication,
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
                    GenerationEngine3PublicationAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }
    }

    func testAggregatePublicationConfidenceIsWeakestAndMapsState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3PublicationAssemblyPolicy.publicationConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.publicationConfidence, expected)
        XCTAssertEqual(pipeline.assembly.publication.publicationConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.publicationState,
            GenerationEngine3PublicationAssemblyPolicy.publicationState(from: expected)
        )

        XCTAssertEqual(
            pipeline.strategy.planningConfidence,
            pipeline.annotationAndLabelPlanning.planningConfidence
        )
        XCTAssertEqual(
            pipeline.primary.publicationConfidence,
            try GenerationEngine3PrimaryPublicationPolicy.publicationConfidence(
                from: pipeline.primary.primaryDecisions
            )
        )
        XCTAssertEqual(
            pipeline.secondary.publicationConfidence,
            try GenerationEngine3SecondaryPublicationPolicy.publicationConfidence(
                from: pipeline.secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(pipeline.annotationAndLabelPlanning.planningConfidence, .strong)
        XCTAssertEqual(pipeline.qualityValidation.validationConfidence, .strong)
        XCTAssertEqual(pipeline.paintabilityEvaluation.evaluationConfidence, .strong)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, .strong)
        XCTAssertEqual(pipeline.regionModel.constructionConfidence, .strong)

        XCTAssertEqual(
            try GenerationEngine3PublicationAssemblyPolicy.publicationConfidence(
                from: [
                    GenerationEngine3PublicationDecision(
                        identifier: GenerationEngine3PublicationDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "publicationStrategy.publicationConfidence:strong:token",
                        sourceAnnotationAndLabelPlanningDecisionIdentifier:
                            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.1")
                    ),
                    GenerationEngine3PublicationDecision(
                        identifier: GenerationEngine3PublicationDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryPublication.primaryPublicationConfidence:moderate:token",
                        sourceAnnotationAndLabelPlanningDecisionIdentifier:
                            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.2")
                    ),
                ]
            ),
            .moderate
        )
        XCTAssertEqual(
            try GenerationEngine3PublicationAssemblyPolicy.publicationConfidence(
                from: [
                    GenerationEngine3PublicationDecision(
                        identifier: GenerationEngine3PublicationDecisionIdentifier("strong-b"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "publicationStrategy.publicationConfidence:strong:token-b",
                        sourceAnnotationAndLabelPlanningDecisionIdentifier:
                            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.3")
                    ),
                    GenerationEngine3PublicationDecision(
                        identifier: GenerationEngine3PublicationDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "secondaryPublication.secondaryPublicationConfidence:weak:token",
                        sourceAnnotationAndLabelPlanningDecisionIdentifier:
                            GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning.4")
                    ),
                ]
            ),
            .weak
        )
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
    }

    // MARK: - Assembly owns publicationReady

    func testOnlyAssemblyAdvancesDomainStateToPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        // Strategy has planningConfidence/planningState only — never publicationReady.
        XCTAssertFalse(
            strategy.strategyDecisions.contains {
                $0.decision.descriptor.contains("publicationReady")
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        let primaryResult = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }
        XCTAssertNotEqual(primary.publicationState, .publicationReady)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        let secondaryResult = try GenerationEngine3SecondaryPublisher.evaluate(
            primary: primary,
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }
        XCTAssertNotEqual(secondary.publicationState, .publicationReady)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        let assemblyResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.publicationState, .publicationReady)
        XCTAssertEqual(assembly.publication.publicationState, .publicationReady)
        XCTAssertNotEqual(primary.publicationState, .publicationReady)
        XCTAssertNotEqual(secondary.publicationState, .publicationReady)
        // Assembly owns publicationReady as domain product only — does NOT write CAM.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics

    func testPublicationPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulPublication(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let publicationDiagnostics = run.diagnostics.filter { $0.domain == .publication }
        XCTAssertGreaterThanOrEqual(publicationDiagnostics.count, 4)

        XCTAssertTrue(publicationDiagnostics.contains {
            $0.detail.contains("Publication Strategy complete")
        })
        XCTAssertTrue(publicationDiagnostics.contains {
            $0.detail.contains("Primary Publication complete")
        })
        XCTAssertTrue(publicationDiagnostics.contains {
            $0.detail.contains("Secondary Publication complete")
        })
        XCTAssertTrue(publicationDiagnostics.contains {
            $0.detail.contains("Publication assembled")
        })
        XCTAssertTrue(publicationDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(publicationDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(publicationDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })

        let assemblyDiagnostic = try XCTUnwrap(
            publicationDiagnostics.first { $0.detail.contains("Publication assembled") }
        )
        XCTAssertEqual(assemblyDiagnostic.metadata.entries["publicationState"], "publicationReady")
    }

    // MARK: - Determinism

    func testDeterministicPublicationPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-pub", configID: "config-det-pub")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulPublication(
                reference: "deterministic-pub",
                authoringPassID: "authoring-pass-det-pub",
                constructionPassID: "construction-pass-det-pub",
                refinementPassID: "refinement-pass-det-pub",
                evaluationPassID: "evaluation-pass-det-pub",
                validationPassID: "validation-pass-det-pub",
                planningPassID: "planning-pass-det-pub",
                publicationPassID: "publication-pass-det-pub",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return PublicationDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                publicationConfidence: pipeline.assembly.publicationConfidence,
                publicationState: pipeline.assembly.publicationState,
                planningConfidence: pipeline.annotationAndLabelPlanning.planningConfidence,
                validationConfidence: pipeline.qualityValidation.validationConfidence,
                evaluationConfidence: pipeline.paintabilityEvaluation.evaluationConfidence,
                refinementConfidence: pipeline.refinedGeometry.refinementConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness),
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Publication determinism checks.
    nonisolated private struct PublicationDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3PublicationDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3PublicationDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3PublicationDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3PublicationAssemblyLineageKind]
        let assemblyIdentifiers: [GenerationEngine3PublicationDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3PublicationDecisionCategory]
        let publicationConfidence: GenerationEngine3PublicationConfidence
        let publicationState: GenerationEngine3PublicationState
        let planningConfidence: GenerationEngine3AnnotationAndLabelPlanningConfidence
        let validationConfidence: GenerationEngine3QualityValidationConfidence
        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        let refinementConfidence: GenerationEngine3GeometryRefinementConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let publicationPresence: GenerationEngine3FacetPresence
        let labelPlanPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
    }


    // MARK: - Fail-closed ownership / eligibility

    func testPrimaryFailsClosedOnPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: GenerationEngine3PublicationPassIdentity(
                    "publication-pass-a"
                )
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-a"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let countBefore = collection.count
        let result = try GenerationEngine3PrimaryPublisher.evaluate(
            strategy: strategy,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-b"),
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
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMismatchedPublicationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(
            publicationPassID: "publication-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-b"),
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched publication pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedWhenPublicationLineagesIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let publicationPass = GenerationEngine3PublicationPassIdentity(
            "publication-pass-publication-domain"
        )
        var collection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: inputs.annotationAndLabelPlanning.context,
                publicationPassIdentity: publicationPass
            )
        )

        let strategyResult = try GenerationEngine3PublicationStrategist.strategise(
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let emptyPri = emptyPrimary(
            from: GenerationEngine3PrimaryPublication(
                sourceIdentity: strategy.sourceIdentity,
                authoringPassIdentity: strategy.authoringPassIdentity,
                constructionPassIdentity: strategy.constructionPassIdentity,
                refinementPassIdentity: strategy.refinementPassIdentity,
                evaluationPassIdentity: strategy.evaluationPassIdentity,
                validationPassIdentity: strategy.validationPassIdentity,
                planningPassIdentity: strategy.planningPassIdentity,
                publicationPassIdentity: strategy.publicationPassIdentity,
                configurationIdentity: strategy.configurationIdentity,
                runIdentity: strategy.runIdentity,
                planningConfidence: strategy.planningConfidence,
                planningState: strategy.planningState,
                publicationConfidence: .ambiguous,
                publicationState: .coherent,
                primaryDecisions: []
            )
        )
        let emptySec = GenerationEngine3SecondaryPublication(
            sourceIdentity: strategy.sourceIdentity,
            authoringPassIdentity: strategy.authoringPassIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            validationPassIdentity: strategy.validationPassIdentity,
            planningPassIdentity: strategy.planningPassIdentity,
            publicationPassIdentity: strategy.publicationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            planningConfidence: strategy.planningConfidence,
            planningState: strategy.planningState,
            primaryPublicationConfidence: .ambiguous,
            publicationConfidence: .ambiguous,
            publicationState: .coherent,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: strategy,
            primary: emptyPri,
            secondary: emptySec,
            annotationAndLabelPlanning: inputs.annotationAndLabelPlanning,
            qualityValidation: inputs.qualityValidation,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            publicationPassIdentity: publicationPass,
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
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnEmptyStrategyPrimaryAndSecondary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let emptyStrategyResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: emptyStrategy(from: pipeline.strategy),
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = emptyStrategyResult else {
            return XCTFail("Expected Assembly rejection for empty Strategy")
        }
        XCTAssertNil(emptyStrategyResult.assembly)

        let emptyPrimaryResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: replacingPrimary(pipeline.primary, decisions: []),
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = emptyPrimaryResult else {
            return XCTFail("Expected Assembly rejection for empty Primary")
        }
        XCTAssertNil(emptyPrimaryResult.assembly)

        let emptySecondaryResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: replacingSecondary(pipeline.secondary, decisions: []),
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = emptySecondaryResult else {
            return XCTFail("Expected Assembly rejection for empty Secondary")
        }
        XCTAssertNil(emptySecondaryResult.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnForeignAuthority() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        var foreignRun = makeRun(
            runID: "run-publication-domain-foreign",
            artworkID: "artwork-publication-domain-foreign",
            configID: "config-publication-domain-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try runSuccessfulPublication(
            reference: "publication-domain-source-foreign",
            into: &foreignRun,
            diagnostics: &foreignDiagnostics
        )

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: foreign.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for foreign authority")
        }

        XCTAssertEqual(error.domain, .publication)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
    }

    func testAssemblyFailsClosedOnDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        var corruptedDecisions = pipeline.strategy.strategyDecisions
        let original = corruptedDecisions[0]
        let corruptedFramework = GenerationEngine3PublicationDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "notAValidAssemblyLineage.descriptor",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                original.sourceAnnotationAndLabelPlanningDecisionIdentifier,
            sourceQualityValidationDecisionIdentifier:
                original.sourceQualityValidationDecisionIdentifier
        )
        corruptedDecisions[0] = try GenerationEngine3PublicationStrategyDecision(
            kind: original.kind,
            decision: corruptedFramework
        )
        let corruptedStrategy = GenerationEngine3PublicationStrategy(
            sourceIdentity: pipeline.strategy.sourceIdentity,
            authoringPassIdentity: pipeline.strategy.authoringPassIdentity,
            constructionPassIdentity: pipeline.strategy.constructionPassIdentity,
            refinementPassIdentity: pipeline.strategy.refinementPassIdentity,
            evaluationPassIdentity: pipeline.strategy.evaluationPassIdentity,
            validationPassIdentity: pipeline.strategy.validationPassIdentity,
            planningPassIdentity: pipeline.strategy.planningPassIdentity,
            publicationPassIdentity: pipeline.strategy.publicationPassIdentity,
            configurationIdentity: pipeline.strategy.configurationIdentity,
            runIdentity: pipeline.strategy.runIdentity,
            planningConfidence: pipeline.strategy.planningConfidence,
            planningState: pipeline.strategy.planningState,
            strategyDecisions: corruptedDecisions
        )

        var rebuilt = GenerationEngine3PublicationDecisionCollection(
            context: pipeline.decisionCollection.context
        )
        for decision in pipeline.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: corruptedStrategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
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
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnBodyMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let original = try XCTUnwrap(pipeline.strategy.strategyDecisions.first)
        var bodyMismatch = GenerationEngine3PublicationDecisionCollection(
            context: pipeline.decisionCollection.context
        )
        for decision in pipeline.decisionCollection.ordered {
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

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: bodyMismatch,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for body mismatch")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedWhenPrimaryOrSecondaryClaimsPublicationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let primaryReady = replacingPrimary(pipeline.primary, state: .publicationReady)
        let secondaryReady = replacingSecondary(pipeline.secondary, state: .publicationReady)

        let primaryResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: primaryReady,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = primaryResult else {
            return XCTFail("Expected Assembly rejection when Primary claims publicationReady")
        }
        XCTAssertNil(primaryResult.assembly)

        let secondaryResult = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: secondaryReady,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = secondaryResult else {
            return XCTFail("Expected Assembly rejection when Secondary claims publicationReady")
        }
        XCTAssertNil(secondaryResult.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnNonPlanningReadyAnnotation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let coherentPlanning = try GenerationEngine3AnnotationAndLabelPlanning(
            context: pipeline.annotationAndLabelPlanning.context,
            decisions: pipeline.annotationAndLabelPlanning.decisions,
            planningConfidence: pipeline.annotationAndLabelPlanning.planningConfidence,
            planningState: .coherent
        )

        let result = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: coherentPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for non-planningReady Annotation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnConfidenceMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        let mismatched: GenerationEngine3PublicationConfidence =
            pipeline.primary.publicationConfidence == .strong ? .weak : .strong

        let secondaryMismatch = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: replacingSecondary(pipeline.secondary, primaryConfidence: mismatched),
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = secondaryMismatch else {
            return XCTFail("Expected Assembly rejection for Secondary primaryConfidence mismatch")
        }
        XCTAssertNil(secondaryMismatch.assembly)

        let primaryConflicting = try GenerationEngine3PublicationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: replacingPrimary(pipeline.primary, confidence: .conflicting),
            secondary: pipeline.secondary,
            annotationAndLabelPlanning: pipeline.annotationAndLabelPlanning,
            qualityValidation: pipeline.qualityValidation,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            publicationPassIdentity: pipeline.publicationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )
        guard case .rejected = primaryConflicting else {
            return XCTFail("Expected Assembly rejection for conflicting Primary confidence")
        }
        XCTAssertNil(primaryConflicting.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }


    // MARK: - Downstream boundary

    func testPublicationReadyExposesOnlyExportEligibleDomainProduct() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(pipeline.assembly.publicationState, .publicationReady)
        XCTAssertFalse(pipeline.assembly.publication.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.publicationConfidence,
            pipeline.assembly.publication.publicationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        // publicationReady means Publication completed as Export-eligible domain product —
        // not exported, rendered, or written into CAM publicationReadiness.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        assertLifecycleRemainsAdmitted(run)

        let encoded = try JSONEncoder().encode(pipeline.assembly)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("ExportPackage"))
        XCTAssertFalse(json.contains("RenderedLabel"))
        XCTAssertFalse(json.contains("RenderedArtwork"))
        XCTAssertFalse(json.contains("CommercialPublication"))
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy {
                !$0.descriptor.lowercased().contains("export")
                    && !$0.descriptor.lowercased().contains("render")
            }
        )

        XCTAssertEqual(GenerationEngine3Publication.owningDomain, .publication)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(
            pipeline.assembly.planningPassIdentity,
            pipeline.annotationAndLabelPlanning.context.planningPassIdentity
        )
        XCTAssertFalse(run.diagnostics.filter { $0.domain == .publication }.isEmpty)
    }

    // MARK: - Regression coverage E3.53 – E3.57

    func testRegressionE353PublicationFramework() throws {
        let context = GenerationEngine3PublicationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-e353"),
            runIdentity: GenerationEngine3RunIdentity("run-e353"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-e353"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-e353"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-e353"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e353"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e353"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-e353"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-e353"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-e353"),
            publicationPassIdentity: GenerationEngine3PublicationPassIdentity("publication-pass-e353")
        )
        var collection = GenerationEngine3PublicationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3PublicationDecisionIdentifier("framework.publicationEligibility"),
            category: .publicationEligibility,
            confidence: .moderate,
            descriptor: "primaryPublication.primaryPublicationEligibility:framework",
            sourceAnnotationAndLabelPlanningDecisionIdentifier:
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "planning.annotationEligibility.0"
                )
        )

        let publication = try GenerationEngine3Publication(
            context: context,
            decisions: collection,
            publicationConfidence: .moderate,
            publicationState: .publicationReady
        )

        XCTAssertEqual(decision.category, .publicationEligibility)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(publication.decisionCount, 1)
        XCTAssertTrue(
            publication.preservesAnnotationAndLabelPlanningLineage(
                of: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-e353")
            )
        )
        XCTAssertEqual(try roundTrip(publication), publication)
    }

    func testRegressionE354PublicationStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(
            reference: "e354",
            constructionPassID: "construction-pass-e354",
            refinementPassID: "refinement-pass-e354",
            evaluationPassID: "evaluation-pass-e354",
            validationPassID: "validation-pass-e354",
            planningPassID: "planning-pass-e354",
            publicationPassID: "publication-pass-e354",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("publicationStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourceAnnotationAndLabelPlanningDecisionIdentifier != nil
            }
        )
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
        XCTAssertEqual(pipeline.strategy.planningState, .planningReady)
        XCTAssertFalse(
            pipeline.strategy.strategyDecisions.contains {
                $0.decision.descriptor.contains("publicationReady")
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testRegressionE355PrimaryPublication() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(
            reference: "e355",
            constructionPassID: "construction-pass-e355",
            refinementPassID: "refinement-pass-e355",
            evaluationPassID: "evaluation-pass-e355",
            validationPassID: "validation-pass-e355",
            planningPassID: "planning-pass-e355",
            publicationPassID: "publication-pass-e355",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryPublication.")
            }
        )
        XCTAssertNotEqual(pipeline.primary.publicationState, .publicationReady)
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testRegressionE356SecondaryPublication() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(
            reference: "e356",
            constructionPassID: "construction-pass-e356",
            refinementPassID: "refinement-pass-e356",
            evaluationPassID: "evaluation-pass-e356",
            validationPassID: "validation-pass-e356",
            planningPassID: "planning-pass-e356",
            publicationPassID: "publication-pass-e356",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryPublication.")
            }
        )
        XCTAssertEqual(
            pipeline.secondary.primaryPublicationConfidence,
            pipeline.primary.publicationConfidence
        )
        XCTAssertNotEqual(pipeline.secondary.publicationState, .publicationReady)
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testRegressionE357PublicationAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(
            reference: "e357",
            constructionPassID: "construction-pass-e357",
            refinementPassID: "refinement-pass-e357",
            evaluationPassID: "evaluation-pass-e357",
            validationPassID: "validation-pass-e357",
            planningPassID: "planning-pass-e357",
            publicationPassID: "publication-pass-e357",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3PublicationAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3PublicationAssemblyLineageKind.publicationDomainLineages
        )
        XCTAssertFalse(pipeline.assembly.publication.isEmpty)
        XCTAssertEqual(pipeline.assembly.publicationState, .publicationReady)
        XCTAssertEqual(
            pipeline.assembly.publicationConfidence,
            pipeline.assembly.publication.publicationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        assertLifecycleRemainsAdmitted(run)
        assertExportAndCAMFacetsAbsent(on: run)
    }

    // MARK: - Domain bindings

    func testPublicationDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPublication(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3PublicationAssemblyLineageKind.classifying($0.decision)
                    == .publicationStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3PublicationAssemblyLineageKind.classifying($0.decision)
                    == .primaryPublication
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3PublicationAssemblyLineageKind.classifying($0.decision)
                    == .secondaryPublication
            }
        )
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
}
