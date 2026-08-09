//
//  GenerationEngine3QualityValidationDomainValidationTests.swift
//  Jeska StudioTests
//
//  E3.44 — Quality Validation domain validation.
//
//  Proves the implemented Quality Validation pipeline (E3.39–E3.43)
//  satisfies QUALITY_VALIDATION_ARCHITECTURE.md. No Annotation, Label Planning,
//  Publication, or generation behaviour is exercised. No new Quality Validation
//  functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3QualityValidationDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private struct SuccessfulPipeline {
        let sourceIdentity: GenerationEngine3SourceIdentity
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let decisionCollection: GenerationEngine3QualityValidationDecisionCollection
        let strategy: GenerationEngine3QualityValidationStrategy
        let primary: GenerationEngine3PrimaryQualityValidation
        let secondary: GenerationEngine3SecondaryQualityValidation
        let assembly: GenerationEngine3QualityValidationAssembly
        let validationPass: GenerationEngine3QualityValidationPassIdentity
    }

    private func makeRun(
        runID: String = "run-qv-domain",
        artworkID: String = "artwork-qv-domain",
        configID: String = "config-qv-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-qv-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "qv-domain-source"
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
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    /// Authoritative completed-generation inputs admitted by Quality Validation Strategy.
    private func makeAuthoritativeInputs(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-qv-domain",
        constructionPassID: String = "construction-pass-qv-domain",
        refinementPassID: String = "refinement-pass-qv-domain",
        evaluationPassID: String = "evaluation-pass-qv-domain",
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
    ) throws -> (
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        regionModel: GenerationEngine3RegionModel,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
    ) {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-qv-domain"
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
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.structuralPaintability.0"),
            category: .structuralPaintability,
            confidence: .moderate,
            descriptor: "secondaryPaintabilityEvaluation.structuralPaintability:page",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )

        return (artworkRepresentation, regionModel, refinedGeometry, paintabilityEvaluation)
    }

    /// Full Quality Validation pipeline through Assembly.
    private func runSuccessfulQualityValidation(
        reference: String = "qv-domain-source",
        authoringPassID: String = "authoring-pass-qv-domain",
        constructionPassID: String = "construction-pass-qv-domain",
        refinementPassID: String = "refinement-pass-qv-domain",
        evaluationPassID: String = "evaluation-pass-qv-domain",
        validationPassID: String = "validation-pass-qv-domain",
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
            evaluationPassID: evaluationPassID
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation domain validation expected Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation domain validation expected Primary success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: primary,
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation domain validation expected Secondary success."
            )
        }

        let assemblyResult = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Quality Validation domain validation expected Assembly success."
            )
        }

        return SuccessfulPipeline(
            sourceIdentity: sourceIdentity,
            artworkRepresentation: inputs.artworkRepresentation,
            regionModel: inputs.regionModel,
            refinedGeometry: inputs.refinedGeometry,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            decisionCollection: collection,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            assembly: assembly,
            validationPass: validationPass
        )
    }

    private func assertDownstreamFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // E3.39–E3.43 organise Quality Validation Decisions without writing CAM
        // facets or advancing lifecycle. Annotation / Publication remain unstarted.
        let slots: [GenerationEngine3FacetSlot] = [
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in slots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Quality Validation E3.39–E3.43.",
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

    // MARK: - Full Quality Validation pipeline

    func testSuccessfulQualityValidationPipelineCompletesWithValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertDownstreamFacetsAbsent(on: run)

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
            GenerationEngine3QualityValidationAssemblyLineageKind.qualityValidationDomainLineages
        )
        XCTAssertEqual(pipeline.assembly.validationState, .validationReady)
        XCTAssertEqual(pipeline.assembly.validation.validationState, .validationReady)
        XCTAssertFalse(pipeline.assembly.validation.isEmpty)

        // Strategy / Primary / Secondary remain intermediate.
        XCTAssertNotEqual(pipeline.primary.validationState, .validationReady)
        XCTAssertNotEqual(pipeline.secondary.validationState, .validationReady)
    }

    // MARK: - Quality Validation Representation Framework integrity (E3.39)

    func testQualityValidationFrameworkInvariants() throws {
        let context = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3QualityValidationDecision.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationDecisionCollection.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationDecisionContext.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidation.owningDomain, .qualityValidation)

        XCTAssertEqual(
            GenerationEngine3QualityValidationDecisionCategory.allCases,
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
                .validationReadiness,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationState.allCases,
            [.incomplete, .coherent, .validationReady, .invalidated]
        )

        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("framework.overallCoherence"),
            category: .overallCoherence,
            confidence: .moderate,
            descriptor: "primaryQualityValidation.primaryOverallCoherence:framework",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )

        let validation = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .moderate,
            validationState: .validationReady
        )

        XCTAssertEqual(decision.category, .overallCoherence)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(validation.decisionCount, 1)
        XCTAssertTrue(
            validation.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw")
            )
        )
        XCTAssertTrue(
            validation.belongs(
                to: GenerationEngine3QualityValidationPassIdentity("validation-pass-fw")
            )
        )
        XCTAssertEqual(try roundTrip(validation), validation)
        XCTAssertEqual(try roundTrip(decision), decision)
        XCTAssertEqual(try roundTrip(collection), collection)
    }

    // MARK: - Ownership boundaries

    func testQualityValidationOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3QualityValidationStrategist.domain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3PrimaryQualityValidator.domain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3SecondaryQualityValidator.domain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationAssembler.domain, .qualityValidation)

        XCTAssertEqual(GenerationEngine3QualityValidationStrategy.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3PrimaryQualityValidation.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3SecondaryQualityValidation.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationAssembly.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3QualityValidationStrategyDecision.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3PrimaryQualityValidationDecision.owningDomain, .qualityValidation)
        XCTAssertEqual(GenerationEngine3SecondaryQualityValidationDecision.owningDomain, .qualityValidation)

        // Quality Validation may write qualityRecord only — not finished publication readiness.
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .qualityRecord,
                by: .qualityValidation
            )
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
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
            .labelPlan,
            .publicationReadiness,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .qualityValidation),
                "Quality Validation must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .paintabilityFindings),
            [.paintabilityEvaluation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.publication]
        )
    }

    // MARK: - Input / downstream boundaries

    func testPipelineDoesNotConsumeUpstreamLeakageOrProduceDownstreamArtefacts() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulQualityValidation(
            into: &run,
            diagnostics: &diagnostics
        )

        // CAM facets / identity / provenance unchanged by Quality Validation.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        assertDownstreamFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        // Downstream Annotation / Publication slots remain absent.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)

        // Descriptor lineage stays inside Quality Validation subsystems.
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.lowercased().contains("annotation"))
            XCTAssertFalse(decision.descriptor.lowercased().contains("publication"))
            XCTAssertFalse(decision.descriptor.lowercased().contains("labelplan"))
            XCTAssertFalse(decision.descriptor.lowercased().contains("export"))
            XCTAssertFalse(decision.descriptor.contains("visualEvidence"))
            XCTAssertFalse(decision.descriptor.contains("artisticIntent"))
            XCTAssertFalse(decision.descriptor.contains("artworkPlan"))
            let classified = GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Non-mutation

    func testQualityValidationDoesNotMutateUpstreamAuthoritiesOrConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let artworkBefore = inputs.artworkRepresentation
        let regionBefore = inputs.regionModel
        let geometryBefore = inputs.refinedGeometry
        let peBefore = inputs.paintabilityEvaluation
        let peConfidenceBefore = peBefore.evaluationConfidence
        let geometryConfidenceBefore = geometryBefore.refinementConfidence
        let regionConfidenceBefore = regionBefore.constructionConfidence
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        let pipeline = try runSuccessfulQualityValidation(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(pipeline.artworkRepresentation, artworkBefore)
        XCTAssertEqual(pipeline.regionModel, regionBefore)
        XCTAssertEqual(pipeline.refinedGeometry, geometryBefore)
        XCTAssertEqual(pipeline.paintabilityEvaluation, peBefore)

        XCTAssertEqual(pipeline.paintabilityEvaluation.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, geometryConfidenceBefore)
        XCTAssertEqual(pipeline.regionModel.constructionConfidence, regionConfidenceBefore)

        XCTAssertEqual(pipeline.strategy.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(pipeline.primary.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(pipeline.secondary.evaluationConfidence, peConfidenceBefore)

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Provenance / lineage

    func testQualityValidationPreservesProvenanceAndLineageChain() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulQualityValidation(
            reference: "prov-source",
            authoringPassID: "authoring-pass-prov",
            constructionPassID: "construction-pass-prov",
            refinementPassID: "refinement-pass-prov",
            evaluationPassID: "evaluation-pass-prov",
            validationPassID: "validation-pass-prov",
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

        // Authoring → Construction → Refinement → PE → Strategy → Primary → Secondary → Assembly
        XCTAssertEqual(pipeline.assembly.authoringPassIdentity, authoringPass)
        XCTAssertEqual(pipeline.assembly.constructionPassIdentity, constructionPass)
        XCTAssertEqual(pipeline.assembly.refinementPassIdentity, refinementPass)
        XCTAssertEqual(pipeline.assembly.evaluationPassIdentity, evaluationPass)
        XCTAssertEqual(pipeline.assembly.validationPassIdentity, validationPass)

        XCTAssertTrue(pipeline.assembly.validation.preservesArtworkRepresentationLineage(of: authoringPass))
        XCTAssertTrue(pipeline.assembly.validation.preservesRegionModelLineage(of: constructionPass))
        XCTAssertTrue(pipeline.assembly.validation.preservesRefinedGeometryLineage(of: refinementPass))
        XCTAssertTrue(pipeline.assembly.validation.preservesPaintabilityEvaluationLineage(of: evaluationPass))
        XCTAssertTrue(pipeline.assembly.validation.belongs(to: validationPass))

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.validation.context, expectedContext)

        let peIDs = Set(pipeline.paintabilityEvaluation.orderedDecisions.map(\.identifier))
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(decision.context.belongs(to: validationPass))
            XCTAssertTrue(decision.context.preservesPaintabilityEvaluationLineage(of: evaluationPass))
            XCTAssertTrue(decision.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            let sourceEvaluation = try XCTUnwrap(decision.sourcePaintabilityEvaluationDecisionIdentifier)
            XCTAssertTrue(peIDs.contains(sourceEvaluation))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourcePaintabilityEvaluationDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourcePaintabilityEvaluationDecisionIdentifier)
        }
    }

    // MARK: - Strategy validation

    func testStrategyRejectsNonValidationReadyPaintabilityEvaluationAndDoesNotValidate() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run, evaluationState: .coherent)
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                    "validation-pass-qv-domain"
                )
            )
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                "validation-pass-qv-domain"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for non-validationReady PE")
        }

        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    func testStrategyRejectsEmptyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let emptyPE = GenerationEngine3PaintabilityEvaluation(
            context: inputs.paintabilityEvaluation.context,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: emptyPE.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                    "validation-pass-qv-domain"
                )
            )
        )

        let result = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: emptyPE,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                "validation-pass-qv-domain"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for empty Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
    }

    func testStrategyDoesNotProduceValidationReadyOrMutateAuthorities() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let peBefore = inputs.paintabilityEvaluation
        let geometryBefore = inputs.refinedGeometry
        let regionBefore = inputs.regionModel
        let artworkBefore = inputs.artworkRepresentation
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                    "validation-pass-qv-domain"
                )
            )
        )

        let result = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                "validation-pass-qv-domain"
            ),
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
                $0.decision.descriptor.hasPrefix("qualityValidationStrategy.")
            }
        )
        XCTAssertEqual(inputs.paintabilityEvaluation, peBefore)
        XCTAssertEqual(inputs.refinedGeometry, geometryBefore)
        XCTAssertEqual(inputs.regionModel, regionBefore)
        XCTAssertEqual(inputs.artworkRepresentation, artworkBefore)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Primary validation

    func testPrimaryProducesEstablishedValidationDimensionsWithoutValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )
        let peBefore = inputs.paintabilityEvaluation

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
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

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryKinds = Set(primary.kinds)
        XCTAssertTrue(primaryKinds.contains(.primaryOverallCoherence))
        XCTAssertTrue(primaryKinds.contains(.primaryStructuralConsistency))
        XCTAssertTrue(primaryKinds.contains(.primaryRegionCompleteness))
        XCTAssertTrue(primaryKinds.contains(.primaryGeometryConsistency))
        XCTAssertTrue(primaryKinds.contains(.primaryPaintabilityResultIntegrity))
        XCTAssertTrue(primaryKinds.contains(.primaryArtworkCompleteness))
        XCTAssertTrue(primaryKinds.contains(.primaryInternalConsistency))
        XCTAssertTrue(primaryKinds.contains(.primaryGenerationIntegrity))
        XCTAssertTrue(primaryKinds.contains(.primaryColourPaletteConsistency))

        XCTAssertTrue(
            primary.primaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("primaryQualityValidation.")
            }
        )
        XCTAssertFalse(
            primary.primaryDecisions.contains {
                $0.descriptor.hasPrefix("secondaryQualityValidation.")
            }
        )
        XCTAssertNotEqual(primary.validationState, .validationReady)

        for (identifier, bodyBefore) in strategyBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        XCTAssertEqual(inputs.paintabilityEvaluation, peBefore)
        XCTAssertEqual(primary.evaluationConfidence, peBefore.evaluationConfidence)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    func testPrimaryFailsClosedOnEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        let emptyStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: inputs.paintabilityEvaluation.context.sourceIdentity,
            authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: inputs.regionModel.context.constructionPassIdentity,
            refinementPassIdentity: inputs.refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: inputs.paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: validationPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            evaluationConfidence: inputs.paintabilityEvaluation.evaluationConfidence,
            evaluationState: inputs.paintabilityEvaluation.evaluationState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: emptyStrategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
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
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Secondary validation

    func testSecondaryIsComplementaryAndPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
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
        let primaryConfidenceBefore = primary.validationConfidence
        let collectionCountAfterPrimary = collection.count
        let peBefore = inputs.paintabilityEvaluation

        let secondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: primary,
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        XCTAssertEqual(collection.count, collectionCountAfterPrimary + secondary.count)
        XCTAssertEqual(secondary.primaryValidationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(
            secondary.validationConfidence,
            try GenerationEngine3SecondaryQualityValidationPolicy.validationConfidence(
                from: secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(primary.validationConfidence, primaryConfidenceBefore)
        XCTAssertNotEqual(secondary.validationState, .validationReady)

        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }

        let secondaryKinds = Set(secondary.kinds)
        XCTAssertTrue(secondaryKinds.contains(.secondaryCrossRepresentationConsistency))
        XCTAssertTrue(secondaryKinds.contains(.secondaryRegionGeometryRelationship))
        XCTAssertTrue(secondaryKinds.contains(.secondaryGeometryPaintabilityRelationship))
        XCTAssertTrue(secondaryKinds.contains(.secondaryArtworkRegionRelationship))
        XCTAssertTrue(secondaryKinds.contains(.secondaryCrossStageLineageIntegrity))
        XCTAssertFalse(secondaryKinds.contains(where: { $0.rawValue.hasPrefix("primary") }))

        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("secondaryQualityValidation.")
            }
        )
        XCTAssertEqual(inputs.paintabilityEvaluation, peBefore)
        XCTAssertEqual(secondary.evaluationConfidence, peBefore.evaluationConfidence)
        assertLifecycleRemainsAdmitted(run)
    }

    func testSecondaryFailsClosedOnEmptyPrimaryLeavingCollectionUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let countBefore = collection.count
        let emptyPrimary = GenerationEngine3PrimaryQualityValidation(
            sourceIdentity: strategy.sourceIdentity,
            authoringPassIdentity: strategy.authoringPassIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            validationPassIdentity: strategy.validationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            evaluationConfidence: strategy.evaluationConfidence,
            evaluationState: strategy.evaluationState,
            validationConfidence: .ambiguous,
            validationState: .coherent,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: emptyPrimary,
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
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
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Primary / Secondary isolation

    func testPrimarySecondaryIsolationAndAssemblyIsFirstConsolidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        // Primary must not emit Secondary descriptors / depend on Secondary.
        XCTAssertEqual(collection.count, strategy.count + primary.count)
        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryQualityValidation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("secondaryQualityValidation."))
        }
        XCTAssertNotEqual(primary.validationState, .validationReady)

        let secondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: primary,
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryQualityValidation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryQualityValidation."))
        }
        XCTAssertNotEqual(secondary.validationState, .validationReady)

        // Assembly is the first stage that consolidates both lineages into validationReady.
        let assemblyResult = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.validationState, .validationReady)
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryQualityValidation }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryQualityValidation }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(secondary.secondaryDecisions.map(\.identifier))
        )
    }

    // MARK: - Assembly integrity & confidence

    func testAssemblyConsolidatesWithoutCreatingOrRewritingDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .qualityValidationStrategy,
                .primaryQualityValidation,
                .secondaryQualityValidation,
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
                    GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }
    }

    func testAggregateQualityValidationConfidenceIsWeakestAndDoesNotFalselyValidate() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3QualityValidationAssemblyPolicy.validationConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.validationConfidence, expected)
        XCTAssertEqual(pipeline.assembly.validation.validationConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.validationState,
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: expected)
        )

        // Upstream confidence remains outside Assembly ownership / upgrade.
        XCTAssertEqual(
            pipeline.strategy.evaluationConfidence,
            pipeline.paintabilityEvaluation.evaluationConfidence
        )
        XCTAssertEqual(
            pipeline.primary.validationConfidence,
            try GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(
                from: pipeline.primary.primaryDecisions
            )
        )
        XCTAssertEqual(
            pipeline.secondary.validationConfidence,
            try GenerationEngine3SecondaryQualityValidationPolicy.validationConfidence(
                from: pipeline.secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(
            pipeline.refinedGeometry.refinementConfidence,
            .strong
        )
        XCTAssertEqual(
            pipeline.regionModel.constructionConfidence,
            .strong
        )

        XCTAssertEqual(
            try GenerationEngine3QualityValidationAssemblyPolicy.validationConfidence(
                from: [
                    GenerationEngine3QualityValidationDecision(
                        identifier: GenerationEngine3QualityValidationDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "qualityValidationStrategy.validationConfidence:strong:token",
                        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                            "evaluation.1"
                        )
                    ),
                    GenerationEngine3QualityValidationDecision(
                        identifier: GenerationEngine3QualityValidationDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryQualityValidation.primaryValidationConfidence:moderate:token",
                        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                            "evaluation.2"
                        )
                    ),
                ]
            ),
            .moderate
        )
        XCTAssertEqual(
            try GenerationEngine3QualityValidationAssemblyPolicy.validationConfidence(
                from: [
                    GenerationEngine3QualityValidationDecision(
                        identifier: GenerationEngine3QualityValidationDecisionIdentifier("strong-b"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "qualityValidationStrategy.validationConfidence:strong:token-b",
                        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                            "evaluation.3"
                        )
                    ),
                    GenerationEngine3QualityValidationDecision(
                        identifier: GenerationEngine3QualityValidationDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "secondaryQualityValidation.secondaryValidationConfidence:weak:token",
                        sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                            "evaluation.4"
                        )
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: .strong),
            .validationReady
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: .moderate),
            .validationReady
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: .conflicting),
            .incomplete
        )
    }

    // MARK: - Assembly owns validationReady

    func testOnlyAssemblyAdvancesDomainStateToValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        assertLifecycleRemainsAdmitted(run)

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }
        XCTAssertNotEqual(primary.validationState, .validationReady)
        assertLifecycleRemainsAdmitted(run)

        let secondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: primary,
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }
        XCTAssertNotEqual(secondary.validationState, .validationReady)
        assertLifecycleRemainsAdmitted(run)

        // No authoritative QualityValidation / validationReady before Assembly.
        let assemblyResult = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.validationState, .validationReady)
        XCTAssertEqual(assembly.validation.validationState, .validationReady)
        XCTAssertNotEqual(primary.validationState, .validationReady)
        XCTAssertNotEqual(secondary.validationState, .validationReady)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics

    func testQualityValidationPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulQualityValidation(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let qvDiagnostics = run.diagnostics.filter { $0.domain == .qualityValidation }
        XCTAssertGreaterThanOrEqual(qvDiagnostics.count, 4)

        XCTAssertTrue(qvDiagnostics.contains { $0.detail.contains("Quality Validation Strategy complete") })
        XCTAssertTrue(qvDiagnostics.contains { $0.detail.contains("Primary Quality Validation complete") })
        XCTAssertTrue(qvDiagnostics.contains { $0.detail.contains("Secondary Quality Validation complete") })
        XCTAssertTrue(qvDiagnostics.contains { $0.detail.contains("Quality Validation assembled") })
        XCTAssertTrue(qvDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(qvDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(qvDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })

        let assemblyDiagnostic = try XCTUnwrap(
            qvDiagnostics.first { $0.detail.contains("Quality Validation assembled") }
        )
        XCTAssertEqual(assemblyDiagnostic.metadata.entries["validationState"], "validationReady")
    }

    // MARK: - Determinism

    func testDeterministicQualityValidationPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-qv", configID: "config-det-qv")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulQualityValidation(
                reference: "deterministic-qv",
                authoringPassID: "authoring-pass-det-qv",
                constructionPassID: "construction-pass-det-qv",
                refinementPassID: "refinement-pass-det-qv",
                evaluationPassID: "evaluation-pass-det-qv",
                validationPassID: "validation-pass-det-qv",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return QualityValidationDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                validationConfidence: pipeline.assembly.validationConfidence,
                validationState: pipeline.assembly.validationState,
                evaluationConfidence: pipeline.paintabilityEvaluation.evaluationConfidence,
                refinementConfidence: pipeline.refinedGeometry.refinementConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord),
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Quality Validation determinism checks.
    nonisolated private struct QualityValidationDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3QualityValidationAssemblyLineageKind]
        let assemblyIdentifiers: [GenerationEngine3QualityValidationDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3QualityValidationDecisionCategory]
        let validationConfidence: GenerationEngine3QualityValidationConfidence
        let validationState: GenerationEngine3QualityValidationState
        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        let refinementConfidence: GenerationEngine3GeometryRefinementConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let qualityPresence: GenerationEngine3FacetPresence
        let labelPlanPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testPrimaryFailsClosedOnPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let inputs = try makeAuthoritativeInputs(for: run)
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                    "validation-pass-a"
                )
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-a"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let countBefore = collection.count
        let result = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-b"),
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
        assertDownstreamFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMismatchedValidationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(
            validationPassID: "validation-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-b"),
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched validation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedWhenValidationLineagesIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let inputs = try makeAuthoritativeInputs(for: run)
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-qv-domain")
        var collection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: inputs.paintabilityEvaluation.context,
                authoringPassIdentity: inputs.artworkRepresentation.context.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )

        // Strategy only — Primary / Secondary lineages missing.
        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let emptyPrimary = GenerationEngine3PrimaryQualityValidation(
            sourceIdentity: strategy.sourceIdentity,
            authoringPassIdentity: strategy.authoringPassIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            validationPassIdentity: strategy.validationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            evaluationConfidence: strategy.evaluationConfidence,
            evaluationState: strategy.evaluationState,
            validationConfidence: .ambiguous,
            validationState: .coherent,
            primaryDecisions: []
        )
        let emptySecondary = GenerationEngine3SecondaryQualityValidation(
            sourceIdentity: strategy.sourceIdentity,
            authoringPassIdentity: strategy.authoringPassIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            validationPassIdentity: strategy.validationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            evaluationConfidence: strategy.evaluationConfidence,
            evaluationState: strategy.evaluationState,
            primaryValidationConfidence: .ambiguous,
            validationConfidence: .ambiguous,
            validationState: .coherent,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: strategy,
            primary: emptyPrimary,
            secondary: emptySecondary,
            paintabilityEvaluation: inputs.paintabilityEvaluation,
            refinedGeometry: inputs.refinedGeometry,
            regionModel: inputs.regionModel,
            artworkRepresentation: inputs.artworkRepresentation,
            validationPassIdentity: validationPass,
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
        assertDownstreamFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        var foreignRun = makeRun(
            runID: "run-qv-domain-foreign",
            artworkID: "artwork-qv-domain-foreign",
            configID: "config-qv-domain-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try runSuccessfulQualityValidation(
            reference: "qv-domain-source-foreign",
            into: &foreignRun,
            diagnostics: &foreignDiagnostics
        )

        let result = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            paintabilityEvaluation: foreign.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            validationPassIdentity: pipeline.validationPass,
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for source identity mismatch")
        }

        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
    }

    func testAssemblyFailsClosedOnDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        var corruptedDecisions = pipeline.strategy.strategyDecisions
        let original = corruptedDecisions[0]
        let corruptedFramework = GenerationEngine3QualityValidationDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "notAValidAssemblyLineage.descriptor",
            sourcePaintabilityEvaluationDecisionIdentifier: original.sourcePaintabilityEvaluationDecisionIdentifier
        )
        corruptedDecisions[0] = try GenerationEngine3QualityValidationStrategyDecision(
            kind: original.kind,
            decision: corruptedFramework
        )
        let corruptedStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: pipeline.strategy.sourceIdentity,
            authoringPassIdentity: pipeline.strategy.authoringPassIdentity,
            constructionPassIdentity: pipeline.strategy.constructionPassIdentity,
            refinementPassIdentity: pipeline.strategy.refinementPassIdentity,
            evaluationPassIdentity: pipeline.strategy.evaluationPassIdentity,
            validationPassIdentity: pipeline.strategy.validationPassIdentity,
            configurationIdentity: pipeline.strategy.configurationIdentity,
            runIdentity: pipeline.strategy.runIdentity,
            evaluationConfidence: pipeline.strategy.evaluationConfidence,
            evaluationState: pipeline.strategy.evaluationState,
            strategyDecisions: corruptedDecisions
        )

        var rebuilt = GenerationEngine3QualityValidationDecisionCollection(
            context: pipeline.decisionCollection.context
        )
        for decision in pipeline.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }

        let result = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: corruptedStrategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            validationPassIdentity: pipeline.validationPass,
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
        assertDownstreamFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMissingStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        let emptyStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: pipeline.strategy.sourceIdentity,
            authoringPassIdentity: pipeline.strategy.authoringPassIdentity,
            constructionPassIdentity: pipeline.strategy.constructionPassIdentity,
            refinementPassIdentity: pipeline.strategy.refinementPassIdentity,
            evaluationPassIdentity: pipeline.strategy.evaluationPassIdentity,
            validationPassIdentity: pipeline.strategy.validationPassIdentity,
            configurationIdentity: pipeline.strategy.configurationIdentity,
            runIdentity: pipeline.strategy.runIdentity,
            evaluationConfidence: pipeline.strategy.evaluationConfidence,
            evaluationState: pipeline.strategy.evaluationState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: emptyStrategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            paintabilityEvaluation: pipeline.paintabilityEvaluation,
            refinedGeometry: pipeline.refinedGeometry,
            regionModel: pipeline.regionModel,
            artworkRepresentation: pipeline.artworkRepresentation,
            validationPassIdentity: pipeline.validationPass,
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

    // MARK: - Downstream boundary

    func testValidationReadyExposesOnlyQualityValidationAuthoritativeOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(pipeline.assembly.validationState, .validationReady)
        XCTAssertFalse(pipeline.assembly.validation.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.validationConfidence,
            pipeline.assembly.validation.validationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        // validationReady means Quality Validation completed for Annotation & Label Planning —
        // not annotated, labelled, published, or exported.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        assertLifecycleRemainsAdmitted(run)

        let encoded = try JSONEncoder().encode(pipeline.assembly)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("AnnotationPlanning"))
        XCTAssertFalse(json.contains("LabelPlanning"))
        XCTAssertFalse(json.contains("PublicationReadiness"))
        XCTAssertFalse(json.contains("numberPlacement"))
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy {
                !$0.descriptor.lowercased().contains("annotation")
                    && !$0.descriptor.lowercased().contains("publication")
                    && !$0.descriptor.lowercased().contains("labelplan")
                    && !$0.descriptor.lowercased().contains("export")
            }
        )

        XCTAssertEqual(GenerationEngine3QualityValidation.owningDomain, .qualityValidation)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(
            pipeline.assembly.evaluationPassIdentity,
            pipeline.paintabilityEvaluation.context.evaluationPassIdentity
        )
        XCTAssertFalse(run.diagnostics.filter { $0.domain == .qualityValidation }.isEmpty)
    }

    // MARK: - Regression coverage E3.39 – E3.43

    func testRegressionE339QualityValidationFramework() throws {
        let context = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-e339"),
            runIdentity: GenerationEngine3RunIdentity("run-e339"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-e339"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-e339"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-e339"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e339"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e339"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-e339"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-e339")
        )
        var collection = GenerationEngine3QualityValidationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("framework.overallCoherence"),
            category: .overallCoherence,
            confidence: .moderate,
            descriptor: "primaryQualityValidation.primaryOverallCoherence:framework",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )

        let validation = try GenerationEngine3QualityValidation(
            context: context,
            decisions: collection,
            validationConfidence: .moderate,
            validationState: .validationReady
        )

        XCTAssertEqual(decision.category, .overallCoherence)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(validation.decisionCount, 1)
        XCTAssertTrue(
            validation.preservesPaintabilityEvaluationLineage(
                of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-e339")
            )
        )
        XCTAssertEqual(try roundTrip(validation), validation)
    }

    func testRegressionE340QualityValidationStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(
            reference: "e340",
            constructionPassID: "construction-pass-e340",
            refinementPassID: "refinement-pass-e340",
            evaluationPassID: "evaluation-pass-e340",
            validationPassID: "validation-pass-e340",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("qualityValidationStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourcePaintabilityEvaluationDecisionIdentifier != nil
            }
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyKind.allCases,
            [
                .validationSequencing,
                .validationPriority,
                .validationOrder,
                .qualityValidationReadiness,
                .validationConfidence,
            ]
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testRegressionE341PrimaryQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(
            reference: "e341",
            constructionPassID: "construction-pass-e341",
            refinementPassID: "refinement-pass-e341",
            evaluationPassID: "evaluation-pass-e341",
            validationPassID: "validation-pass-e341",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryQualityValidation.")
            }
        )
        XCTAssertNotEqual(pipeline.primary.validationState, .validationReady)
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testRegressionE342SecondaryQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(
            reference: "e342",
            constructionPassID: "construction-pass-e342",
            refinementPassID: "refinement-pass-e342",
            evaluationPassID: "evaluation-pass-e342",
            validationPassID: "validation-pass-e342",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryQualityValidation.")
            }
        )
        XCTAssertEqual(
            pipeline.secondary.primaryValidationConfidence,
            pipeline.primary.validationConfidence
        )
        XCTAssertNotEqual(pipeline.secondary.validationState, .validationReady)
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testRegressionE343QualityValidationAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(
            reference: "e343",
            constructionPassID: "construction-pass-e343",
            refinementPassID: "refinement-pass-e343",
            evaluationPassID: "evaluation-pass-e343",
            validationPassID: "validation-pass-e343",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3QualityValidationAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3QualityValidationAssemblyLineageKind.qualityValidationDomainLineages
        )
        XCTAssertFalse(pipeline.assembly.validation.isEmpty)
        XCTAssertEqual(pipeline.assembly.validationState, .validationReady)
        XCTAssertEqual(
            pipeline.assembly.validationConfidence,
            pipeline.assembly.validation.validationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertDownstreamFacetsAbsent(on: run)
    }

    // MARK: - Domain bindings

    func testQualityValidationDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulQualityValidation(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3QualityValidationAssemblyLineageKind.classifying($0.decision)
                    == .qualityValidationStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3QualityValidationAssemblyLineageKind.classifying($0.decision)
                    == .primaryQualityValidation
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3QualityValidationAssemblyLineageKind.classifying($0.decision)
                    == .secondaryQualityValidation
            }
        )
    }
}
