//
//  GenerationEngine3PaintabilityEvaluationStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Paintability Evaluation Strategy.
//  No Primary Paintability Evaluation, Secondary Paintability Evaluation,
//  Paintability Evaluation Assembly, Quality Validation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PaintabilityEvaluationStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-paintability-evaluation-strategy",
        artworkID: String = "artwork-paintability-evaluation-strategy",
        configID: String = "config-paintability-evaluation-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-paintability-evaluation-strategy"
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
        reference: String = "fixture-paintability-evaluation-strategy-1"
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
                detail: "Test fixture admission failed for Paintability Evaluation Strategy."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-paintability-evaluation-strategy-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-paintability-evaluation-strategy-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRefinementContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-paintability-evaluation-strategy-1",
        refinementPassID: String = "refinement-pass-paintability-evaluation-strategy-1"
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
        constructionPassID: String = "construction-pass-paintability-evaluation-strategy-1",
        refinementPassID: String = "refinement-pass-paintability-evaluation-strategy-1",
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        includeGroupedDecisions: Bool = true
    ) throws -> GenerationEngine3RefinedGeometry {
        let context = try makeRefinementContext(
            for: run,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)

        if includeGroupedDecisions {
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
                descriptor: "primaryGeometryRefinement.boundaryQuality:edge-a-b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.primary.1"
                )
            )
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.regionReadability.0"),
                category: .regionReadability,
                confidence: .moderate,
                descriptor: "secondaryGeometryRefinement.regionReadability:extent-a",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.0"
                )
            )
        } else {
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.flat.0"),
                category: .geometryForm,
                confidence: .strong,
                descriptor: "flat.geometryForm:token-0",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.flat.0"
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
        evaluationPassID: String = "evaluation-pass-paintability-evaluation-strategy-1"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCollection {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinedGeometry.context,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        return GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Strategy Decision creation

    func testPaintabilityEvaluationStrategyDecisionCreation() throws {
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let sourceRefinement = GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0")
        let framework = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "paintabilityEvaluationStrategy.evaluationPriority.geometryForm.0"
            ),
            category: .evaluationPriority,
            confidence: .moderate,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "paintabilityEvaluationStrategy.evaluationPriority:geometryForm:refinement.geometryForm.0",
            sourceGeometryRefinementDecisionIdentifier: sourceRefinement
        )

        let strategyDecision = try GenerationEngine3PaintabilityEvaluationStrategyDecision(
            kind: .evaluationPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .evaluationPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, evaluationContext)
        XCTAssertEqual(strategyDecision.sourceGeometryRefinementDecisionIdentifier, sourceRefinement)
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.owningDomain,
            .paintabilityEvaluation
        )
    }

    func testPaintabilityEvaluationStrategyDecisionRejectsMismatchedCategory() {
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
            descriptor: "not-strategy",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationStrategyDecision(
                kind: .evaluationPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPaintabilityEvaluationStrategyDecisionRequiresRefinedGeometryLineage() {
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
            category: .evaluationPriority,
            confidence: .strong,
            context: evaluationContext,
            ordinal: 0,
            descriptor: "paintabilityEvaluationStrategy.evaluationPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationStrategyDecision(
                kind: .evaluationPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPaintabilityEvaluationStrategyKindCatalogue() {
        let expected: [GenerationEngine3PaintabilityEvaluationStrategyKind] = [
            .evaluationSequencing,
            .evaluationPriority,
            .evaluationOrder,
            .paintabilityEvaluationReadiness,
            .evaluationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationStrategyKind.allCases, expected)
    }

    func testPaintabilityEvaluationStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: .evaluationSequencing),
            .evaluationPriority
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: .evaluationPriority),
            .evaluationPriority
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: .evaluationOrder),
            .evaluationPriority
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: .paintabilityEvaluationReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyDecision.category(for: .evaluationConfidence),
            .confidence
        )
    }

    // MARK: - Valid admission

    func testPaintabilityEvaluationStrategistTransformsRefinedGeometryIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(
            "evaluation-pass-paintability-evaluation-strategy-1"
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let geometryBefore = refinedGeometry

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, refinedGeometry.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.constructionPassIdentity, refinedGeometry.context.constructionPassIdentity)
        XCTAssertEqual(strategy.refinementPassIdentity, refinedGeometry.context.refinementPassIdentity)
        XCTAssertEqual(strategy.evaluationPassIdentity, evaluationPass)
        XCTAssertEqual(strategy.refinementConfidence, refinedGeometry.refinementConfidence)
        XCTAssertEqual(strategy.refinementState, refinedGeometry.refinementState)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .evaluationPriority || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(decision.descriptor.hasPrefix("paintabilityEvaluationStrategy."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(refinedGeometry, geometryBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(decisionCollection.decisions(in: .regionUsability).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionAccessibility).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionReadability).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .interactionSuitability).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .geometricPaintability).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .structuralPaintability).count, 0)
    }

    func testPaintabilityEvaluationStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)
        let policy = GenerationEngine3PaintabilityEvaluationStrategyPolicy(
            kinds: [.evaluationSequencing, .evaluationConfidence]
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            policy: policy,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .evaluationSequencing && $0 != .evaluationConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.evaluationSequencing, .evaluationConfidence])
        )
    }

    func testPaintabilityEvaluationStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.evaluationSequencing))
        XCTAssertTrue(strategy.kinds.contains(.evaluationPriority))
        XCTAssertTrue(strategy.kinds.contains(.evaluationOrder))
        XCTAssertTrue(strategy.kinds.contains(.paintabilityEvaluationReadiness))
        XCTAssertTrue(strategy.kinds.contains(.evaluationConfidence))

        XCTAssertEqual(
            strategy.kinds.filter { $0 == .evaluationSequencing }.count,
            refinedGeometry.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .evaluationOrder }.count,
            refinedGeometry.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .evaluationPriority }.count,
            refinedGeometry.decisionCount
        )
        XCTAssertEqual(strategy.kinds.filter { $0 == .paintabilityEvaluationReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .evaluationConfidence }.count, 1)
    }

    // MARK: - Fail-closed eligibility

    func testPaintabilityEvaluationStrategistRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeRefinementContext(
            for: run,
            constructionPassID: "construction-pass-empty",
            refinementPassID: "refinement-pass-empty"
        )
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: context,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var decisionCollection = makeEvaluationCollection(
            for: emptyGeometry,
            evaluationPassID: "evaluation-pass-empty"
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: emptyGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Refined Geometry")
        }

        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsNonAuthoritativeRefinementConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run, refinementConfidence: .weak)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Geometry Refinement Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsNonEvaluationReadyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run, refinementState: .coherent)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsMissingProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Intentionally do not admit — missing Source Identity on the Generation Run.

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("fabricated-source-without-admission"),
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-missing-provenance"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-missing-provenance"
            )
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-missing-provenance"
            )
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: refinementContext)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.missing.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:missing-provenance",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.missing.0"
            )
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: collection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var decisionCollection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: "evaluation-pass-missing-provenance"
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-missing-provenance"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing provenance / unadmitted run")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsMissingLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(
            for: run,
            refinementPassID: "refinement-pass-lineage-a"
        )
        // Collection preserves a different refinement pass — lineage mismatch.
        let mismatchedContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: try makeRefinementContext(
                for: run,
                refinementPassID: "refinement-pass-lineage-b"
            ),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-lineage"
            )
        )
        var decisionCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: mismatchedContext
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-lineage"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Refined Geometry lineage")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsConfigurationMismatch() throws {
        var run = makeRun(configID: "config-paintability-evaluation-strategy-a")
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity(
                "config-paintability-evaluation-strategy-b"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-config-mismatch"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-config-mismatch"
            )
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-config-mismatch"
            )
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: refinementContext)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.config.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:config-mismatch",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.config.0"
            )
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: collection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var decisionCollection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: "evaluation-pass-config-mismatch"
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-config-mismatch"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for configuration mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)

        let mismatchedContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: refinedGeometry.context.artworkIdentity,
            runIdentity: refinedGeometry.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched-identity"),
            configurationIdentity: refinedGeometry.context.configurationIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-source-mismatch"
            )
        )
        var decisionCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: mismatchedContext
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-source-mismatch"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testPaintabilityEvaluationStrategistRejectsMismatchedEvaluationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: "evaluation-pass-a"
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched evaluation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Lineage preservation

    func testPaintabilityEvaluationDecisionsPreserveRefinedGeometryLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let refinedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage"
        )
        var decisionCollection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: "evaluation-pass-lineage"
        )

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        let refinementIDs = Set(refinedGeometry.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(item.context.preservesRegionModelLineage(of: constructionPass))
            XCTAssertTrue(item.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
            ))
            let sourceRefinementID = try XCTUnwrap(item.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(refinementIDs.contains(sourceRefinementID))
        }

        XCTAssertEqual(strategy.constructionPassIdentity, constructionPass)
        XCTAssertEqual(strategy.refinementPassIdentity, refinementPass)
    }

    // MARK: - Deterministic ordering / recording

    func testPaintabilityEvaluationStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertEqual(
            strategy.strategyDecisions.map(\.ordinal),
            Array(0..<UInt64(strategy.count))
        )
        XCTAssertEqual(
            decisionCollection.ordered.map(\.identifier),
            strategy.decisions.map(\.identifier)
        )
        XCTAssertEqual(
            decisionCollection.ordered,
            decisionCollection.ordered.sorted()
        )

        let firstKinds = Array(strategy.kinds.prefix(refinedGeometry.groupCount))
        XCTAssertEqual(
            firstKinds,
            Array(
                repeating: GenerationEngine3PaintabilityEvaluationStrategyKind.evaluationSequencing,
                count: refinedGeometry.groupCount
            )
        )
    }

    func testPaintabilityEvaluationStrategyWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)

        let preexisting = try decisionCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("preexisting.decision"),
            category: .evaluationPriority,
            confidence: .moderate,
            descriptor: "preexisting.seed",
            sourceGeometryRefinementDecisionIdentifier: refinedGeometry.orderedDecisions.first?.identifier
        )
        let durableBefore = decisionCollection

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-wrong"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected fail-closed rejection leaving durable collection unchanged")
        }

        XCTAssertEqual(decisionCollection, durableBefore)
        XCTAssertEqual(decisionCollection.count, 1)
        XCTAssertEqual(decisionCollection.ordered.first, preexisting)
    }

    // MARK: - Diagnostics

    func testPaintabilityEvaluationStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["paintabilityEvaluationStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["refinementConfidence"],
            refinedGeometry.refinementConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["refinementState"],
            refinedGeometry.refinementState.rawValue
        )
    }

    func testPaintabilityEvaluationStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeRefinementContext(
            for: run,
            constructionPassID: "construction-pass-empty",
            refinementPassID: "refinement-pass-empty"
        )
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: context,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var decisionCollection = makeEvaluationCollection(
            for: emptyGeometry,
            evaluationPassID: "evaluation-pass-empty"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: emptyGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Refined Geometry")
        }

        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability / confidence / readiness

    func testPaintabilityEvaluationStrategyIsRepeatable() throws {
        var runA = makeRun(runID: "run-paintability-evaluation-strategy-a")
        var diagnosticsA = makeCollector(for: runA)
        try admit(&runA, diagnostics: &diagnosticsA, reference: "fixture-paintability-evaluation-strategy-repeat")
        let refinedGeometryA = try makeRefinedGeometry(
            for: runA,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat"
        )
        var decisionsA = makeEvaluationCollection(
            for: refinedGeometryA,
            evaluationPassID: "evaluation-pass-repeat"
        )

        let resultA = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometryA,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-paintability-evaluation-strategy-b")
        var diagnosticsB = makeCollector(for: runB)
        try admit(&runB, diagnostics: &diagnosticsB, reference: "fixture-paintability-evaluation-strategy-repeat")
        let refinedGeometryB = try makeRefinedGeometry(
            for: runB,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat"
        )
        var decisionsB = makeEvaluationCollection(
            for: refinedGeometryB,
            evaluationPassID: "evaluation-pass-repeat"
        )

        let resultB = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometryB,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .strategised(strategyA) = resultA,
            case let .strategised(strategyB) = resultB
        else {
            return XCTFail("Expected both Paintability Evaluation Strategy passes to succeed")
        }

        XCTAssertEqual(strategyA.count, strategyB.count)
        XCTAssertEqual(strategyA.kinds, strategyB.kinds)
        XCTAssertEqual(
            strategyA.strategyDecisions.map(\.descriptor),
            strategyB.strategyDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            strategyA.strategyDecisions.map(\.confidence),
            strategyB.strategyDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(strategyA.strategyDecisions.map(\.descriptor)),
            strategyA.strategyDecisions.map(\.descriptor)
        )
    }

    func testEvaluationConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.evaluationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.evaluationConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.evaluationConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.evaluationConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.evaluationConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .strong,
                refinementState: .evaluationReady
            ),
            "validationReady"
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .moderate,
                refinementState: .evaluationReady
            ),
            "validationReady"
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .weak,
                refinementState: .evaluationReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .ambiguous,
                refinementState: .evaluationReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .strong,
                refinementState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyPolicy.readinessToken(
                for: .strong,
                refinementState: .incomplete
            ),
            "incomplete"
        )
    }

    // MARK: - Non-mutation / no lifecycle advancement / ownership boundary

    func testPaintabilityEvaluationStrategyDoesNotMutateGeometryOrAdvanceLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var decisionCollection = makeEvaluationCollection(for: refinedGeometry)
        let geometryBefore = refinedGeometry
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Paintability Evaluation Strategy")
        }

        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationStrategy.owningDomain, .paintabilityEvaluation)
        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(refinedGeometry, geometryBefore)
        XCTAssertEqual(refinedGeometry.refinementState, .evaluationReady)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        // Strategy may emit a readiness *token*; it must not produce a validation-ready product.
        let readiness = strategy.strategyDecisions.first { $0.kind == .paintabilityEvaluationReadiness }
        XCTAssertNotNil(readiness)
        XCTAssertTrue(readiness?.descriptor.contains("validationReady") == true)
    }
}
