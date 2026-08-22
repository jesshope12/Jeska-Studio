//
//  GenerationEngine3PaintabilityEvaluationAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Paintability Evaluation Assembly.
//  No Quality Validation, Annotation, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PaintabilityEvaluationAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-paintability-evaluation-assembly",
        artworkID: String = "artwork-paintability-evaluation-assembly",
        configID: String = "config-paintability-evaluation-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-paintability-evaluation-assembly"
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
        reference: String = "fixture-paintability-evaluation-assembly-1"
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
                detail: "Test fixture admission failed for Paintability Evaluation Assembly."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-paintability-evaluation-assembly-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-paintability-evaluation-assembly-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRefinementContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-paintability-evaluation-assembly-1",
        refinementPassID: String = "refinement-pass-paintability-evaluation-assembly-1"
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
        constructionPassID: String = "construction-pass-paintability-evaluation-assembly-1",
        refinementPassID: String = "refinement-pass-paintability-evaluation-assembly-1",
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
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

        return try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    private func makeEvaluationCollection(
        for refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationPassID: String = "evaluation-pass-paintability-evaluation-assembly-1"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCollection {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinedGeometry.context,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        return GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
    }

    private func prepareEvaluationPipeline(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        refinedGeometry: GenerationEngine3RefinedGeometry? = nil,
        constructionPassID: String = "construction-pass-paintability-evaluation-assembly-1",
        refinementPassID: String = "refinement-pass-paintability-evaluation-assembly-1",
        evaluationPassID: String = "evaluation-pass-paintability-evaluation-assembly-1",
        reference: String = "fixture-paintability-evaluation-assembly-1"
    ) throws -> (
        refinedGeometry: GenerationEngine3RefinedGeometry,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        collection: GenerationEngine3PaintabilityEvaluationDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedGeometry = try refinedGeometry ?? makeRefinedGeometry(
            for: run,
            constructionPassID: constructionPassID,
            refinementPassID: refinementPassID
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
                detail: "Test fixture Paintability Evaluation Strategy failed for Assembly."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: resolvedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Test fixture Primary Paintability Evaluation failed for Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: resolvedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Test fixture Secondary Paintability Evaluation failed for Assembly."
            )
        }

        return (resolvedGeometry, strategy, primary, secondary, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Assembly lineage grouping

    func testAssemblyLineageKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.allCases,
            [
                .paintabilityEvaluationStrategy,
                .primaryPaintabilityEvaluation,
                .secondaryPaintabilityEvaluation,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.paintabilityEvaluationDomainLineages,
            [
                .paintabilityEvaluationStrategy,
                .primaryPaintabilityEvaluation,
                .secondaryPaintabilityEvaluation,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssembly.owningDomain,
            .paintabilityEvaluation
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssembler.domain,
            .paintabilityEvaluation
        )
    }

    func testAssemblyLineageGroupRejectsMismatchedDescriptorLineage() {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1")
        )
        let secondaryDecision = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("decision-secondary"),
            category: .regionAccessibility,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "secondaryPaintabilityEvaluation.secondaryRegionAccessibility:token",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.boundaryQuality.0"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationAssemblyLineageGroup(
                kind: .paintabilityEvaluationStrategy,
                decisions: [secondaryDecision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Successful assembly

    func testAssemblerOrganisesDecisionsIntoAssemblyLineageGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let geometryBefore = prepared.refinedGeometry

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(
            assembly.kinds,
            [
                .paintabilityEvaluationStrategy,
                .primaryPaintabilityEvaluation,
                .secondaryPaintabilityEvaluation,
            ]
        )
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.decisionCount, prepared.collection.count)
        XCTAssertFalse(assembly.evaluation.isEmpty)
        XCTAssertEqual(assembly.evaluationState, .validationReady)

        for group in assembly.lineageGroups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
    }

    // MARK: - Decision consolidation

    func testAssemblerDoesNotCreateNewPaintabilityEvaluationDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let sourceIDs = Set(prepared.collection.ordered.map(\.identifier))

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.collection.decision(for: decision.identifier))
            XCTAssertEqual(decision, source)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
            XCTAssertEqual(decision.descriptor, source.descriptor)
        }
    }

    func testAssemblerPreservesStrategyPrimaryAndSecondaryOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        let secondaryIDs = Set(prepared.secondary.secondaryDecisions.map(\.identifier))

        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .paintabilityEvaluationStrategy }?
                    .decisions.map(\.identifier) ?? []
            ),
            strategyIDs
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryPaintabilityEvaluation }?
                    .decisions.map(\.identifier) ?? []
            ),
            primaryIDs
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryPaintabilityEvaluation }?
                    .decisions.map(\.identifier) ?? []
            ),
            secondaryIDs
        )

        // No reinterpretation of categories or confidence.
        for decision in prepared.primary.decisions {
            let assembled = try XCTUnwrap(
                assembly.orderedDecisions.first { $0.identifier == decision.identifier }
            )
            XCTAssertEqual(assembled.category, decision.category)
            XCTAssertEqual(assembled.confidence, decision.confidence)
        }
        for decision in prepared.secondary.decisions {
            let assembled = try XCTUnwrap(
                assembly.orderedDecisions.first { $0.identifier == decision.identifier }
            )
            XCTAssertEqual(assembled.category, decision.category)
            XCTAssertEqual(assembled.confidence, decision.confidence)
        }
    }

    func testAssemblyOrderingIsDeterministicByLineageThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .paintabilityEvaluationStrategy,
            .primaryPaintabilityEvaluation,
            .secondaryPaintabilityEvaluation,
        ])

        let expectedOrder =
            prepared.strategy.decisions.map(\.identifier)
            + prepared.primary.decisions.map(\.identifier)
            + prepared.secondary.decisions.map(\.identifier)
        XCTAssertEqual(assembly.orderedDecisions.map(\.identifier), expectedOrder)

        for group in assembly.lineageGroups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }
    }

    // MARK: - Confidence

    func testAssemblyAggregatesWeakestPaintabilityEvaluationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let refinementConfidenceBefore = prepared.refinedGeometry.refinementConfidence
        let primaryConfidenceBefore = prepared.primary.evaluationConfidence
        let secondaryConfidenceBefore = prepared.secondary.evaluationConfidence

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        let expected = try GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationConfidence(
            from: prepared.collection.ordered
        )
        XCTAssertEqual(assembly.evaluationConfidence, expected)
        XCTAssertEqual(assembly.evaluation.evaluationConfidence, expected)
        XCTAssertEqual(
            assembly.evaluationState,
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: expected)
        )

        // Primary / Secondary confidence preserved; Geometry Refinement confidence unchanged.
        XCTAssertEqual(prepared.primary.evaluationConfidence, primaryConfidenceBefore)
        XCTAssertEqual(prepared.secondary.evaluationConfidence, secondaryConfidenceBefore)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, refinementConfidenceBefore)

        // Weakest-confidence principle — cannot upgrade.
        XCTAssertEqual(
            try GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationConfidence(
                from: [
                    GenerationEngine3PaintabilityEvaluationDecision(
                        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("a"),
                        category: .confidence,
                        confidence: .strong,
                        context: prepared.collection.context,
                        ordinal: 0,
                        descriptor: "paintabilityEvaluationStrategy.evaluationConfidence:strong:token",
                        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                            "refinement.1"
                        )
                    ),
                    GenerationEngine3PaintabilityEvaluationDecision(
                        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("b"),
                        category: .confidence,
                        confidence: .weak,
                        context: prepared.collection.context,
                        ordinal: 1,
                        descriptor: "primaryPaintabilityEvaluation.primaryEvaluationConfidence:weak:token",
                        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                            "refinement.2"
                        )
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .strong),
            .validationReady
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .ambiguous),
            .incomplete
        )
    }

    // MARK: - State ownership

    func testAssemblyAloneProducesValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        // Strategy / Primary / Secondary do not publish PaintabilityEvaluation validationReady.
        // They produce intermediate records without evaluationState.
        XCTAssertFalse(prepared.strategy.isEmpty)
        XCTAssertFalse(prepared.primary.isEmpty)
        XCTAssertFalse(prepared.secondary.isEmpty)

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(assembly.evaluationState, .validationReady)
        XCTAssertEqual(assembly.evaluation.evaluationState, .validationReady)
    }

    // MARK: - Lineage / provenance

    func testAssemblyPreservesFullProvenanceAndLineageChain() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-paintability-assembly-lineage")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity(
            "construction-pass-lineage"
        )
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity(
            "refinement-pass-lineage"
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(
            "evaluation-pass-lineage"
        )
        let refinedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage"
        )
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics,
            refinedGeometry: refinedGeometry,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            reference: "fixture-paintability-assembly-lineage"
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        // Construction → Refinement → Strategy → Primary → Secondary → Assembly
        XCTAssertEqual(assembly.constructionPassIdentity, constructionPass)
        XCTAssertEqual(assembly.refinementPassIdentity, refinementPass)
        XCTAssertEqual(assembly.evaluationPassIdentity, evaluationPass)
        XCTAssertTrue(assembly.evaluation.preservesRegionModelLineage(of: constructionPass))
        XCTAssertTrue(assembly.evaluation.preservesRefinedGeometryLineage(of: refinementPass))
        XCTAssertTrue(assembly.evaluation.belongs(to: evaluationPass))

        XCTAssertEqual(assembly.sourceIdentity, prepared.collection.context.sourceIdentity)
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)

        for decision in assembly.orderedDecisions {
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            XCTAssertTrue(decision.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(decision.context.belongs(to: evaluationPass))
            XCTAssertNotNil(decision.sourceGeometryRefinementDecisionIdentifier)
        }

        XCTAssertEqual(prepared.strategy.constructionPassIdentity, constructionPass)
        XCTAssertEqual(prepared.primary.refinementPassIdentity, refinementPass)
        XCTAssertEqual(prepared.secondary.evaluationPassIdentity, evaluationPass)
    }

    // MARK: - Fail-closed

    func testAssemblerRejectsMissingStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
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

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: emptyStrategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Strategy")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    func testAssemblerRejectsMissingPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        // Keep primaryEvaluationConfidence aligned so emptiness is the fail-closed cause.
        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: prepared.primary.sourceIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            refinementConfidence: prepared.primary.refinementConfidence,
            refinementState: prepared.primary.refinementState,
            evaluationConfidence: prepared.secondary.primaryEvaluationConfidence,
            primaryDecisions: []
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: emptyPrimary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Primary")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsMissingSecondary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(
            "evaluation-pass-paintability-evaluation-assembly-1"
        )

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary fixture")
        }

        // Collection has Strategy + Primary only — missing Secondary lineage.
        let emptySecondary = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: primary.sourceIdentity,
            constructionPassIdentity: primary.constructionPassIdentity,
            refinementPassIdentity: primary.refinementPassIdentity,
            evaluationPassIdentity: primary.evaluationPassIdentity,
            configurationIdentity: primary.configurationIdentity,
            runIdentity: primary.runIdentity,
            refinementConfidence: primary.refinementConfidence,
            refinementState: primary.refinementState,
            primaryEvaluationConfidence: primary.evaluationConfidence,
            evaluationConfidence: .ambiguous,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: emptySecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Secondary is missing")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsSourceGeometryMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let mismatchedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: "construction-pass-mismatched",
            refinementPassID: "refinement-pass-mismatched"
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: mismatchedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source geometry mismatch")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-mismatched"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for pass identity mismatch")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsRunIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        var otherRun = makeRun(runID: "run-other-paintability-assembly")
        var otherDiagnostics = makeCollector(for: otherRun)
        try admit(
            &otherRun,
            diagnostics: &otherDiagnostics,
            reference: "fixture-paintability-assembly-other-run"
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &otherRun,
            decisionCollection: prepared.collection,
            diagnostics: &otherDiagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for run identity mismatch")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertTrue(
            error.kind == .ownershipViolation || error.kind == .missingRequiredFacet
        )
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsInvalidRefinedGeometryState() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let coherentGeometry = try makeRefinedGeometry(
            for: run,
            refinementState: .coherent
        )

        // Build a matching pipeline under a policy that allows non-evaluationReady geometry
        // is not available for Strategy — Strategy also requires evaluationReady.
        // Directly exercise assembly eligibility with durable records from an evaluationReady
        // pipeline, then swap in coherent geometry.
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: coherentGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for invalid Refined Geometry state")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertTrue(
            error.kind == .contractUnmet || error.kind == .ownershipViolation
        )
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        // Corrupt one strategy decision descriptor lineage while keeping identity set.
        var corruptedDecisions = prepared.strategy.strategyDecisions
        let original = corruptedDecisions[0]
        let corruptedFramework = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: "notAValidAssemblyLineage.descriptor",
            sourceGeometryRefinementDecisionIdentifier: original.sourceGeometryRefinementDecisionIdentifier
        )
        corruptedDecisions[0] = try GenerationEngine3PaintabilityEvaluationStrategyDecision(
            kind: original.kind,
            decision: corruptedFramework
        )
        let corruptedStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            refinementConfidence: prepared.strategy.refinementConfidence,
            refinementState: prepared.strategy.refinementState,
            strategyDecisions: corruptedDecisions
        )

        // Collection still has original descriptors — body mismatch / descriptor mismatch.
        var corruptedCollection = prepared.collection
        // Replace the collected decision body with the corrupted descriptor.
        var rebuilt = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: prepared.collection.context
        )
        for decision in prepared.collection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }
        corruptedCollection = rebuilt

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: corruptedStrategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: corruptedCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for descriptor mismatch")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
    }

    func testAssemblerRejectsIncompletePrimaryLineageInCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(
            "evaluation-pass-paintability-evaluation-assembly-1"
        )

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        // Incomplete: Strategy only in collection; fabricate empty-ish primary/secondary won't match.
        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: strategy.sourceIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            refinementConfidence: strategy.refinementConfidence,
            refinementState: strategy.refinementState,
            evaluationConfidence: .ambiguous,
            primaryDecisions: []
        )
        let emptySecondary = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: strategy.sourceIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            refinementConfidence: strategy.refinementConfidence,
            refinementState: strategy.refinementState,
            primaryEvaluationConfidence: .ambiguous,
            evaluationConfidence: .ambiguous,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: emptyPrimary,
            secondary: emptySecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for incomplete Primary / Secondary")
        }
        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
    }

    // MARK: - Non-mutation

    func testAssemblerDoesNotMutateUpstreamObjects() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let geometryBefore = prepared.refinedGeometry
        let strategyBefore = prepared.strategy
        let primaryBefore = prepared.primary
        let secondaryBefore = prepared.secondary
        let collectionBefore = prepared.collection
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let provenanceBefore = run.provenance
        let refinementConfidenceBefore = prepared.refinedGeometry.refinementConfidence

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case .assembled = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.strategy, strategyBefore)
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.secondary, secondaryBefore)
        XCTAssertEqual(prepared.collection, collectionBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.provenance, provenanceBefore)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    // MARK: - Downstream boundary

    func testAssemblyResultIsReadyForQualityValidationWithoutDownstreamContent() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(assembly.evaluationState, .validationReady)

        // Downstream domains must remain absent from Assembly product / CAM.
        let encoded = try JSONEncoder().encode(assembly)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("QualityValidation"))
        XCTAssertFalse(json.contains("qualityValidation"))
        XCTAssertFalse(json.contains("AnnotationPlanning"))
        XCTAssertFalse(json.contains("PublicationReadiness"))
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    // MARK: - Diagnostics

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-paintability-evaluation-assembly-1"
            ),
            into: &run,
            decisionCollection: prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Paintability Evaluation Assembly")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(last.metadata.entries["decisionCount"], String(assembly.decisionCount))
        XCTAssertEqual(last.metadata.entries["groupCount"], String(assembly.groupCount))
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            assembly.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["evaluationConfidence"],
            assembly.evaluationConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["evaluationState"],
            assembly.evaluationState.rawValue
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        let emptyCollection = makeEvaluationCollection(for: refinedGeometry)
        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: emptyCollection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: []
        )
        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: emptyCollection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            evaluationConfidence: .ambiguous,
            primaryDecisions: []
        )
        let emptySecondary = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: emptyCollection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            primaryEvaluationConfidence: .ambiguous,
            evaluationConfidence: .ambiguous,
            secondaryDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: emptyStrategy,
            primary: emptyPrimary,
            secondary: emptySecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: emptyCollection.context.evaluationPassIdentity,
            into: &run,
            decisionCollection: emptyCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty assembly inputs")
        }

        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .paintabilityEvaluation)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Determinism

    func testPaintabilityEvaluationAssemblyIsRepeatable() throws {
        var runA = makeRun(runID: "run-paintability-evaluation-assembly-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareEvaluationPipeline(
            into: &runA,
            diagnostics: &diagnosticsA,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            evaluationPassID: "evaluation-pass-repeat",
            reference: "fixture-paintability-evaluation-assembly-repeat"
        )

        let resultA = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: preparedA.strategy,
            primary: preparedA.primary,
            secondary: preparedA.secondary,
            refinedGeometry: preparedA.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-repeat"
            ),
            into: &runA,
            decisionCollection: preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-paintability-evaluation-assembly-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareEvaluationPipeline(
            into: &runB,
            diagnostics: &diagnosticsB,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            evaluationPassID: "evaluation-pass-repeat",
            reference: "fixture-paintability-evaluation-assembly-repeat"
        )

        let resultB = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: preparedB.strategy,
            primary: preparedB.primary,
            secondary: preparedB.secondary,
            refinedGeometry: preparedB.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-repeat"
            ),
            into: &runB,
            decisionCollection: preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .assembled(assemblyA) = resultA,
            case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both Paintability Evaluation Assembly passes to succeed")
        }

        XCTAssertEqual(assemblyA.decisionCount, assemblyB.decisionCount)
        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.evaluationConfidence, assemblyB.evaluationConfidence)
        XCTAssertEqual(assemblyA.evaluationState, assemblyB.evaluationState)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            try roundTrip(assemblyA.orderedDecisions.map(\.descriptor)),
            assemblyA.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(try roundTrip(assemblyA.evaluation), assemblyA.evaluation)
        XCTAssertEqual(try roundTrip(assemblyA), assemblyA)
    }

    func testCollectionMatchAndCollectionReconcileAreNotIdenticalOperations() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareEvaluationPipeline(
            into: &run,
            diagnostics: &diagnostics
        )
        let policy = GenerationEngine3PaintabilityEvaluationAssemblyPolicy.default

        XCTAssertNil(
            policy.evaluateEligibility(
                strategy: prepared.strategy,
                primary: prepared.primary,
                secondary: prepared.secondary,
                refinedGeometry: prepared.refinedGeometry,
                collection: prepared.collection,
                against: run
            )
        )
        XCTAssertNoThrow(
            try policy.organise(
                strategy: prepared.strategy,
                primary: prepared.primary,
                secondary: prepared.secondary,
                collection: prepared.collection
            )
        )

        let original = prepared.strategy.strategyDecisions[0].decision
        let corruptedFramework = GenerationEngine3PaintabilityEvaluationDecision(
            identifier: original.identifier,
            category: original.category,
            confidence: original.confidence,
            context: original.context,
            ordinal: original.ordinal,
            descriptor: original.descriptor + ".body-mismatch",
            sourceGeometryRefinementDecisionIdentifier: original.sourceGeometryRefinementDecisionIdentifier
        )
        var rebuilt = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: prepared.collection.context
        )
        for decision in prepared.collection.ordered {
            if decision.identifier == original.identifier {
                try rebuilt.append(corruptedFramework)
            } else {
                try rebuilt.append(decision)
            }
        }

        let matchError = policy.evaluateEligibility(
            strategy: prepared.strategy,
            primary: prepared.primary,
            secondary: prepared.secondary,
            refinedGeometry: prepared.refinedGeometry,
            collection: rebuilt,
            against: run
        )
        XCTAssertEqual(matchError?.kind, .contractUnmet)
        XCTAssertEqual(
            matchError?.detail,
            "Paintability Evaluation assembly decision body mismatch between subsystem output and shared collection."
        )

        XCTAssertThrowsError(
            try policy.organise(
                strategy: prepared.strategy,
                primary: prepared.primary,
                secondary: prepared.secondary,
                collection: rebuilt
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertEqual(
                contract?.detail,
                "Paintability Evaluation assembly could not reconcile consolidated decision with the shared decision collection."
            )
        }
    }
}
