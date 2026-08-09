//
//  GenerationEngine3PrimaryQualityValidationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Quality Validation.
//  No Secondary Quality Validation, Quality Validation Assembly,
//  Annotation, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryQualityValidationTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedBundle {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let strategy: GenerationEngine3QualityValidationStrategy
        var decisionCollection: GenerationEngine3QualityValidationDecisionCollection
        let validationPass: GenerationEngine3QualityValidationPassIdentity
    }

    private func makeRun(
        runID: String = "run-primary-quality-validation",
        artworkID: String = "artwork-primary-quality-validation",
        configID: String = "config-primary-quality-validation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-quality-validation"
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
        reference: String = "fixture-primary-quality-validation-1"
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
                detail: "Test fixture admission failed for Primary Quality Validation."
            )
        }
    }

    private func prepareStrategyBundle(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-primary-quality-validation-1",
        constructionPassID: String = "construction-pass-primary-quality-validation-1",
        refinementPassID: String = "refinement-pass-primary-quality-validation-1",
        evaluationPassID: String = "evaluation-pass-primary-quality-validation-1",
        validationPassID: String = "validation-pass-primary-quality-validation-1",
        reference: String = "fixture-primary-quality-validation-1",
        includePaletteRealisation: Bool = true,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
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
                "planning-pass-primary-quality-validation-1"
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
        if includePaletteRealisation {
            try constructionCollection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.paletteRealisation.0"),
                category: .paletteRealisation,
                confidence: .moderate,
                descriptor: "construction.paletteRealisation:palette-a",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.preservation.0"
                )
            )
        }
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
                detail: "Test fixture Quality Validation Strategy failed for Primary Quality Validation."
            )
        }

        return AdmittedBundle(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            strategy: strategy,
            decisionCollection: decisionCollection,
            validationPass: validationPass
        )
    }

    private func evaluatePrimary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        bundle: inout AdmittedBundle,
        policy: GenerationEngine3PrimaryQualityValidationPolicy = .default,
        validationPass: GenerationEngine3QualityValidationPassIdentity? = nil
    ) throws -> GenerationEngine3PrimaryQualityValidationResult {
        try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: bundle.strategy,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            refinedGeometry: bundle.refinedGeometry,
            regionModel: bundle.regionModel,
            artworkRepresentation: bundle.artworkRepresentation,
            policy: policy,
            validationPassIdentity: validationPass ?? bundle.validationPass,
            into: &run,
            decisionCollection: &bundle.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    // MARK: - Decision creation

    func testPrimaryQualityValidationDecisionCreation() throws {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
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
        let sourceEvaluation = GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
            "evaluation.regionUsability.0"
        )
        let sourceStrategy = GenerationEngine3QualityValidationDecisionIdentifier(
            "qualityValidationStrategy.qualityValidationReadiness.readyForValidation.0"
        )
        let framework = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "primaryQualityValidation.primaryOverallCoherence.satisfied.0"
            ),
            category: .overallCoherence,
            confidence: .moderate,
            context: validationContext,
            ordinal: 0,
            descriptor: "primaryQualityValidation.primaryOverallCoherence:satisfied:token",
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )

        let primary = try GenerationEngine3PrimaryQualityValidationDecision(
            kind: .primaryOverallCoherence,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(primary.kind, .primaryOverallCoherence)
        XCTAssertEqual(primary.decision, framework)
        XCTAssertEqual(primary.confidence, .moderate)
        XCTAssertEqual(primary.sourcePaintabilityEvaluationDecisionIdentifier, sourceEvaluation)
        XCTAssertEqual(primary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(
            GenerationEngine3PrimaryQualityValidationDecision.owningDomain,
            .qualityValidation
        )
    }

    func testPrimaryQualityValidationDecisionRejectsMismatchedCategory() {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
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
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-wrong-category"),
            category: .regionCompleteness,
            confidence: .strong,
            context: validationContext,
            ordinal: 0,
            descriptor: "not-overall-coherence",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryQualityValidationDecision(
                kind: .primaryOverallCoherence,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryQualityValidationKindCatalogue() {
        let expected: [GenerationEngine3PrimaryQualityValidationKind] = [
            .primaryOverallCoherence,
            .primaryStructuralConsistency,
            .primaryRegionCompleteness,
            .primaryGeometryConsistency,
            .primaryPaintabilityResultIntegrity,
            .primaryArtworkCompleteness,
            .primaryInternalConsistency,
            .primaryGenerationIntegrity,
            .primaryColourPaletteConsistency,
            .primaryValidationOrdering,
            .primaryValidationPriority,
            .primaryValidationReadiness,
            .primaryValidationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryQualityValidationKind.allCases, expected)
    }

    // MARK: - Successful evaluation

    func testPrimaryQualityValidatorEvaluatesCoreDimensions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let paintabilityBefore = bundle.paintabilityEvaluation
        let geometryBefore = bundle.refinedGeometry
        let regionBefore = bundle.regionModel
        let representationBefore = bundle.artworkRepresentation
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let strategyCountBefore = bundle.strategy.count
        let collectionCountBefore = bundle.decisionCollection.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        XCTAssertFalse(primary.isEmpty)
        XCTAssertEqual(primary.validationPassIdentity, bundle.validationPass)
        XCTAssertEqual(primary.evaluationState, .validationReady)
        XCTAssertEqual(primary.validationState, .coherent)
        XCTAssertNotEqual(primary.validationState, .validationReady)
        XCTAssertTrue(primary.kinds.contains(.primaryOverallCoherence))
        XCTAssertTrue(primary.kinds.contains(.primaryStructuralConsistency))
        XCTAssertTrue(primary.kinds.contains(.primaryRegionCompleteness))
        XCTAssertTrue(primary.kinds.contains(.primaryGeometryConsistency))
        XCTAssertTrue(primary.kinds.contains(.primaryPaintabilityResultIntegrity))
        XCTAssertTrue(primary.kinds.contains(.primaryArtworkCompleteness))
        XCTAssertTrue(primary.kinds.contains(.primaryInternalConsistency))
        XCTAssertTrue(primary.kinds.contains(.primaryGenerationIntegrity))
        XCTAssertTrue(primary.kinds.contains(.primaryColourPaletteConsistency))
        XCTAssertTrue(primary.kinds.contains(.primaryValidationReadiness))
        XCTAssertTrue(primary.kinds.contains(.primaryValidationConfidence))

        for decision in primary.primaryDecisions where GenerationEngine3PrimaryQualityValidationDecision.evaluationDimensionKinds.contains(decision.kind) {
            XCTAssertTrue(decision.descriptor.contains(":satisfied:"))
            XCTAssertNotNil(decision.sourcePaintabilityEvaluationDecisionIdentifier)
            XCTAssertTrue(
                bundle.strategy.strategyDecisions.map(\.identifier)
                    .contains(decision.sourceStrategyDecisionIdentifier)
            )
        }

        XCTAssertEqual(bundle.decisionCollection.count, collectionCountBefore + primary.count)
        XCTAssertEqual(bundle.strategy.count, strategyCountBefore)
        XCTAssertEqual(bundle.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(bundle.refinedGeometry, geometryBefore)
        XCTAssertEqual(bundle.regionModel, regionBefore)
        XCTAssertEqual(bundle.artworkRepresentation, representationBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testPrimaryQualityValidatorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryQualityValidationPolicy(
            kinds: [.primaryOverallCoherence, .primaryValidationConfidence]
        )

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        XCTAssertFalse(primary.kinds.contains(where: {
            $0 != .primaryOverallCoherence && $0 != .primaryValidationConfidence
        }))
    }

    // MARK: - Confidence / non-mutation / determinism

    func testPrimaryConfidenceIsWeakestAndDoesNotUpgradeUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            evaluationConfidence: .moderate
        )
        let paintabilityConfidenceBefore = bundle.paintabilityEvaluation.evaluationConfidence
        let refinementConfidenceBefore = bundle.refinedGeometry.refinementConfidence

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        let expected = try GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(
            from: primary.primaryDecisions
        )
        XCTAssertEqual(primary.validationConfidence, expected)
        XCTAssertEqual(bundle.paintabilityEvaluation.evaluationConfidence, paintabilityConfidenceBefore)
        XCTAssertEqual(bundle.refinedGeometry.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(
            GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryQualityValidationPolicy.validationConfidence(from: .moderate),
            .moderate
        )
    }

    func testPrimaryQualityValidationIsRepeatable() throws {
        var runA = makeRun(runID: "run-primary-quality-validation-a")
        var diagnosticsA = makeCollector(for: runA)
        var bundleA = try prepareStrategyBundle(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-primary-quality-validation-repeat"
        )
        let resultA = try evaluatePrimary(
            run: &runA,
            diagnostics: &diagnosticsA,
            bundle: &bundleA
        )

        var runB = makeRun(runID: "run-primary-quality-validation-b")
        var diagnosticsB = makeCollector(for: runB)
        var bundleB = try prepareStrategyBundle(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-primary-quality-validation-repeat"
        )
        let resultB = try evaluatePrimary(
            run: &runB,
            diagnostics: &diagnosticsB,
            bundle: &bundleB
        )

        guard
            case let .evaluated(primaryA) = resultA,
            case let .evaluated(primaryB) = resultB
        else {
            return XCTFail("Expected both Primary Quality Validation passes to succeed")
        }

        XCTAssertEqual(primaryA.count, primaryB.count)
        XCTAssertEqual(primaryA.kinds, primaryB.kinds)
        XCTAssertEqual(
            primaryA.primaryDecisions.map(\.descriptor),
            primaryB.primaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(primaryA.validationConfidence, primaryB.validationConfidence)
        XCTAssertEqual(primaryA.validationState, primaryB.validationState)
    }

    // MARK: - Fail-closed

    func testPrimaryRejectsWhenStrategyEmpty() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let emptyStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            evaluationConfidence: bundle.strategy.evaluationConfidence,
            evaluationState: bundle.strategy.evaluationState,
            strategyDecisions: []
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            strategy: emptyStrategy,
            decisionCollection: bundle.decisionCollection,
            validationPass: bundle.validationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Build a coherent PE that Strategy would reject; construct manually after strategy
        // by mutating only the PE state on a successful strategy bundle is not possible
        // without rebuilding. Use prepare with coherent PE — Strategy itself rejects.
        // Instead: prepare valid bundle then replace PE with non-validationReady copy
        // while keeping strategy claiming validationReady — Primary must reject.
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let nonReadyPE = try GenerationEngine3PaintabilityEvaluation(
            context: bundle.paintabilityEvaluation.context,
            decisions: bundle.paintabilityEvaluation.decisions,
            evaluationConfidence: .strong,
            evaluationState: .coherent
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: nonReadyPE,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            validationPass: bundle.validationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMissingPaletteWhenColourKindEnabled() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            includePaletteRealisation: false
        )
        // Strategy may still succeed without palette; Primary colour kind requires it.
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when paletteRealisation evidence is absent")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(error.detail.contains("paletteRealisation"))
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMismatchedValidationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            validationPassID: "validation-pass-a"
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-b")
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched validation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let nonReadyGeometry = try GenerationEngine3RefinedGeometry(
            context: bundle.refinedGeometry.context,
            decisions: bundle.refinedGeometry.decisions,
            refinementConfidence: .strong,
            refinementState: .coherent
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: nonReadyGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            validationPass: bundle.validationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyRegionModel() throws {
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
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            validationPass: bundle.validationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: bundle.artworkRepresentation.context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        bundle = AdmittedBundle(
            artworkRepresentation: emptyRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            validationPass: bundle.validationPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let mismatchedContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: bundle.decisionCollection.context.artworkIdentity,
            runIdentity: bundle.decisionCollection.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched"),
            configurationIdentity: bundle.decisionCollection.context.configurationIdentity,
            authoringPassIdentity: bundle.decisionCollection.context.authoringPassIdentity,
            constructionPassIdentity: bundle.decisionCollection.context.constructionPassIdentity,
            refinementPassIdentity: bundle.decisionCollection.context.refinementPassIdentity,
            evaluationPassIdentity: bundle.decisionCollection.context.evaluationPassIdentity,
            validationPassIdentity: bundle.validationPass
        )
        // Rebuild collection with mismatched source while keeping strategy decisions
        // by copying decisions into a new collection — append requires matching context.
        // Simpler: replace only decisionCollection context via new empty collection and
        // expect rejection before commit; strategy decisions already in old collection.
        bundle.decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: mismatchedContext
        )
        // Strategy identifiers won't be in collection — Primary also checks strategy subset.
        // Restore strategy decisions into mismatched collection is impossible without matching context.
        // So rejection should be ownershipViolation on source identity.
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    // MARK: - Diagnostics / boundary

    func testPrimaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .qualityValidation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["primaryQualityValidationDecisionCount"],
            String(primary.count)
        )
        XCTAssertEqual(last.metadata.entries["validationState"], primary.validationState.rawValue)
        XCTAssertNotEqual(last.metadata.entries["validationState"], "validationReady")
    }

    func testPrimaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            includePaletteRealisation: false
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection diagnostics")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .qualityValidation)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    func testPrimaryDoesNotProduceFinalValidationReadyOrDownstreamBehaviour() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        XCTAssertNotEqual(primary.validationState, .validationReady)
        XCTAssertEqual(
            GenerationEngine3PrimaryQualityValidation.owningDomain,
            .qualityValidation
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PrimaryQualityValidation.self),
            ObjectIdentifier(GenerationEngine3QualityValidation.self)
        )
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testPrimaryPreservesStrategyDecisionsInCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let strategyIDs = Set(bundle.strategy.strategyDecisions.map(\.identifier))

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case .evaluated = result else {
            return XCTFail("Expected successful Primary Quality Validation")
        }

        let collectionIDs = Set(bundle.decisionCollection.ordered.map(\.identifier))
        XCTAssertTrue(strategyIDs.isSubset(of: collectionIDs))
    }

    func testColourPaletteKindCanBeDisabledWithoutPaletteEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            includePaletteRealisation: false
        )
        let kindsWithoutPalette = GenerationEngine3PrimaryQualityValidationKind.allCases.filter {
            $0 != .primaryColourPaletteConsistency
        }
        let policy = GenerationEngine3PrimaryQualityValidationPolicy(
            kinds: kindsWithoutPalette,
            requiresPaletteRealisationForColourPalette: true
        )

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected success when colour palette kind is disabled")
        }

        XCTAssertFalse(primary.kinds.contains(.primaryColourPaletteConsistency))
        XCTAssertTrue(primary.kinds.contains(.primaryOverallCoherence))
    }
}
