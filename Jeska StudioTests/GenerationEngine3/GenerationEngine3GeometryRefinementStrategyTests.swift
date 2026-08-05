//
//  GenerationEngine3GeometryRefinementStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Geometry Refinement Strategy.
//  No Primary Geometry Refinement, Secondary Geometry Refinement,
//  Refined Geometry Assembly, Paintability Evaluation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3GeometryRefinementStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-geometry-refinement-strategy",
        artworkID: String = "artwork-geometry-refinement-strategy",
        configID: String = "config-geometry-refinement-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-geometry-refinement-strategy"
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
        reference: String = "fixture-geometry-refinement-strategy-1"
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
                detail: "Test fixture admission failed for Geometry Refinement Strategy."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-geometry-refinement-strategy-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-geometry-refinement-strategy-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRegionModel(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-geometry-refinement-strategy-1",
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .strong,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        includeGroupedDecisions: Bool = true
    ) throws -> GenerationEngine3RegionModel {
        let context = try makeConstructionContext(for: run, constructionPassID: constructionPassID)
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)

        if includeGroupedDecisions {
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.strategy.0"),
                category: .constructionPriority,
                confidence: .strong,
                descriptor: "constructionStrategy.constructionPriority:regionIdentity:token-0",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.strategy.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.primary.0"),
                category: .regionIdentity,
                confidence: .moderate,
                descriptor: "primaryRegionConstruction.regionIdentity:mass-a",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.structural.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.secondary.0"),
                category: .structuralRelationship,
                confidence: .moderate,
                descriptor: "secondaryRegionConstruction.structuralRelationship:adjacency-a-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.detail.0"
                )
            )
        } else {
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.flat.0"),
                category: .regionIdentity,
                confidence: .strong,
                descriptor: "flat.regionIdentity:token-0",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.flat.0"
                )
            )
        }

        return try GenerationEngine3RegionModel(
            context: context,
            decisions: collection,
            constructionConfidence: constructionConfidence,
            constructionState: constructionState
        )
    }

    private func makeRefinementCollection(
        for regionModel: GenerationEngine3RegionModel,
        refinementPassID: String = "refinement-pass-geometry-refinement-strategy-1"
    ) -> GenerationEngine3GeometryRefinementDecisionCollection {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: regionModel.context,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        return GenerationEngine3GeometryRefinementDecisionCollection(context: context)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Geometry Refinement Strategy Decision creation

    func testGeometryRefinementStrategyDecisionCreation() throws {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let sourceConstruction = GenerationEngine3RegionConstructionDecisionIdentifier("construction.strategy.0")
        let framework = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "geometryRefinementStrategy.refinementPriority.regionIdentity.0"
            ),
            category: .refinementPriority,
            confidence: .moderate,
            context: refinementContext,
            ordinal: 0,
            descriptor: "geometryRefinementStrategy.refinementPriority:regionIdentity:construction.strategy.0",
            sourceRegionConstructionDecisionIdentifier: sourceConstruction
        )

        let strategyDecision = try GenerationEngine3GeometryRefinementStrategyDecision(
            kind: .refinementPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .refinementPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, refinementContext)
        XCTAssertEqual(strategyDecision.sourceRegionConstructionDecisionIdentifier, sourceConstruction)
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.owningDomain,
            .geometryRefinement
        )
    }

    func testGeometryRefinementStrategyDecisionRejectsMismatchedCategory() {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let decision = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-wrong-category"),
            category: .geometryForm,
            confidence: .strong,
            context: refinementContext,
            ordinal: 0,
            descriptor: "not-strategy",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3GeometryRefinementStrategyDecision(
                kind: .refinementPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testGeometryRefinementStrategyDecisionRequiresRegionModelLineage() {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let decision = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-no-lineage"),
            category: .refinementPriority,
            confidence: .strong,
            context: refinementContext,
            ordinal: 0,
            descriptor: "geometryRefinementStrategy.refinementPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3GeometryRefinementStrategyDecision(
                kind: .refinementPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testGeometryRefinementStrategyKindCatalogue() {
        let expected: [GenerationEngine3GeometryRefinementStrategyKind] = [
            .refinementSequencing,
            .refinementPriority,
            .refinementOrder,
            .refinedGeometryReadiness,
            .refinementConfidence,
        ]
        XCTAssertEqual(GenerationEngine3GeometryRefinementStrategyKind.allCases, expected)
    }

    func testGeometryRefinementStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.category(for: .refinementSequencing),
            .refinementPriority
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.category(for: .refinementPriority),
            .refinementPriority
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.category(for: .refinementOrder),
            .refinementPriority
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.category(for: .refinedGeometryReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyDecision.category(for: .refinementConfidence),
            .confidence
        )
    }

    // MARK: - Region Model → Geometry Refinement Strategy transformation

    func testGeometryRefinementStrategistTransformsRegionModelIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity(
            "refinement-pass-geometry-refinement-strategy-1"
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, regionModel.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.constructionPassIdentity, regionModel.context.constructionPassIdentity)
        XCTAssertEqual(strategy.refinementPassIdentity, refinementPass)
        XCTAssertEqual(strategy.constructionConfidence, regionModel.constructionConfidence)
        XCTAssertEqual(strategy.constructionState, regionModel.constructionState)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .refinementPriority || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(decision.descriptor.hasPrefix("geometryRefinementStrategy."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(decisionCollection.decisions(in: .geometryForm).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .boundaryQuality).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .regionReadability).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .topologicalCurrency).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .identityContinuity).count, 0)
    }

    func testGeometryRefinementStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)
        let policy = GenerationEngine3GeometryRefinementStrategyPolicy(
            kinds: [.refinementSequencing, .refinementConfidence]
        )

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            policy: policy,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .refinementSequencing && $0 != .refinementConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.refinementSequencing, .refinementConfidence])
        )
    }

    func testGeometryRefinementStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.refinementSequencing))
        XCTAssertTrue(strategy.kinds.contains(.refinementPriority))
        XCTAssertTrue(strategy.kinds.contains(.refinementOrder))
        XCTAssertTrue(strategy.kinds.contains(.refinedGeometryReadiness))
        XCTAssertTrue(strategy.kinds.contains(.refinementConfidence))

        XCTAssertEqual(
            strategy.kinds.filter { $0 == .refinementSequencing }.count,
            regionModel.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .refinementOrder }.count,
            regionModel.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .refinementPriority }.count,
            regionModel.decisionCount
        )
        XCTAssertEqual(strategy.kinds.filter { $0 == .refinedGeometryReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .refinementConfidence }.count, 1)
    }

    func testGeometryRefinementStrategistRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeConstructionContext(for: run, constructionPassID: "construction-pass-empty")
        let emptyRegionModel = GenerationEngine3RegionModel(
            context: context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        var decisionCollection = makeRefinementCollection(
            for: emptyRegionModel,
            refinementPassID: "refinement-pass-empty"
        )

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: emptyRegionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Region Model")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testGeometryRefinementStrategistRejectsInsufficientConstructionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run, constructionConfidence: .weak)
        var decisionCollection = makeRefinementCollection(for: regionModel)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Region Construction Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testGeometryRefinementStrategistRejectsNonRefinementReadyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run, constructionState: .coherent)
        var decisionCollection = makeRefinementCollection(for: regionModel)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-refinement-ready Region Model")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testGeometryRefinementStrategistRejectsMismatchedRefinementPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(
            for: regionModel,
            refinementPassID: "refinement-pass-a"
        )

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched refinement pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Region Model lineage preservation

    func testGeometryRefinementDecisionsPreserveRegionModelLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let regionModel = try makeRegionModel(
            for: run,
            constructionPassID: "construction-pass-lineage"
        )
        var decisionCollection = makeRefinementCollection(
            for: regionModel,
            refinementPassID: "refinement-pass-lineage"
        )

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        let constructionIDs = Set(regionModel.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(item.context.preservesRegionModelLineage(of: constructionPass))
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            ))
            let sourceConstructionID = try XCTUnwrap(item.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(constructionIDs.contains(sourceConstructionID))
        }

        XCTAssertEqual(strategy.constructionPassIdentity, constructionPass)
        XCTAssertTrue(
            GenerationEngine3GeometryRefinementDecisionContext(
                constructionContext: regionModel.context,
                refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
            ).preservesRegionModelLineage(of: constructionPass)
        )
    }

    // MARK: - Deterministic ordering

    func testGeometryRefinementStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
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

        let firstKinds = Array(strategy.kinds.prefix(regionModel.groupCount))
        XCTAssertEqual(
            firstKinds,
            Array(
                repeating: GenerationEngine3GeometryRefinementStrategyKind.refinementSequencing,
                count: regionModel.groupCount
            )
        )
    }

    // MARK: - Diagnostics recording

    func testGeometryRefinementStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["geometryRefinementStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["constructionConfidence"],
            regionModel.constructionConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["constructionState"],
            regionModel.constructionState.rawValue
        )
    }

    func testGeometryRefinementStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeConstructionContext(for: run, constructionPassID: "construction-pass-empty")
        let emptyRegionModel = GenerationEngine3RegionModel(
            context: context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        var decisionCollection = makeRefinementCollection(
            for: emptyRegionModel,
            refinementPassID: "refinement-pass-empty"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: emptyRegionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Region Model")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testGeometryRefinementStrategyIsRepeatable() throws {
        var runA = makeRun(runID: "run-geometry-refinement-strategy-a")
        var diagnosticsA = makeCollector(for: runA)
        try admit(&runA, diagnostics: &diagnosticsA, reference: "fixture-geometry-refinement-strategy-repeat")
        let regionModelA = try makeRegionModel(
            for: runA,
            constructionPassID: "construction-pass-repeat"
        )
        var decisionsA = makeRefinementCollection(
            for: regionModelA,
            refinementPassID: "refinement-pass-repeat"
        )

        let resultA = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModelA,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-geometry-refinement-strategy-b")
        var diagnosticsB = makeCollector(for: runB)
        try admit(&runB, diagnostics: &diagnosticsB, reference: "fixture-geometry-refinement-strategy-repeat")
        let regionModelB = try makeRegionModel(
            for: runB,
            constructionPassID: "construction-pass-repeat"
        )
        var decisionsB = makeRefinementCollection(
            for: regionModelB,
            refinementPassID: "refinement-pass-repeat"
        )

        let resultB = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModelB,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .strategised(strategyA) = resultA,
            case let .strategised(strategyB) = resultB
        else {
            return XCTFail("Expected both Geometry Refinement Strategy passes to succeed")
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

    func testRefinementConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.refinementConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.refinementConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.refinementConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.refinementConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.refinementConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .strong,
                constructionState: .refinementReady
            ),
            "evaluationReady"
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .moderate,
                constructionState: .refinementReady
            ),
            "evaluationReady"
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .weak,
                constructionState: .refinementReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .ambiguous,
                constructionState: .refinementReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .strong,
                constructionState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyPolicy.readinessToken(
                for: .strong,
                constructionState: .incomplete
            ),
            "incomplete"
        )
    }

    // MARK: - Publication / ownership boundary

    func testGeometryRefinementStrategyDoesNotPublishBeyondDomain() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var decisionCollection = makeRefinementCollection(for: regionModel)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-geometry-refinement-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Geometry Refinement Strategy")
        }

        XCTAssertEqual(GenerationEngine3GeometryRefinementStrategy.owningDomain, .geometryRefinement)
        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
    }
}
