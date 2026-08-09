//
//  GenerationEngine3PrimaryPaintabilityEvaluationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Paintability Evaluation.
//  No Secondary Paintability Evaluation, Paintability Evaluation Assembly,
//  Quality Validation, Annotation, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryPaintabilityEvaluationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-primary-paintability-evaluation",
        artworkID: String = "artwork-primary-paintability-evaluation",
        configID: String = "config-primary-paintability-evaluation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-paintability-evaluation"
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
        reference: String = "fixture-primary-paintability-evaluation-1"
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
                detail: "Test fixture admission failed for Primary Paintability Evaluation."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-primary-paintability-evaluation-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-primary-paintability-evaluation-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRefinementContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-primary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-primary-paintability-evaluation-1"
    ) throws -> GenerationEngine3GeometryRefinementDecisionContext {
        let constructionContext = try makeConstructionContext(
            for: run,
            constructionPassID: constructionPassID
        )
        return GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
    }

    private func makeRefinedGeometry(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-primary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-primary-paintability-evaluation-1",
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        includeFullPrimarySupport: Bool = true
    ) throws -> GenerationEngine3RefinedGeometry {
        let context = try makeRefinementContext(
            for: run,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)

        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.boundaryQuality.0"),
            category: .boundaryQuality,
            confidence: .moderate,
            descriptor: "secondaryGeometryRefinement.boundaryQuality:edge-a-b",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.secondary.0"
            )
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.regionReadability.0"),
            category: .regionReadability,
            confidence: .moderate,
            descriptor: "secondaryGeometryRefinement.regionReadability:extent-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.secondary.1"
            )
        )

        if includeFullPrimarySupport {
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.topologicalCurrency.0"),
                category: .topologicalCurrency,
                confidence: .moderate,
                descriptor: "secondaryGeometryRefinement.topologicalCurrency:adjacency-a-b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.2"
                )
            )
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.identityContinuity.0"),
                category: .identityContinuity,
                confidence: .strong,
                descriptor: "primaryGeometryRefinement.identityContinuity:mass-a",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.primary.0"
                )
            )
        }

        return try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    private func makeEvaluationCollection(
        for refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationPassID: String = "evaluation-pass-primary-paintability-evaluation-1"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCollection {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinedGeometry.context,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        return GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
    }

    private func prepareStrategy(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        constructionPassID: String = "construction-pass-primary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-primary-paintability-evaluation-1",
        evaluationPassID: String = "evaluation-pass-primary-paintability-evaluation-1",
        reference: String = "fixture-primary-paintability-evaluation-1",
        includeFullPrimarySupport: Bool = true
    ) throws -> (
        refinedGeometry: GenerationEngine3RefinedGeometry,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedGeometry = try refinedGeometry ?? makeRefinedGeometry(
            for: run,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID,
            includeFullPrimarySupport: includeFullPrimarySupport
        )
        var collection = makeEvaluationCollection(
            for: resolvedGeometry,
            evaluationPassID: evaluationPassID
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: resolvedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Test fixture Paintability Evaluation Strategy failed for Primary Paintability Evaluation."
            )
        }

        return (resolvedGeometry, strategy, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision creation

    func testPrimaryPaintabilityEvaluationDecisionCreation() throws {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let sourceRefinement = GenerationEngine3GeometryRefinementDecisionIdentifier(
            "refinement.geometryForm.0"
        )
        let sourceStrategy = GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
            "paintabilityEvaluationStrategy.evaluationPriority.geometryForm.0"
        )
        let framework = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "primaryPaintabilityEvaluation.primaryGeometricPaintability.geometryForm.0"
            ),
            category: .geometricPaintability,
            confidence: .moderate,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "primaryPaintabilityEvaluation.primaryGeometricPaintability:geometryForm:token",
            sourceGeometryRefinementDecisionIdentifier: sourceRefinement
        )

        let primary = try GenerationEngine3PrimaryPaintabilityEvaluationDecision(
            kind: .primaryGeometricPaintability,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(primary.kind, .primaryGeometricPaintability)
        XCTAssertEqual(primary.decision, framework)
        XCTAssertEqual(primary.confidence, .moderate)
        XCTAssertEqual(primary.context, evaluationContext)
        XCTAssertEqual(primary.sourceGeometryRefinementDecisionIdentifier, sourceRefinement)
        XCTAssertEqual(primary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testPrimaryPaintabilityEvaluationDecisionRejectsMismatchedCategory() {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let decision = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-wrong-category"),
            category: .regionUsability,
            confidence: .strong,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "not-primary-geometric",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryPaintabilityEvaluationDecision(
                kind: .primaryGeometricPaintability,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryPaintabilityEvaluationDecisionRequiresRefinedGeometryLineage() {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let decision = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-no-lineage"),
            category: .geometricPaintability,
            confidence: .strong,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "primaryPaintabilityEvaluation.primaryGeometricPaintability:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryPaintabilityEvaluationDecision(
                kind: .primaryGeometricPaintability,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryPaintabilityEvaluationKindCatalogue() {
        let expected: [GenerationEngine3PrimaryPaintabilityEvaluationKind] = [
            .primaryRegionUsability,
            .primaryRegionAccessibility,
            .primaryRegionReadability,
            .primaryInteractionSuitability,
            .primaryGeometricPaintability,
            .primaryStructuralPaintability,
            .primaryEvaluationOrdering,
            .primaryEvaluationPriority,
            .primaryEvaluationReadiness,
            .primaryEvaluationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryPaintabilityEvaluationKind.allCases, expected)
    }

    func testPrimaryRefinementCategorySupportMapping() {
        XCTAssertTrue(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .geometryForm,
                for: .primaryGeometricPaintability
            )
        )
        XCTAssertTrue(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .regionReadability,
                for: .primaryRegionReadability
            )
        )
        XCTAssertTrue(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .identityContinuity,
                for: .primaryRegionUsability
            )
        )
        XCTAssertTrue(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .boundaryQuality,
                for: .primaryRegionAccessibility
            )
        )
        XCTAssertTrue(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .topologicalCurrency,
                for: .primaryStructuralPaintability
            )
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryPaintabilityEvaluationDecision.isSupported(
                by: .confidence,
                for: .primaryGeometricPaintability
            )
        )
    }

    // MARK: - Successful evaluation

    func testPrimaryPaintabilityEvaluatorTransformsStrategyIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCountBefore = prepared.collection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let geometryBefore = prepared.refinedGeometry
        let refinementConfidenceBefore = prepared.refinedGeometry.refinementConfidence

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertFalse(evaluation.isEmpty)
        XCTAssertEqual(prepared.collection.count, strategyCountBefore + evaluation.count)
        XCTAssertEqual(evaluation.sourceIdentity, prepared.refinedGeometry.context.sourceIdentity)
        XCTAssertEqual(evaluation.runIdentity, run.runIdentity)
        XCTAssertEqual(
            evaluation.constructionPassIdentity,
            prepared.refinedGeometry.context.constructionPassIdentity
        )
        XCTAssertEqual(
            evaluation.refinementPassIdentity,
            prepared.refinedGeometry.context.refinementPassIdentity
        )
        XCTAssertEqual(
            evaluation.evaluationPassIdentity,
            GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            )
        )
        XCTAssertEqual(evaluation.refinementConfidence, prepared.refinedGeometry.refinementConfidence)
        XCTAssertEqual(evaluation.refinementState, prepared.refinedGeometry.refinementState)
        XCTAssertNotNil(evaluation.evaluationConfidence)

        for decision in evaluation.primaryDecisions {
            XCTAssertNotNil(decision.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryPaintabilityEvaluation."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testPrimaryPaintabilityEvaluatorProducesAllEvaluationDimensions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertTrue(evaluation.kinds.contains(.primaryRegionUsability))
        XCTAssertTrue(evaluation.kinds.contains(.primaryRegionAccessibility))
        XCTAssertTrue(evaluation.kinds.contains(.primaryRegionReadability))
        XCTAssertTrue(evaluation.kinds.contains(.primaryInteractionSuitability))
        XCTAssertTrue(evaluation.kinds.contains(.primaryGeometricPaintability))
        XCTAssertTrue(evaluation.kinds.contains(.primaryStructuralPaintability))
        XCTAssertTrue(evaluation.kinds.contains(.primaryEvaluationOrdering))
        XCTAssertTrue(evaluation.kinds.contains(.primaryEvaluationPriority))
        XCTAssertTrue(evaluation.kinds.contains(.primaryEvaluationReadiness))
        XCTAssertTrue(evaluation.kinds.contains(.primaryEvaluationConfidence))

        XCTAssertFalse(prepared.collection.decisions(in: .regionUsability).isEmpty)
        XCTAssertFalse(prepared.collection.decisions(in: .regionAccessibility).isEmpty)
        XCTAssertFalse(prepared.collection.decisions(in: .regionReadability).isEmpty)
        XCTAssertFalse(prepared.collection.decisions(in: .interactionSuitability).isEmpty)
        XCTAssertFalse(prepared.collection.decisions(in: .geometricPaintability).isEmpty)
        XCTAssertFalse(prepared.collection.decisions(in: .structuralPaintability).isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryPaintabilityEvaluationPolicy(
            kinds: [.primaryGeometricPaintability, .primaryEvaluationConfidence],
            requiresPrimaryRefinedGeometrySupport: false
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            policy: policy,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertFalse(evaluation.kinds.contains(where: {
            $0 != .primaryGeometricPaintability && $0 != .primaryEvaluationConfidence
        }))
    }

    // MARK: - Fail-closed eligibility

    func testPrimaryPaintabilityEvaluatorRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: emptyStrategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeRefinementContext(for: run)
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: context,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var collection = makeEvaluationCollection(for: emptyGeometry)

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: emptyGeometry.context.sourceIdentity,
            constructionPassIdentity: emptyGeometry.context.constructionPassIdentity,
            refinementPassIdentity: emptyGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: .strong,
            refinementState: .evaluationReady,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: emptyStrategy,
            refinedGeometry: emptyGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run, refinementState: .coherent)
        var collection = makeEvaluationCollection(for: refinedGeometry)

        // Strategy cannot admit coherent geometry; synthesise a strategy record with coherent state.
        let strategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: .coherent,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRejectsNonAuthoritativeConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run, refinementConfidence: .weak)
        var collection = makeEvaluationCollection(for: refinedGeometry)

        let strategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: .weak,
            refinementState: .evaluationReady,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-authoritative Geometry Refinement Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRejectsMissingPrimarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run, includeFullPrimarySupport: false)

        var collection = makeEvaluationCollection(for: refinedGeometry)
        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy for partial-support Refined Geometry fixture")
        }

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Refined Geometry lacks primary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testPrimaryPaintabilityEvaluatorRejectsMismatchedEvaluationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            evaluationPassID: "evaluation-pass-a"
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-b"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched evaluation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count)
    }

    func testPrimaryPaintabilityEvaluatorRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let mismatchedContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: prepared.refinedGeometry.context.artworkIdentity,
            runIdentity: prepared.refinedGeometry.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched-identity"),
            configurationIdentity: prepared.refinedGeometry.context.configurationIdentity,
            constructionPassIdentity: prepared.refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: prepared.refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-source-mismatch"
            )
        )
        var mismatchedCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: mismatchedContext
        )

        let mismatchedStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched-identity"),
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-source-mismatch"
            ),
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            refinementConfidence: prepared.strategy.refinementConfidence,
            refinementState: prepared.strategy.refinementState,
            strategyDecisions: prepared.strategy.strategyDecisions
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: mismatchedStrategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-source-mismatch"
            ),
            into: &run,
            decisionCollection: &mismatchedCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(mismatchedCollection.isEmpty)
    }

    func testPrimaryPaintabilityEvaluatorRejectsLineageMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            refinementPassID: "refinement-pass-lineage-a"
        )

        let mismatchedGeometry = try makeRefinedGeometry(
            for: run,
            refinementPassID: "refinement-pass-lineage-b"
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: mismatchedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for lineage mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count)
    }

    func testPrimaryPaintabilityEvaluatorWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.collection

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-wrong"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected fail-closed rejection leaving durable collection unchanged")
        }

        XCTAssertEqual(prepared.collection, durableBefore)
    }

    // MARK: - Lineage / determinism / confidence

    func testPrimaryDecisionsPreserveRefinedGeometryAndStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-primary-paintability-evaluation-lineage")
        let refinedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage"
        )
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            refinedGeometry: refinedGeometry,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            reference: "fixture-primary-paintability-evaluation-lineage"
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        let refinementIDs = Set(prepared.refinedGeometry.orderedDecisions.map(\.identifier))
        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in evaluation.primaryDecisions {
            XCTAssertTrue(item.context.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            ))
            XCTAssertTrue(item.context.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            ))
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            ))
            let sourceRefinementID = try XCTUnwrap(item.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(refinementIDs.contains(sourceRefinementID))
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
        }
    }

    func testPrimaryPaintabilityEvaluationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCount = prepared.strategy.count

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        let primaryFramework = Array(prepared.collection.ordered.suffix(evaluation.count))
        XCTAssertEqual(primaryFramework.map(\.identifier), evaluation.decisions.map(\.identifier))
        XCTAssertEqual(primaryFramework, primaryFramework.sorted())
        XCTAssertEqual(prepared.collection.ordered.prefix(strategyCount).map(\.identifier),
                       prepared.strategy.decisions.map(\.identifier))
    }

    func testPrimaryPaintabilityEvaluationIsRepeatable() throws {
        var runA = makeRun(runID: "run-primary-paintability-evaluation-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try prepareStrategy(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-primary-paintability-evaluation-repeat"
        )
        let resultA = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: preparedA.strategy,
            refinedGeometry: preparedA.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-primary-paintability-evaluation-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try prepareStrategy(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-primary-paintability-evaluation-repeat"
        )
        let resultB = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: preparedB.strategy,
            refinedGeometry: preparedB.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .evaluated(evaluationA) = resultA,
            case let .evaluated(evaluationB) = resultB
        else {
            return XCTFail("Expected both Primary Paintability Evaluation passes to succeed")
        }

        XCTAssertEqual(evaluationA.count, evaluationB.count)
        XCTAssertEqual(evaluationA.kinds, evaluationB.kinds)
        XCTAssertEqual(evaluationA.evaluationConfidence, evaluationB.evaluationConfidence)
        XCTAssertEqual(
            evaluationA.primaryDecisions.map(\.descriptor),
            evaluationB.primaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            evaluationA.primaryDecisions.map(\.confidence),
            evaluationB.primaryDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(evaluationA.primaryDecisions.map(\.descriptor)),
            evaluationA.primaryDecisions.map(\.descriptor)
        )
    }

    func testPrimaryEvaluationConfidenceDoesNotUpgradeUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let upstream = prepared.refinedGeometry.refinementConfidence

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertEqual(evaluation.refinementConfidence, upstream)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, upstream)

        let mappedUpstream = GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(
            from: upstream
        )
        let primaryRanks: [GenerationEngine3PaintabilityEvaluationConfidence: Int] = [
            .strong: 0, .moderate: 1, .weak: 2, .ambiguous: 3, .conflicting: 4,
        ]
        let evaluationRank = try XCTUnwrap(primaryRanks[evaluation.evaluationConfidence])
        let upstreamRank = try XCTUnwrap(primaryRanks[mappedUpstream])
        XCTAssertGreaterThanOrEqual(evaluationRank, upstreamRank)

        XCTAssertEqual(
            GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(from: .weak),
            .weak
        )
    }

    // MARK: - Diagnostics / boundary

    func testPrimaryPaintabilityEvaluatorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["primaryPaintabilityEvaluationDecisionCount"],
            String(evaluation.count)
        )
        XCTAssertEqual(
            last.metadata.entries["evaluationConfidence"],
            evaluation.evaluationConfidence.rawValue
        )
    }

    func testPrimaryPaintabilityEvaluatorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: emptyStrategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    func testPrimaryPaintabilityEvaluationDoesNotAdvanceLifecycleOrPublishDownstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-primary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(evaluation) = result else {
            return XCTFail("Expected successful Primary Paintability Evaluation")
        }

        XCTAssertEqual(
            GenerationEngine3PrimaryPaintabilityEvaluation.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertFalse(evaluation.isEmpty)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(prepared.refinedGeometry.refinementState, .evaluationReady)
        // Intermediate primary result carries confidence only — Assembly owns validationReady.
        XCTAssertTrue(
            GenerationEngine3PaintabilityEvaluationConfidence.allCases.contains(
                evaluation.evaluationConfidence
            )
        )
    }
}
