//
//  GenerationEngine3PrimaryGeometryRefinementTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Geometry Refinement.
//  No Secondary Geometry Refinement, Refined Geometry Assembly, Paintability,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryGeometryRefinementTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-primary-geometry-refinement",
        artworkID: String = "artwork-primary-geometry-refinement",
        configID: String = "config-primary-geometry-refinement"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-geometry-refinement"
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
        reference: String = "fixture-primary-geometry-refinement-1"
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
                detail: "Test fixture admission failed for Primary Geometry Refinement."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-primary-geometry-refinement-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-primary-geometry-refinement-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRegionModel(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-primary-geometry-refinement-1",
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .strong,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        includePrimarySupport: Bool = true,
        includeSecondary: Bool = true
    ) throws -> GenerationEngine3RegionModel {
        let context = try makeConstructionContext(for: run, constructionPassID: constructionPassID)
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)

        try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.strategy.0"),
            category: .constructionPriority,
            confidence: .strong,
            descriptor: "constructionStrategy.constructionPriority:regionIdentity:token-0",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.strategy.0"
            )
        )

        if includePrimarySupport {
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
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.primary.1"),
                category: .regionIdentity,
                confidence: .moderate,
                descriptor: "primaryRegionConstruction.regionIdentity:mass-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.structural.1"
                )
            )
        }

        if includeSecondary {
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.secondary.0"),
                category: .structuralRelationship,
                confidence: .moderate,
                descriptor: "secondaryRegionConstruction.structuralRelationship:adjacency-a-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.detail.0"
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
        refinementPassID: String = "refinement-pass-primary-geometry-refinement-1"
    ) -> GenerationEngine3GeometryRefinementDecisionCollection {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: regionModel.context,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        return GenerationEngine3GeometryRefinementDecisionCollection(context: context)
    }

    private func prepareStrategy(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        regionModel: GenerationEngine3RegionModel? = nil,
        constructionPassID: String = "construction-pass-primary-geometry-refinement-1",
        refinementPassID: String = "refinement-pass-primary-geometry-refinement-1",
        reference: String = "fixture-primary-geometry-refinement-1"
    ) throws -> (
        regionModel: GenerationEngine3RegionModel,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        collection: GenerationEngine3GeometryRefinementDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedRegionModel = try regionModel ?? makeRegionModel(
            for: run,
            constructionPassID: constructionPassID
        )
        var collection = makeRefinementCollection(
            for: resolvedRegionModel,
            refinementPassID: refinementPassID
        )
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: resolvedRegionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Test fixture Geometry Refinement Strategy failed for Primary Geometry Refinement."
            )
        }

        return (resolvedRegionModel, strategy, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Primary Geometry Refinement Decision creation

    func testPrimaryGeometryRefinementDecisionCreation() throws {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let sourceConstruction = GenerationEngine3RegionConstructionDecisionIdentifier(
            "construction.primary.0"
        )
        let sourceStrategy = GenerationEngine3GeometryRefinementDecisionIdentifier(
            "geometryRefinementStrategy.refinementPriority.regionIdentity.0"
        )
        let framework = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "primaryGeometryRefinement.primaryGeometryPriority.regionIdentity.0"
            ),
            category: .refinementPriority,
            confidence: .moderate,
            context: refinementContext,
            ordinal: 0,
            descriptor: "primaryGeometryRefinement.primaryGeometryPriority:regionIdentity:token",
            sourceRegionConstructionDecisionIdentifier: sourceConstruction
        )

        let primary = try GenerationEngine3PrimaryGeometryRefinementDecision(
            kind: .primaryGeometryPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(primary.kind, .primaryGeometryPriority)
        XCTAssertEqual(primary.decision, framework)
        XCTAssertEqual(primary.confidence, .moderate)
        XCTAssertEqual(primary.context, refinementContext)
        XCTAssertEqual(primary.sourceRegionConstructionDecisionIdentifier, sourceConstruction)
        XCTAssertEqual(primary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(
            GenerationEngine3PrimaryGeometryRefinementDecision.owningDomain,
            .geometryRefinement
        )
    }

    func testPrimaryGeometryRefinementDecisionRejectsMismatchedCategory() {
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
            category: .boundaryQuality,
            confidence: .strong,
            context: refinementContext,
            ordinal: 0,
            descriptor: "not-primary",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryGeometryRefinementDecision(
                kind: .primaryGeometryForm,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryGeometryRefinementDecisionRequiresRegionModelLineage() {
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
            category: .geometryForm,
            confidence: .strong,
            context: refinementContext,
            ordinal: 0,
            descriptor: "primaryGeometryRefinement.primaryGeometryForm:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryGeometryRefinementDecision(
                kind: .primaryGeometryForm,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryGeometryRefinementKindCatalogue() {
        let expected: [GenerationEngine3PrimaryGeometryRefinementKind] = [
            .primaryGeometryForm,
            .primaryGeometryOrdering,
            .primaryGeometryPriority,
            .primaryGeometryReadiness,
            .primaryRefinementConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryGeometryRefinementKind.allCases, expected)
    }

    func testPrimaryConstructionCategorySupport() {
        XCTAssertTrue(
            GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(.regionIdentity)
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                .structuralRelationship
            )
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                .boundaryParticipation
            )
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryGeometryRefinementDecision.isPrimaryConstructionCategory(
                .paletteRealisation
            )
        )
    }

    // MARK: - Geometry Refinement Strategy → Primary Geometry Refinement transformation

    func testPrimaryGeometryRefinerTransformsStrategyIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCountBefore = prepared.collection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertFalse(refinement.isEmpty)
        XCTAssertEqual(prepared.collection.count, strategyCountBefore + refinement.count)
        XCTAssertEqual(refinement.sourceIdentity, prepared.regionModel.context.sourceIdentity)
        XCTAssertEqual(refinement.runIdentity, run.runIdentity)
        XCTAssertEqual(
            refinement.constructionPassIdentity,
            prepared.regionModel.context.constructionPassIdentity
        )
        XCTAssertEqual(
            refinement.refinementPassIdentity,
            GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            )
        )
        XCTAssertEqual(refinement.constructionConfidence, prepared.regionModel.constructionConfidence)
        XCTAssertEqual(refinement.constructionState, prepared.regionModel.constructionState)

        for decision in refinement.primaryDecisions {
            XCTAssertNotEqual(decision.category, .boundaryQuality)
            XCTAssertNotEqual(decision.category, .topologicalCurrency)
            XCTAssertNotEqual(decision.category, .regionReadability)
            XCTAssertNotNil(decision.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryGeometryRefinement."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(prepared.collection.decisions(in: .boundaryQuality).count, 0)
        XCTAssertEqual(prepared.collection.decisions(in: .topologicalCurrency).count, 0)
        XCTAssertEqual(prepared.collection.decisions(in: .regionReadability).count, 0)
        XCTAssertEqual(prepared.collection.decisions(in: .identityContinuity).count, 0)
    }

    func testPrimaryGeometryRefinerRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryGeometryRefinementPolicy(
            kinds: [.primaryGeometryForm, .primaryRefinementConfidence]
        )

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            policy: policy,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertFalse(refinement.kinds.contains(where: {
            $0 != .primaryGeometryForm && $0 != .primaryRefinementConfidence
        }))
        XCTAssertEqual(
            Set(refinement.kinds),
            Set(refinement.kinds).intersection([.primaryGeometryForm, .primaryRefinementConfidence])
        )
    }

    func testPrimaryGeometryRefinerProducesPrimaryKindsWithoutSecondaryCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertTrue(refinement.kinds.contains(.primaryGeometryForm))
        XCTAssertTrue(refinement.kinds.contains(.primaryGeometryOrdering))
        XCTAssertTrue(refinement.kinds.contains(.primaryGeometryPriority))
        XCTAssertTrue(refinement.kinds.contains(.primaryGeometryReadiness))
        XCTAssertTrue(refinement.kinds.contains(.primaryRefinementConfidence))

        for decision in refinement.primaryDecisions {
            XCTAssertTrue(
                decision.category == .geometryForm
                    || decision.category == .refinementPriority
                    || decision.category == .confidence
            )
        }
    }

    func testPrimaryGeometryRefinerRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)

        let emptyStrategy = GenerationEngine3GeometryRefinementStrategy(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: emptyStrategy,
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryGeometryRefinerRejectsRegionModelWithoutPrimarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(
            for: run,
            includePrimarySupport: false,
            includeSecondary: true
        )

        var collection = makeRefinementCollection(for: regionModel)
        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Geometry Refinement Strategy for non-primary Region Model fixture")
        }

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Region Model lacks primary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testPrimaryGeometryRefinerRejectsMismatchedRefinementPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            refinementPassID: "refinement-pass-a"
        )

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-b"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched refinement pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count)
    }

    // MARK: - Region Model lineage preservation

    func testPrimaryDecisionsPreserveRegionModelLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-primary-geometry-refinement-lineage")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let regionModel = try makeRegionModel(
            for: run,
            constructionPassID: "construction-pass-lineage"
        )
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            regionModel: regionModel,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            reference: "fixture-primary-geometry-refinement-lineage"
        )

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-lineage"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        let constructionIDs = Set(prepared.regionModel.orderedDecisions.map(\.identifier))
        for item in refinement.primaryDecisions {
            XCTAssertTrue(item.context.preservesRegionModelLineage(of: constructionPass))
            let sourceConstructionID = try XCTUnwrap(item.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(constructionIDs.contains(sourceConstructionID))
        }

        XCTAssertEqual(refinement.constructionPassIdentity, constructionPass)
    }

    // MARK: - Geometry Refinement Strategy lineage preservation

    func testPrimaryDecisionsPreserveGeometryRefinementStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in refinement.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
        }

        let collectionIDs = Set(prepared.collection.ordered.map(\.identifier))
        XCTAssertTrue(strategyIDs.isSubset(of: collectionIDs))
    }

    // MARK: - Deterministic ordering

    func testPrimaryGeometryRefinementDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCount = prepared.strategy.count

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertEqual(
            refinement.primaryDecisions.map(\.ordinal),
            Array(UInt64(strategyCount)..<UInt64(strategyCount + refinement.count))
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(refinement.kinds.first, .primaryGeometryForm)
    }

    // MARK: - Diagnostics recording

    func testPrimaryGeometryRefinerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["primaryGeometryRefinementDecisionCount"],
            String(refinement.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            refinement.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["geometryRefinementStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["constructionConfidence"],
            prepared.regionModel.constructionConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["constructionState"],
            prepared.regionModel.constructionState.rawValue
        )
    }

    func testPrimaryGeometryRefinerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        let emptyStrategy = GenerationEngine3GeometryRefinementStrategy(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            strategyDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: emptyStrategy,
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testPrimaryGeometryRefinementIsRepeatable() throws {
        var runA = makeRun(runID: "run-primary-geometry-refinement-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try prepareStrategy(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-primary-geometry-refinement-repeat"
        )

        let resultA = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: preparedA.strategy,
            regionModel: preparedA.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-primary-geometry-refinement-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try prepareStrategy(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-primary-geometry-refinement-repeat"
        )

        let resultB = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: preparedB.strategy,
            regionModel: preparedB.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .refined(refinementA) = resultA,
            case let .refined(refinementB) = resultB
        else {
            return XCTFail("Expected both Primary Geometry Refinement passes to succeed")
        }

        XCTAssertEqual(refinementA.count, refinementB.count)
        XCTAssertEqual(refinementA.kinds, refinementB.kinds)
        XCTAssertEqual(
            refinementA.primaryDecisions.map(\.descriptor),
            refinementB.primaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            refinementA.primaryDecisions.map(\.confidence),
            refinementB.primaryDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(refinementA.primaryDecisions.map(\.descriptor)),
            refinementA.primaryDecisions.map(\.descriptor)
        )
    }

    // MARK: - Ownership / publication boundary

    func testPrimaryGeometryRefinementDoesNotCompleteOrPublish() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-primary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(refinement) = result else {
            return XCTFail("Expected successful Primary Geometry Refinement")
        }

        XCTAssertEqual(GenerationEngine3PrimaryGeometryRefinement.owningDomain, .geometryRefinement)
        XCTAssertFalse(refinement.isEmpty)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
    }
}
