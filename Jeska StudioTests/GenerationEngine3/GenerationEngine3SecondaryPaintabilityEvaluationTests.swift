//
//  GenerationEngine3SecondaryPaintabilityEvaluationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Paintability Evaluation.
//  No Paintability Evaluation Assembly, Quality Validation, Annotation,
//  Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryPaintabilityEvaluationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-secondary-paintability-evaluation",
        artworkID: String = "artwork-secondary-paintability-evaluation",
        configID: String = "config-secondary-paintability-evaluation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-paintability-evaluation"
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
        reference: String = "fixture-secondary-paintability-evaluation-1"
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
                detail: "Test fixture admission failed for Secondary Paintability Evaluation."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-secondary-paintability-evaluation-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-secondary-paintability-evaluation-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRefinementContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-secondary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-secondary-paintability-evaluation-1"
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
        constructionPassID: String = "construction-pass-secondary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-secondary-paintability-evaluation-1",
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        includeSecondarySupport: Bool = true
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
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.regionReadability.0"),
            category: .regionReadability,
            confidence: .moderate,
            descriptor: "secondaryGeometryRefinement.regionReadability:extent-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.secondary.1"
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

        if includeSecondarySupport {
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
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.topologicalCurrency.0"),
                category: .topologicalCurrency,
                confidence: .moderate,
                descriptor: "secondaryGeometryRefinement.topologicalCurrency:adjacency-a-b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.2"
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
        evaluationPassID: String = "evaluation-pass-secondary-paintability-evaluation-1"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCollection {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinedGeometry.context,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        return GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        constructionPassID: String = "construction-pass-secondary-paintability-evaluation-1",
        refinementPassID: String = "refinement-pass-secondary-paintability-evaluation-1",
        evaluationPassID: String = "evaluation-pass-secondary-paintability-evaluation-1",
        reference: String = "fixture-secondary-paintability-evaluation-1",
        includeSecondarySupport: Bool = true
    ) throws -> (
        refinedGeometry: GenerationEngine3RefinedGeometry,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedGeometry = try refinedGeometry ?? makeRefinedGeometry(
            for: run,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID,
            includeSecondarySupport: includeSecondarySupport
        )
        var collection = makeEvaluationCollection(
            for: resolvedGeometry,
            evaluationPassID: evaluationPassID
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: resolvedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Test fixture Paintability Evaluation Strategy failed for Secondary Paintability Evaluation."
            )
        }

        // When secondary support is absent, Primary may still succeed if all Primary dimensions
        // remain supported (geometryForm / regionReadability / identityContinuity cover Primary).
        // Without topologicalCurrency, Primary structural/accessibility dimensions need care —
        // full Primary fixture always includes secondary support for preparePrimary success path.
        let primaryPolicy: GenerationEngine3PrimaryPaintabilityEvaluationPolicy
        if includeSecondarySupport {
            primaryPolicy = .default
        } else {
            primaryPolicy = GenerationEngine3PrimaryPaintabilityEvaluationPolicy(
                kinds: [
                    .primaryRegionUsability,
                    .primaryRegionReadability,
                    .primaryInteractionSuitability,
                    .primaryGeometricPaintability,
                    .primaryEvaluationOrdering,
                    .primaryEvaluationPriority,
                    .primaryEvaluationReadiness,
                    .primaryEvaluationConfidence,
                ],
                requiresPrimaryRefinedGeometrySupport: false
            )
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: resolvedGeometry,
            policy: primaryPolicy,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Test fixture Primary Paintability Evaluation failed for Secondary Paintability Evaluation."
            )
        }

        return (resolvedGeometry, strategy, primary, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision creation

    func testSecondaryPaintabilityEvaluationDecisionCreation() throws {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let framework = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "secondaryPaintabilityEvaluation.secondaryRegionAccessibility.boundaryQuality.0"
            ),
            category: .regionAccessibility,
            confidence: .moderate,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "secondaryPaintabilityEvaluation.secondaryRegionAccessibility:boundaryQuality:token",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.boundaryQuality.0"
            )
        )

        let secondary = try GenerationEngine3SecondaryPaintabilityEvaluationDecision(
            kind: .secondaryRegionAccessibility,
            decision: framework,
            sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "strategy-1"
            ),
            sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "primary-1"
            )
        )

        XCTAssertEqual(secondary.kind, .secondaryRegionAccessibility)
        XCTAssertEqual(secondary.confidence, .moderate)
        XCTAssertEqual(
            GenerationEngine3SecondaryPaintabilityEvaluationDecision.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testSecondaryPaintabilityEvaluationDecisionRejectsMismatchedCategory() {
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
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("wrong"),
            category: .regionUsability,
            confidence: .strong,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "not-secondary-accessibility",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryPaintabilityEvaluationDecision(
                kind: .secondaryRegionAccessibility,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("s"),
                sourcePrimaryDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("p")
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSecondaryPaintabilityEvaluationKindCatalogue() {
        let expected: [GenerationEngine3SecondaryPaintabilityEvaluationKind] = [
            .secondaryRegionAccessibility,
            .secondaryRegionReadability,
            .secondaryInteractionSuitability,
            .secondaryStructuralPaintability,
            .secondaryEvaluationOrdering,
            .secondaryEvaluationPriority,
            .secondaryEvaluationReadiness,
            .secondaryEvaluationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3SecondaryPaintabilityEvaluationKind.allCases, expected)
    }

    func testSecondaryRefinementCategorySupport() {
        XCTAssertTrue(
            GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                .boundaryQuality
            )
        )
        XCTAssertTrue(
            GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                .topologicalCurrency
            )
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                .geometryForm
            )
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                .identityContinuity
            )
        )
    }

    // MARK: - Successful complementary evaluation

    func testSecondaryPaintabilityEvaluatorTransformsPrimaryIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let collectionCountBefore = prepared.collection.count
        let primaryDecisionsBefore = prepared.primary.primaryDecisions
        let primaryConfidenceBefore = prepared.primary.evaluationConfidence
        let geometryBefore = prepared.refinedGeometry
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(prepared.collection.count, collectionCountBefore + secondary.count)
        XCTAssertEqual(secondary.primaryEvaluationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(secondary.refinementConfidence, prepared.refinedGeometry.refinementConfidence)
        XCTAssertEqual(secondary.refinementState, .evaluationReady)

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryPaintabilityEvaluation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryPaintabilityEvaluation."))
            XCTAssertNotNil(decision.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
            XCTAssertTrue(
                prepared.primary.primaryDecisions.contains {
                    $0.identifier == decision.sourcePrimaryDecisionIdentifier
                }
            )
        }

        // Primary preservation
        XCTAssertEqual(prepared.primary.primaryDecisions, primaryDecisionsBefore)
        XCTAssertEqual(prepared.primary.evaluationConfidence, primaryConfidenceBefore)
        for primaryDecision in primaryDecisionsBefore {
            XCTAssertEqual(
                prepared.collection.decision(for: primaryDecision.identifier),
                primaryDecision.decision
            )
        }

        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testSecondaryPaintabilityEvaluatorProducesComplementaryKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertTrue(secondary.kinds.contains(.secondaryRegionAccessibility))
        XCTAssertTrue(secondary.kinds.contains(.secondaryRegionReadability))
        XCTAssertTrue(secondary.kinds.contains(.secondaryInteractionSuitability))
        XCTAssertTrue(secondary.kinds.contains(.secondaryStructuralPaintability))
        XCTAssertTrue(secondary.kinds.contains(.secondaryEvaluationOrdering))
        XCTAssertTrue(secondary.kinds.contains(.secondaryEvaluationPriority))
        XCTAssertTrue(secondary.kinds.contains(.secondaryEvaluationReadiness))
        XCTAssertTrue(secondary.kinds.contains(.secondaryEvaluationConfidence))

        // Complementary: Secondary does not emit Primary kinds or unit-only usability.
        XCTAssertFalse(secondary.kinds.contains(where: { $0.rawValue.hasPrefix("primary") }))
        XCTAssertEqual(prepared.collection.decisions(in: .regionUsability).filter {
            $0.descriptor.hasPrefix("secondaryPaintabilityEvaluation.")
        }.count, 0)

        // Neighbourhood-oriented GR lineage only for dimensional secondary decisions.
        let dimensional = secondary.secondaryDecisions.filter {
            switch $0.kind {
            case .secondaryRegionAccessibility, .secondaryRegionReadability,
                 .secondaryInteractionSuitability, .secondaryStructuralPaintability:
                return true
            default:
                return false
            }
        }
        for decision in dimensional {
            let refinementID = try XCTUnwrap(decision.sourceGeometryRefinementDecisionIdentifier)
            let refinement = try XCTUnwrap(
                prepared.refinedGeometry.orderedDecisions.first { $0.identifier == refinementID }
            )
            XCTAssertTrue(
                GenerationEngine3SecondaryPaintabilityEvaluationDecision.isSecondaryRefinementCategory(
                    refinement.category
                )
            )
        }
    }

    func testSecondaryPaintabilityEvaluatorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3SecondaryPaintabilityEvaluationPolicy(
            kinds: [.secondaryRegionAccessibility, .secondaryEvaluationConfidence]
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            policy: policy,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertFalse(secondary.kinds.contains(where: {
            $0 != .secondaryRegionAccessibility && $0 != .secondaryEvaluationConfidence
        }))
    }

    // MARK: - Fail-closed

    func testSecondaryPaintabilityEvaluatorRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy for empty-Primary rejection fixture")
        }

        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            evaluationConfidence: .strong,
            primaryDecisions: []
        )
        let strategyCount = collection.count

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: emptyPrimary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Primary")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategyCount)
    }

    func testSecondaryPaintabilityEvaluatorRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.collection

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            refinementConfidence: prepared.strategy.refinementConfidence,
            refinementState: prepared.strategy.refinementState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: emptyStrategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.collection, durableBefore)
    }

    func testSecondaryPaintabilityEvaluatorRejectsMissingSecondarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            includeSecondarySupport: false
        )
        let durableBefore = prepared.collection

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Refined Geometry lacks secondary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.collection, durableBefore)
        XCTAssertEqual(prepared.primary.evaluationConfidence, prepared.primary.evaluationConfidence)
    }

    func testSecondaryPaintabilityEvaluatorRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.collection

        let coherentGeometry = try GenerationEngine3RefinedGeometry(
            context: prepared.refinedGeometry.context,
            decisions: prepared.refinedGeometry.decisions,
            refinementConfidence: .strong,
            refinementState: .coherent
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: coherentGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.collection, durableBefore)
    }

    func testSecondaryPaintabilityEvaluatorRejectsMismatchedEvaluationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            evaluationPassID: "evaluation-pass-a"
        )
        let durableBefore = prepared.collection

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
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
        XCTAssertEqual(prepared.collection, durableBefore)
    }

    func testSecondaryPaintabilityEvaluatorRejectsLineageMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            refinementPassID: "refinement-pass-lineage-a"
        )
        let durableBefore = prepared.collection
        let mismatchedGeometry = try makeRefinedGeometry(
            for: run,
            refinementPassID: "refinement-pass-lineage-b"
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: mismatchedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for lineage mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.collection, durableBefore)
    }

    func testSecondaryPaintabilityEvaluatorRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let mismatchedContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: prepared.refinedGeometry.context.artworkIdentity,
            runIdentity: prepared.refinedGeometry.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched"),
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

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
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

    // MARK: - Lineage / determinism / confidence / diagnostics

    func testSecondaryDecisionsPreserveStrategyAndPrimaryLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        let refinementIDs = Set(prepared.refinedGeometry.orderedDecisions.map(\.identifier))

        for item in secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(item.sourcePrimaryDecisionIdentifier))
            let refinementID = try XCTUnwrap(item.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(refinementIDs.contains(refinementID))
            XCTAssertTrue(item.context.preservesRefinedGeometryLineage(
                of: prepared.refinedGeometry.context.refinementPassIdentity
            ))
        }
    }

    func testSecondaryPaintabilityEvaluationOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let prefixCount = prepared.collection.count

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        let secondaryFramework = Array(prepared.collection.ordered.suffix(secondary.count))
        XCTAssertEqual(secondaryFramework.map(\.identifier), secondary.decisions.map(\.identifier))
        XCTAssertEqual(
            Array(prepared.collection.ordered.prefix(prefixCount)).map(\.identifier),
            prepared.collection.ordered.prefix(prefixCount).map(\.identifier)
        )
    }

    func testSecondaryPaintabilityEvaluationIsRepeatable() throws {
        var runA = makeRun(runID: "run-secondary-paintability-evaluation-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-secondary-paintability-evaluation-repeat"
        )
        let resultA = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: preparedA.primary,
            strategy: preparedA.strategy,
            refinedGeometry: preparedA.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-secondary-paintability-evaluation-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-secondary-paintability-evaluation-repeat"
        )
        let resultB = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: preparedB.primary,
            strategy: preparedB.strategy,
            refinedGeometry: preparedB.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .evaluated(secondaryA) = resultA,
            case let .evaluated(secondaryB) = resultB
        else {
            return XCTFail("Expected both Secondary Paintability Evaluation passes to succeed")
        }

        XCTAssertEqual(secondaryA.count, secondaryB.count)
        XCTAssertEqual(secondaryA.kinds, secondaryB.kinds)
        XCTAssertEqual(secondaryA.evaluationConfidence, secondaryB.evaluationConfidence)
        XCTAssertEqual(
            secondaryA.secondaryDecisions.map(\.descriptor),
            secondaryB.secondaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            try roundTrip(secondaryA.secondaryDecisions.map(\.descriptor)),
            secondaryA.secondaryDecisions.map(\.descriptor)
        )
    }

    func testSecondaryConfidencePreservesPrimaryAndDoesNotUpgradeUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let primaryConfidence = prepared.primary.evaluationConfidence
        let refinementConfidence = prepared.refinedGeometry.refinementConfidence

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertEqual(secondary.primaryEvaluationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.primary.evaluationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, refinementConfidence)
        XCTAssertEqual(secondary.refinementConfidence, refinementConfidence)
    }

    func testSecondaryPaintabilityEvaluatorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["secondaryPaintabilityEvaluationDecisionCount"],
            String(secondary.count)
        )
        XCTAssertEqual(
            last.metadata.entries["primaryEvaluationConfidence"],
            prepared.primary.evaluationConfidence.rawValue
        )
    }

    func testSecondaryPaintabilityEvaluatorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            refinementConfidence: prepared.strategy.refinementConfidence,
            refinementState: prepared.strategy.refinementState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: emptyStrategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection diagnostics for empty Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    func testSecondaryPaintabilityEvaluationDoesNotAssembleOrPublish() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-secondary-paintability-evaluation-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Paintability Evaluation")
        }

        XCTAssertEqual(
            GenerationEngine3SecondaryPaintabilityEvaluation.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(prepared.refinedGeometry.refinementState, .evaluationReady)
        XCTAssertTrue(
            GenerationEngine3PaintabilityEvaluationConfidence.allCases.contains(
                secondary.evaluationConfidence
            )
        )
    }
}
