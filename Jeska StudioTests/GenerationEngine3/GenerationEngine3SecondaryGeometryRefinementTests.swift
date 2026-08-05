//
//  GenerationEngine3SecondaryGeometryRefinementTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Geometry Refinement.
//  No Refined Geometry Assembly, Paintability Evaluation, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryGeometryRefinementTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-secondary-geometry-refinement",
        artworkID: String = "artwork-secondary-geometry-refinement",
        configID: String = "config-secondary-geometry-refinement"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-geometry-refinement"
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
        reference: String = "fixture-secondary-geometry-refinement-1"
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
                detail: "Test fixture admission failed for Secondary Geometry Refinement."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-secondary-geometry-refinement-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-secondary-geometry-refinement-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRegionModel(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-secondary-geometry-refinement-1",
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .strong,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        includePrimarySupport: Bool = true,
        includeSecondarySupport: Bool = true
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

        if includeSecondarySupport {
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.secondary.0"),
                category: .structuralRelationship,
                confidence: .moderate,
                descriptor: "secondaryRegionConstruction.structuralRelationship:adjacency-a-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.detail.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.secondary.1"),
                category: .boundaryParticipation,
                confidence: .moderate,
                descriptor: "secondaryRegionConstruction.boundaryParticipation:edge-a-b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.density.0"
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
        refinementPassID: String = "refinement-pass-secondary-geometry-refinement-1"
    ) -> GenerationEngine3GeometryRefinementDecisionCollection {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: regionModel.context,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        return GenerationEngine3GeometryRefinementDecisionCollection(context: context)
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        regionModel: GenerationEngine3RegionModel? = nil,
        constructionPassID: String = "construction-pass-secondary-geometry-refinement-1",
        refinementPassID: String = "refinement-pass-secondary-geometry-refinement-1",
        reference: String = "fixture-secondary-geometry-refinement-1"
    ) throws -> (
        regionModel: GenerationEngine3RegionModel,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        primary: GenerationEngine3PrimaryGeometryRefinement,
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

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: resolvedRegionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Test fixture Geometry Refinement Strategy failed for Secondary Geometry Refinement."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: resolvedRegionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Test fixture Primary Geometry Refinement failed for Secondary Geometry Refinement."
            )
        }

        return (resolvedRegionModel, strategy, primary, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Secondary Geometry Refinement Decision creation

    func testSecondaryGeometryRefinementDecisionCreation() throws {
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let sourceConstruction = GenerationEngine3RegionConstructionDecisionIdentifier(
            "construction.secondary.0"
        )
        let sourceStrategy = GenerationEngine3GeometryRefinementDecisionIdentifier(
            "geometryRefinementStrategy.refinementPriority.structuralRelationship.0"
        )
        let sourcePrimary = GenerationEngine3GeometryRefinementDecisionIdentifier(
            "primaryGeometryRefinement.primaryGeometryPriority.regionIdentity.0"
        )
        let framework = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "secondaryGeometryRefinement.secondaryGeometryPriority.structuralRelationship.0"
            ),
            category: .refinementPriority,
            confidence: .moderate,
            context: refinementContext,
            ordinal: 0,
            descriptor: "secondaryGeometryRefinement.secondaryGeometryPriority:structuralRelationship:token",
            sourceRegionConstructionDecisionIdentifier: sourceConstruction
        )

        let secondary = try GenerationEngine3SecondaryGeometryRefinementDecision(
            kind: .secondaryGeometryPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourcePrimaryDecisionIdentifier: sourcePrimary
        )

        XCTAssertEqual(secondary.kind, .secondaryGeometryPriority)
        XCTAssertEqual(secondary.decision, framework)
        XCTAssertEqual(secondary.confidence, .moderate)
        XCTAssertEqual(secondary.context, refinementContext)
        XCTAssertEqual(secondary.sourceRegionConstructionDecisionIdentifier, sourceConstruction)
        XCTAssertEqual(secondary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(secondary.sourcePrimaryDecisionIdentifier, sourcePrimary)
        XCTAssertEqual(
            GenerationEngine3SecondaryGeometryRefinementDecision.owningDomain,
            .geometryRefinement
        )
    }

    func testSecondaryGeometryRefinementDecisionRejectsMismatchedCategory() {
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
            descriptor: "not-secondary",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryGeometryRefinementDecision(
                kind: .secondaryBoundaryQuality,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "strategy-1"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "primary-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSecondaryGeometryRefinementDecisionRequiresRegionModelLineage() {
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
            category: .boundaryQuality,
            confidence: .strong,
            context: refinementContext,
            ordinal: 0,
            descriptor: "secondaryGeometryRefinement.secondaryBoundaryQuality:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryGeometryRefinementDecision(
                kind: .secondaryBoundaryQuality,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "strategy-1"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "primary-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSecondaryGeometryRefinementKindCatalogue() {
        let expected: [GenerationEngine3SecondaryGeometryRefinementKind] = [
            .secondaryBoundaryQuality,
            .secondaryGeometryOrdering,
            .secondaryGeometryPriority,
            .secondaryGeometryReadiness,
            .secondaryRefinementConfidence,
        ]
        XCTAssertEqual(GenerationEngine3SecondaryGeometryRefinementKind.allCases, expected)
    }

    func testSecondaryConstructionCategorySupport() {
        XCTAssertTrue(
            GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                .structuralRelationship
            )
        )
        XCTAssertTrue(
            GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                .boundaryParticipation
            )
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                .regionIdentity
            )
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryGeometryRefinementDecision.isSecondaryConstructionCategory(
                .paletteRealisation
            )
        )
    }

    // MARK: - Primary → Secondary Geometry Refinement transformation

    func testSecondaryGeometryRefinerTransformsPrimaryIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let collectionCountBefore = prepared.collection.count
        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: prepared.primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(prepared.collection.count, collectionCountBefore + secondary.count)
        XCTAssertEqual(secondary.sourceIdentity, prepared.regionModel.context.sourceIdentity)
        XCTAssertEqual(secondary.runIdentity, run.runIdentity)
        XCTAssertEqual(
            secondary.constructionPassIdentity,
            prepared.regionModel.context.constructionPassIdentity
        )
        XCTAssertEqual(
            secondary.refinementPassIdentity,
            GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            )
        )
        XCTAssertEqual(secondary.constructionConfidence, prepared.regionModel.constructionConfidence)
        XCTAssertEqual(secondary.constructionState, prepared.regionModel.constructionState)

        for decision in secondary.secondaryDecisions {
            XCTAssertNotEqual(decision.category, .geometryForm)
            XCTAssertNotNil(decision.sourceRegionConstructionDecisionIdentifier)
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
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryGeometryRefinement."))
        }

        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(prepared.collection.decision(for: identifier), bodyBefore)
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(prepared.collection.decisions(in: .geometryForm).count, prepared.primary.primaryDecisions.filter { $0.category == .geometryForm }.count)
    }

    func testSecondaryGeometryRefinerRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3SecondaryGeometryRefinementPolicy(
            kinds: [.secondaryBoundaryQuality, .secondaryRefinementConfidence]
        )

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            policy: policy,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertFalse(secondary.kinds.contains(where: {
            $0 != .secondaryBoundaryQuality && $0 != .secondaryRefinementConfidence
        }))
        XCTAssertEqual(
            Set(secondary.kinds),
            Set(secondary.kinds).intersection([.secondaryBoundaryQuality, .secondaryRefinementConfidence])
        )
    }

    func testSecondaryGeometryRefinerProducesSecondaryKindsWithoutPrimaryCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertTrue(secondary.kinds.contains(.secondaryBoundaryQuality))
        XCTAssertTrue(secondary.kinds.contains(.secondaryGeometryOrdering))
        XCTAssertTrue(secondary.kinds.contains(.secondaryGeometryPriority))
        XCTAssertTrue(secondary.kinds.contains(.secondaryGeometryReadiness))
        XCTAssertTrue(secondary.kinds.contains(.secondaryRefinementConfidence))

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(
                decision.category == .boundaryQuality
                    || decision.category == .refinementPriority
                    || decision.category == .confidence
            )
            XCTAssertNotEqual(decision.category, .geometryForm)
        }
    }

    func testSecondaryGeometryRefinerRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Geometry Refinement Strategy for empty-primary fixture")
        }

        let emptyPrimary = GenerationEngine3PrimaryGeometryRefinement(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: emptyPrimary,
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testSecondaryGeometryRefinerRejectsRegionModelWithoutSecondarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(
            for: run,
            includePrimarySupport: true,
            includeSecondarySupport: false
        )

        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            regionModel: regionModel
        )

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Region Model lacks secondary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count + prepared.primary.count)
    }

    func testSecondaryGeometryRefinerRejectsMismatchedRefinementPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            refinementPassID: "refinement-pass-a"
        )

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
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
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count + prepared.primary.count)
    }

    // MARK: - Lineage preservation

    func testSecondaryDecisionsPreserveRegionModelLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-secondary-geometry-refinement-lineage")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let regionModel = try makeRegionModel(
            for: run,
            constructionPassID: "construction-pass-lineage"
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            regionModel: regionModel,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            reference: "fixture-secondary-geometry-refinement-lineage"
        )

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-lineage"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        let constructionIDs = Set(prepared.regionModel.orderedDecisions.map(\.identifier))
        for item in secondary.secondaryDecisions {
            XCTAssertTrue(item.context.preservesRegionModelLineage(of: constructionPass))
            let sourceConstructionID = try XCTUnwrap(item.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(constructionIDs.contains(sourceConstructionID))
        }

        XCTAssertEqual(secondary.constructionPassIdentity, constructionPass)
    }

    func testSecondaryDecisionsPreserveStrategyAndPrimaryLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        for item in secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(item.sourcePrimaryDecisionIdentifier))
        }

        let collectionIDs = Set(prepared.collection.ordered.map(\.identifier))
        XCTAssertTrue(strategyIDs.isSubset(of: collectionIDs))
        XCTAssertTrue(primaryIDs.isSubset(of: collectionIDs))
    }

    // MARK: - Deterministic ordering

    func testSecondaryGeometryRefinementDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let priorCount = prepared.collection.count

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertEqual(
            secondary.secondaryDecisions.map(\.ordinal),
            Array(UInt64(priorCount)..<UInt64(priorCount + secondary.count))
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(secondary.kinds.first, .secondaryBoundaryQuality)
    }

    // MARK: - Diagnostics recording

    func testSecondaryGeometryRefinerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["secondaryGeometryRefinementDecisionCount"],
            String(secondary.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            secondary.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["primaryGeometryRefinementDecisionCount"],
            String(prepared.primary.count)
        )
        XCTAssertEqual(
            last.metadata.entries["geometryRefinementStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
    }

    func testSecondaryGeometryRefinerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(
            for: run,
            includePrimarySupport: true,
            includeSecondarySupport: false
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            regionModel: regionModel
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection without secondary support")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testSecondaryGeometryRefinementIsRepeatable() throws {
        var runA = makeRun(runID: "run-secondary-geometry-refinement-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-secondary-geometry-refinement-repeat"
        )

        let resultA = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: preparedA.primary,
            strategy: preparedA.strategy,
            regionModel: preparedA.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-secondary-geometry-refinement-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-secondary-geometry-refinement-repeat"
        )

        let resultB = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: preparedB.primary,
            strategy: preparedB.strategy,
            regionModel: preparedB.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .refined(secondaryA) = resultA,
            case let .refined(secondaryB) = resultB
        else {
            return XCTFail("Expected both Secondary Geometry Refinement passes to succeed")
        }

        XCTAssertEqual(secondaryA.count, secondaryB.count)
        XCTAssertEqual(secondaryA.kinds, secondaryB.kinds)
        XCTAssertEqual(
            secondaryA.secondaryDecisions.map(\.descriptor),
            secondaryB.secondaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            secondaryA.secondaryDecisions.map(\.confidence),
            secondaryB.secondaryDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(secondaryA.secondaryDecisions.map(\.descriptor)),
            secondaryA.secondaryDecisions.map(\.descriptor)
        )
    }

    // MARK: - Ownership / publication boundary

    func testSecondaryGeometryRefinementDoesNotAssembleOrPublish() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: prepared.primary,
            strategy: prepared.strategy,
            regionModel: prepared.regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-secondary-geometry-refinement-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .refined(secondary) = result else {
            return XCTFail("Expected successful Secondary Geometry Refinement")
        }

        XCTAssertEqual(GenerationEngine3SecondaryGeometryRefinement.owningDomain, .geometryRefinement)
        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertNotEqual(run.lifecycleStage, .refined)
        XCTAssertNotEqual(run.lifecycleStage, .published)
    }
}
