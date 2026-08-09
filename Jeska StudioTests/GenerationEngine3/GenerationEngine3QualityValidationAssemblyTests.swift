//
//  GenerationEngine3QualityValidationAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Quality Validation Assembly.
//  No Annotation, Label Planning, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3QualityValidationAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPipeline {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let strategy: GenerationEngine3QualityValidationStrategy
        let primary: GenerationEngine3PrimaryQualityValidation
        let secondary: GenerationEngine3SecondaryQualityValidation
        let decisionCollection: GenerationEngine3QualityValidationDecisionCollection
        let validationPass: GenerationEngine3QualityValidationPassIdentity
    }

    private func makeRun(
        runID: String = "run-quality-validation-assembly",
        artworkID: String = "artwork-quality-validation-assembly",
        configID: String = "config-quality-validation-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-quality-validation-assembly"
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
        reference: String = "fixture-quality-validation-assembly-1"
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
                detail: "Test fixture admission failed for Quality Validation Assembly."
            )
        }
    }

    private func prepareValidationPipeline(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-quality-validation-assembly-1",
        constructionPassID: String = "construction-pass-quality-validation-assembly-1",
        refinementPassID: String = "refinement-pass-quality-validation-assembly-1",
        evaluationPassID: String = "evaluation-pass-quality-validation-assembly-1",
        validationPassID: String = "validation-pass-quality-validation-assembly-1",
        reference: String = "fixture-quality-validation-assembly-1"
    ) throws -> PreparedPipeline {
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
                "planning-pass-quality-validation-assembly-1"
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
            refinementState: .evaluationReady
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
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: evaluationContext,
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Test fixture Quality Validation Strategy failed for Assembly."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Test fixture Primary Quality Validation failed for Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: primary,
            strategy: strategy,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Test fixture Secondary Quality Validation failed for Assembly."
            )
        }

        return PreparedPipeline(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            decisionCollection: decisionCollection,
            validationPass: validationPass
        )
    }

    private func assemble(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: PreparedPipeline,
        validationPass: GenerationEngine3QualityValidationPassIdentity? = nil,
        decisionCollection: GenerationEngine3QualityValidationDecisionCollection? = nil,
        strategy: GenerationEngine3QualityValidationStrategy? = nil,
        primary: GenerationEngine3PrimaryQualityValidation? = nil,
        secondary: GenerationEngine3SecondaryQualityValidation? = nil,
        paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation? = nil,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        regionModel: GenerationEngine3RegionModel? = nil,
        artworkRepresentation: GenerationEngine3ArtworkRepresentation? = nil
    ) throws -> GenerationEngine3QualityValidationAssemblyResult {
        try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: strategy ?? prepared.strategy,
            primary: primary ?? prepared.primary,
            secondary: secondary ?? prepared.secondary,
            paintabilityEvaluation: paintabilityEvaluation ?? prepared.paintabilityEvaluation,
            refinedGeometry: refinedGeometry ?? prepared.refinedGeometry,
            regionModel: regionModel ?? prepared.regionModel,
            artworkRepresentation: artworkRepresentation ?? prepared.artworkRepresentation,
            validationPassIdentity: validationPass ?? prepared.validationPass,
            into: &run,
            decisionCollection: decisionCollection ?? prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Catalogue

    func testAssemblyLineageKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyLineageKind.allCases,
            [
                .qualityValidationStrategy,
                .primaryQualityValidation,
                .secondaryQualityValidation,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationAssemblyLineageKind.qualityValidationDomainLineages,
            GenerationEngine3QualityValidationAssemblyLineageKind.allCases
        )
    }

    func testAssemblyLineageGroupRejectsMismatchedDescriptorLineage() {
        let context = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1")
        )
        let decision = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-1"),
            category: .overallCoherence,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "primaryQualityValidation.primaryOverallCoherence:satisfied:token",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationAssemblyLineageGroup(
                kind: .qualityValidationStrategy,
                decisions: [decision]
            )
        )
    }

    // MARK: - Successful assembly

    func testAssemblerOrganisesDecisionsIntoAssemblyLineageGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .qualityValidationStrategy,
            .primaryQualityValidation,
            .secondaryQualityValidation,
        ])
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.decisionCount, prepared.decisionCollection.count)
        XCTAssertFalse(assembly.validation.isEmpty)
        XCTAssertEqual(assembly.validationState, .validationReady)

        for group in assembly.lineageGroups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3QualityValidationAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }

    func testAssemblerDoesNotCreateNewQualityValidationDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let sourceIDs = Set(prepared.decisionCollection.ordered.map(\.identifier))

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.decisionCollection.decision(for: decision.identifier))
            XCTAssertEqual(decision, source)
        }
    }

    func testAssemblerPreservesStrategyPrimaryAndSecondaryOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)

        XCTAssertEqual(
            Set(assembly.lineageGroups.first { $0.kind == .qualityValidationStrategy }?.decisions.map(\.identifier) ?? []),
            Set(prepared.strategy.strategyDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(assembly.lineageGroups.first { $0.kind == .primaryQualityValidation }?.decisions.map(\.identifier) ?? []),
            Set(prepared.primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(assembly.lineageGroups.first { $0.kind == .secondaryQualityValidation }?.decisions.map(\.identifier) ?? []),
            Set(prepared.secondary.secondaryDecisions.map(\.identifier))
        )
    }

    func testAssemblyOrderingIsDeterministicByLineageThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        let expectedOrder =
            prepared.strategy.decisions.map(\.identifier)
            + prepared.primary.decisions.map(\.identifier)
            + prepared.secondary.decisions.map(\.identifier)
        XCTAssertEqual(assembly.orderedDecisions.map(\.identifier), expectedOrder)
    }

    // MARK: - Confidence / state

    func testAssemblyAggregatesWeakestQualityValidationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let peConfidenceBefore = prepared.paintabilityEvaluation.evaluationConfidence
        let primaryConfidenceBefore = prepared.primary.validationConfidence
        let secondaryConfidenceBefore = prepared.secondary.validationConfidence
        let geometryConfidenceBefore = prepared.refinedGeometry.refinementConfidence

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        let expected = try GenerationEngine3QualityValidationAssemblyPolicy.validationConfidence(
            from: prepared.decisionCollection.ordered
        )
        XCTAssertEqual(assembly.validationConfidence, expected)
        XCTAssertEqual(
            assembly.validationState,
            GenerationEngine3QualityValidationAssemblyPolicy.validationState(from: expected)
        )
        XCTAssertEqual(prepared.paintabilityEvaluation.evaluationConfidence, peConfidenceBefore)
        XCTAssertEqual(prepared.primary.validationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(prepared.secondary.validationConfidence, secondaryConfidenceBefore)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, geometryConfidenceBefore)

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
    }

    func testAssemblyAloneProducesValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        XCTAssertNotEqual(prepared.primary.validationState, .validationReady)
        XCTAssertNotEqual(prepared.secondary.validationState, .validationReady)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        XCTAssertEqual(assembly.validationState, .validationReady)
        XCTAssertEqual(assembly.validation.validationState, .validationReady)
        XCTAssertNotEqual(prepared.primary.validationState, .validationReady)
        XCTAssertNotEqual(prepared.secondary.validationState, .validationReady)
    }

    // MARK: - Provenance / lineage

    func testAssemblyPreservesFullProvenanceAndLineageChain() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        XCTAssertEqual(
            assembly.authoringPassIdentity,
            prepared.artworkRepresentation.context.authoringPassIdentity
        )
        XCTAssertEqual(
            assembly.constructionPassIdentity,
            prepared.regionModel.context.constructionPassIdentity
        )
        XCTAssertEqual(
            assembly.refinementPassIdentity,
            prepared.refinedGeometry.context.refinementPassIdentity
        )
        XCTAssertEqual(
            assembly.evaluationPassIdentity,
            prepared.paintabilityEvaluation.context.evaluationPassIdentity
        )
        XCTAssertEqual(assembly.validationPassIdentity, prepared.validationPass)
        XCTAssertEqual(assembly.sourceIdentity, prepared.strategy.sourceIdentity)
        XCTAssertTrue(
            assembly.validation.preservesPaintabilityEvaluationLineage(
                of: prepared.paintabilityEvaluation.context.evaluationPassIdentity
            )
        )
        XCTAssertTrue(
            assembly.validation.preservesArtworkRepresentationLineage(
                of: prepared.artworkRepresentation.context.authoringPassIdentity
            )
        )
    }

    // MARK: - Fail-closed

    func testAssemblerRejectsMissingStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let emptyStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            evaluationConfidence: prepared.strategy.evaluationConfidence,
            evaluationState: prepared.strategy.evaluationState,
            strategyDecisions: []
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            strategy: emptyStrategy
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for missing Strategy")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsMissingPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let emptyPrimary = GenerationEngine3PrimaryQualityValidation(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            evaluationConfidence: prepared.primary.evaluationConfidence,
            evaluationState: prepared.primary.evaluationState,
            validationConfidence: .moderate,
            validationState: .coherent,
            primaryDecisions: []
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            primary: emptyPrimary
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for missing Primary")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsMissingSecondary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let emptySecondary = GenerationEngine3SecondaryQualityValidation(
            sourceIdentity: prepared.secondary.sourceIdentity,
            authoringPassIdentity: prepared.secondary.authoringPassIdentity,
            constructionPassIdentity: prepared.secondary.constructionPassIdentity,
            refinementPassIdentity: prepared.secondary.refinementPassIdentity,
            evaluationPassIdentity: prepared.secondary.evaluationPassIdentity,
            validationPassIdentity: prepared.secondary.validationPassIdentity,
            configurationIdentity: prepared.secondary.configurationIdentity,
            runIdentity: prepared.secondary.runIdentity,
            evaluationConfidence: prepared.secondary.evaluationConfidence,
            evaluationState: prepared.secondary.evaluationState,
            primaryValidationConfidence: prepared.primary.validationConfidence,
            validationConfidence: .moderate,
            validationState: .coherent,
            secondaryDecisions: []
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            secondary: emptySecondary
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for missing Secondary")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-mismatch")
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for pass identity mismatch")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let coherentPE = try GenerationEngine3PaintabilityEvaluation(
            context: prepared.paintabilityEvaluation.context,
            decisions: prepared.paintabilityEvaluation.decisions,
            evaluationConfidence: prepared.paintabilityEvaluation.evaluationConfidence,
            evaluationState: .coherent
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            paintabilityEvaluation: coherentPE
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-validationReady Paintability Evaluation")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsInvalidRefinedGeometryState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let incompleteGeometry = try GenerationEngine3RefinedGeometry(
            context: prepared.refinedGeometry.context,
            decisions: prepared.refinedGeometry.decisions,
            refinementConfidence: prepared.refinedGeometry.refinementConfidence,
            refinementState: .coherent
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            refinedGeometry: incompleteGeometry
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for invalid Refined Geometry state")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        var foreignRun = makeRun(
            runID: "run-quality-validation-assembly-foreign",
            artworkID: "artwork-quality-validation-assembly-foreign",
            configID: "config-quality-validation-assembly-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try prepareValidationPipeline(
            into: &foreignRun,
            diagnostics: &foreignDiagnostics,
            reference: "fixture-quality-validation-assembly-foreign"
        )

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            paintabilityEvaluation: foreign.paintabilityEvaluation
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        var corruptedDecisions = prepared.strategy.strategyDecisions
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
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            evaluationConfidence: prepared.strategy.evaluationConfidence,
            evaluationState: prepared.strategy.evaluationState,
            strategyDecisions: corruptedDecisions
        )

        var rebuilt = GenerationEngine3QualityValidationDecisionCollection(
            context: prepared.decisionCollection.context
        )
        for decision in prepared.decisionCollection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            decisionCollection: rebuilt,
            strategy: corruptedStrategy
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for descriptor mismatch")
        }
        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsIncompletePrimaryLineageInCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        var rebuilt = GenerationEngine3QualityValidationDecisionCollection(
            context: prepared.decisionCollection.context
        )
        for decision in prepared.strategy.decisions {
            try rebuilt.append(decision)
        }
        // Omit Primary / Secondary — incomplete collection.

        let result = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            decisionCollection: rebuilt
        )
        guard case .rejected = result else {
            return XCTFail("Expected rejection for incomplete Primary lineage in collection")
        }
        XCTAssertNil(result.assembly)
    }

    // MARK: - Non-mutation / boundary / diagnostics / determinism

    func testAssemblerDoesNotMutateUpstreamObjects() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary
        let peBefore = prepared.paintabilityEvaluation
        let geometryBefore = prepared.refinedGeometry
        let regionBefore = prepared.regionModel
        let artworkBefore = prepared.artworkRepresentation
        let collectionBefore = prepared.decisionCollection
        let identityBefore = run.canonicalArtwork.identity
        let lifecycleBefore = run.lifecycleStage
        let facetsBefore = run.canonicalArtwork.facets
        let provenanceBefore = run.provenance

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        XCTAssertTrue(result.isAssembled)

        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)
        XCTAssertEqual(prepared.paintabilityEvaluation, peBefore)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.regionModel, regionBefore)
        XCTAssertEqual(prepared.artworkRepresentation, artworkBefore)
        XCTAssertEqual(prepared.decisionCollection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork.identity, identityBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
    }

    func testAssemblyResultIsReadyForAnnotationWithoutDownstreamContent() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Quality Validation Assembly")
        }

        XCTAssertEqual(assembly.validationState, .validationReady)
        XCTAssertTrue(
            assembly.orderedDecisions.allSatisfy {
                !$0.descriptor.lowercased().contains("annotation")
                    && !$0.descriptor.lowercased().contains("publication")
                    && !$0.descriptor.lowercased().contains("labelplan")
                    && !$0.descriptor.lowercased().contains("export")
            }
        )
    }

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
        XCTAssertTrue(result.isAssembled)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(
            run.diagnostics.contains { $0.detail.contains("Quality Validation assembled") }
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareValidationPipeline(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        _ = try assemble(
            run: &run,
            diagnostics: &diagnostics,
            prepared: prepared,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-mismatch")
        )
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(run.diagnostics.contains { $0.severity == .error })
    }

    func testQualityValidationAssemblyIsRepeatableAcrossFiveIterations() throws {
        var reference: GenerationEngine3QualityValidationAssembly?

        for iteration in 0..<5 {
            var run = makeRun(runID: "run-quality-validation-assembly-repeat-\(iteration)")
            var diagnostics = makeCollector(for: run)
            let prepared = try prepareValidationPipeline(
                into: &run,
                diagnostics: &diagnostics,
                reference: "fixture-quality-validation-assembly-repeat-\(iteration)"
            )
            let result = try assemble(run: &run, diagnostics: &diagnostics, prepared: prepared)
            guard case let .assembled(assembly) = result else {
                return XCTFail("Iteration \(iteration) failed assembly")
            }

            if let reference {
                XCTAssertEqual(assembly.decisionCount, reference.decisionCount)
                XCTAssertEqual(assembly.kinds, reference.kinds)
                XCTAssertEqual(assembly.validationConfidence, reference.validationConfidence)
                XCTAssertEqual(assembly.validationState, reference.validationState)
                XCTAssertEqual(
                    assembly.orderedDecisions.map(\.descriptor),
                    reference.orderedDecisions.map(\.descriptor)
                )
                XCTAssertEqual(try roundTrip(assembly.kinds), assembly.kinds)
            } else {
                reference = assembly
            }
        }
    }

    func testQualityValidationAssemblyIdenticalInputsProduceIdenticalOutputs() throws {
        var runA = makeRun(runID: "run-quality-validation-assembly-identical")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareValidationPipeline(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-quality-validation-assembly-identical"
        )
        let resultA = try assemble(run: &runA, diagnostics: &diagnosticsA, prepared: preparedA)

        var runB = makeRun(runID: "run-quality-validation-assembly-identical")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareValidationPipeline(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-quality-validation-assembly-identical"
        )
        let resultB = try assemble(run: &runB, diagnostics: &diagnosticsB, prepared: preparedB)

        guard case let .assembled(assemblyA) = resultA,
              case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both assemblies to succeed")
        }

        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(assemblyA.validationConfidence, assemblyB.validationConfidence)
        XCTAssertEqual(assemblyA.validationState, assemblyB.validationState)
        XCTAssertEqual(try roundTrip(assemblyA.validation), assemblyA.validation)
    }
}
