//
//  GenerationEngine3SecondaryRegionConstructionTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Region Construction.
//  No Region Model Assembly, Geometry, Paintability, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryRegionConstructionTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-secondary-region-construction",
        artworkID: String = "artwork-secondary-region-construction",
        configID: String = "config-secondary-region-construction"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-region-construction"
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
        reference: String = "fixture-secondary-region-construction-1"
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
                detail: "Test fixture admission failed for Secondary Region Construction."
            )
        }
    }

    private func makeAuthoringContext(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-secondary-region-construction-1"
    ) throws -> GenerationEngine3AuthoringDecisionContext {
        try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-secondary-region-construction-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeRepresentation(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-secondary-region-construction-1",
        authoringConfidence: GenerationEngine3AuthoringConfidence = .strong,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includePrimarySupport: Bool = true,
        includeSecondarySupport: Bool = true
    ) throws -> GenerationEngine3ArtworkRepresentation {
        let context = try makeAuthoringContext(for: run, authoringPassID: authoringPassID)
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)

        try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.strategy.0"),
            category: .executionPriority,
            confidence: .strong,
            descriptor: "authoringStrategy.executionPriority:preservation:planning.preservation:token-0",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                "planning.preservation.0"
            )
        )

        if includePrimarySupport {
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.structural.0"),
                category: .preservation,
                confidence: .moderate,
                descriptor: "structuralAuthoring.preservation:mass-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.preservation.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.structural.1"),
                category: .simplification,
                confidence: .moderate,
                descriptor: "structuralAuthoring.simplification:noise-b",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.simplification.0"
                )
            )
        }

        if includeSecondarySupport {
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
                category: .detail,
                confidence: .moderate,
                descriptor: "detailAuthoring.detail:essential-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.detail.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.1"),
                category: .regionDensity,
                confidence: .moderate,
                descriptor: "detailAuthoring.regionDensity:budget-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.regionDensity.0"
                )
            )
        }

        return try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: authoringConfidence,
            authoringState: authoringState
        )
    }

    private func makeConstructionCollection(
        for representation: GenerationEngine3ArtworkRepresentation,
        constructionPassID: String = "construction-pass-secondary-region-construction-1"
    ) -> GenerationEngine3RegionConstructionDecisionCollection {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: representation.context,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        return GenerationEngine3RegionConstructionDecisionCollection(context: context)
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        representation: GenerationEngine3ArtworkRepresentation? = nil,
        authoringPassID: String = "authoring-pass-secondary-region-construction-1",
        constructionPassID: String = "construction-pass-secondary-region-construction-1",
        reference: String = "fixture-secondary-region-construction-1"
    ) throws -> (
        representation: GenerationEngine3ArtworkRepresentation,
        strategy: GenerationEngine3ConstructionStrategy,
        primary: GenerationEngine3PrimaryRegionConstruction,
        collection: GenerationEngine3RegionConstructionDecisionCollection
    ) {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let resolvedRepresentation = try representation ?? makeRepresentation(
            for: run,
            authoringPassID: authoringPassID
        )
        var collection = makeConstructionCollection(
            for: resolvedRepresentation,
            constructionPassID: constructionPassID
        )
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity(constructionPassID)

        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: resolvedRepresentation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Test fixture Construction Strategy failed for Secondary Region Construction."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: strategy,
            representation: resolvedRepresentation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .constructed(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Test fixture Primary Region Construction failed for Secondary Region Construction."
            )
        }

        return (resolvedRepresentation, strategy, primary, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Secondary Region Construction Decision creation

    func testSecondaryRegionConstructionDecisionCreation() throws {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let sourceAuthoring = GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0")
        let sourceStrategy = GenerationEngine3RegionConstructionDecisionIdentifier(
            "constructionStrategy.constructionPriority.detail.0"
        )
        let sourcePrimary = GenerationEngine3RegionConstructionDecisionIdentifier(
            "primaryRegionConstruction.primaryRegionPriority.preservation.0"
        )
        let framework = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "secondaryRegionConstruction.secondaryRegionPriority.detail.0"
            ),
            category: .constructionPriority,
            confidence: .moderate,
            context: constructionContext,
            ordinal: 0,
            descriptor: "secondaryRegionConstruction.secondaryRegionPriority:detail:token",
            sourceAuthoringDecisionIdentifier: sourceAuthoring
        )

        let secondary = try GenerationEngine3SecondaryRegionConstructionDecision(
            kind: .secondaryRegionPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourcePrimaryDecisionIdentifier: sourcePrimary
        )

        XCTAssertEqual(secondary.kind, .secondaryRegionPriority)
        XCTAssertEqual(secondary.decision, framework)
        XCTAssertEqual(secondary.confidence, .moderate)
        XCTAssertEqual(secondary.context, constructionContext)
        XCTAssertEqual(secondary.sourceAuthoringDecisionIdentifier, sourceAuthoring)
        XCTAssertEqual(secondary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(secondary.sourcePrimaryDecisionIdentifier, sourcePrimary)
        XCTAssertEqual(
            GenerationEngine3SecondaryRegionConstructionDecision.owningDomain,
            .regionConstruction
        )
    }

    func testSecondaryRegionConstructionDecisionRejectsMismatchedCategory() {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let decision = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-wrong-category"),
            category: .paletteRealisation,
            confidence: .strong,
            context: constructionContext,
            ordinal: 0,
            descriptor: "not-secondary",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("authoring-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryRegionConstructionDecision(
                kind: .secondaryRegionCreation,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "strategy-1"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "primary-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSecondaryRegionConstructionDecisionRequiresRepresentationLineage() {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let decision = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-no-lineage"),
            category: .regionIdentity,
            confidence: .strong,
            context: constructionContext,
            ordinal: 0,
            descriptor: "secondaryRegionConstruction.secondaryRegionCreation:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryRegionConstructionDecision(
                kind: .secondaryRegionCreation,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "strategy-1"
                ),
                sourcePrimaryDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "primary-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testSecondaryRegionConstructionKindCatalogue() {
        let expected: [GenerationEngine3SecondaryRegionConstructionKind] = [
            .secondaryRegionCreation,
            .secondaryRegionOrdering,
            .secondaryRegionPriority,
            .secondaryRegionReadiness,
            .secondaryConstructionConfidence,
        ]
        XCTAssertEqual(GenerationEngine3SecondaryRegionConstructionKind.allCases, expected)
    }

    func testSecondaryAuthoringCategorySupport() {
        XCTAssertTrue(
            GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(.detail)
        )
        XCTAssertTrue(
            GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(.regionDensity)
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(.preservation)
        )
        XCTAssertFalse(
            GenerationEngine3SecondaryRegionConstructionDecision.isSecondaryAuthoringCategory(.simplification)
        )
    }

    // MARK: - Primary → Secondary Region Construction transformation

    func testSecondaryRegionConstructorTransformsPrimaryIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let collectionCountBefore = prepared.collection.count
        let primaryDecisionsBefore = prepared.primary.primaryDecisions.map(\.decision)
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        XCTAssertFalse(construction.isEmpty)
        XCTAssertEqual(prepared.collection.count, collectionCountBefore + construction.count)
        XCTAssertEqual(construction.sourceIdentity, prepared.representation.context.sourceIdentity)
        XCTAssertEqual(construction.runIdentity, run.runIdentity)
        XCTAssertEqual(
            construction.authoringPassIdentity,
            prepared.representation.context.authoringPassIdentity
        )
        XCTAssertEqual(
            construction.constructionPassIdentity,
            GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            )
        )
        XCTAssertEqual(construction.authoringConfidence, prepared.representation.authoringConfidence)
        XCTAssertEqual(construction.authoringState, prepared.representation.authoringState)

        for decision in construction.secondaryDecisions {
            XCTAssertNotEqual(decision.category, .paletteRealisation)
            XCTAssertNotEqual(decision.category, .boundaryParticipation)
            XCTAssertNotNil(decision.sourceAuthoringDecisionIdentifier)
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

        // Primary decisions remain unmodified.
        for decision in primaryDecisionsBefore {
            XCTAssertEqual(prepared.collection.decision(for: decision.identifier), decision)
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
    }

    func testSecondaryRegionConstructorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3SecondaryRegionConstructionPolicy(
            kinds: [.secondaryRegionCreation, .secondaryConstructionConfidence]
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            policy: policy,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        XCTAssertFalse(construction.kinds.contains(where: {
            $0 != .secondaryRegionCreation && $0 != .secondaryConstructionConfidence
        }))
        XCTAssertEqual(
            Set(construction.kinds),
            Set(construction.kinds).intersection([
                .secondaryRegionCreation,
                .secondaryConstructionConfidence,
            ])
        )
    }

    func testSecondaryRegionConstructorProducesSecondaryKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        XCTAssertTrue(construction.kinds.contains(.secondaryRegionCreation))
        XCTAssertTrue(construction.kinds.contains(.secondaryRegionOrdering))
        XCTAssertTrue(construction.kinds.contains(.secondaryRegionPriority))
        XCTAssertTrue(construction.kinds.contains(.secondaryRegionReadiness))
        XCTAssertTrue(construction.kinds.contains(.secondaryConstructionConfidence))

        for decision in construction.secondaryDecisions {
            XCTAssertTrue(
                decision.category == .regionIdentity
                    || decision.category == .constructionPriority
                    || decision.category == .confidence
            )
        }
    }

    func testSecondaryRegionConstructorRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)

        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Construction Strategy fixture")
        }

        let emptyPrimary = GenerationEngine3PrimaryRegionConstruction(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: emptyPrimary,
            strategy: strategy,
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testSecondaryRegionConstructorRejectsRepresentationWithoutSecondarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(
            for: run,
            includePrimarySupport: true,
            includeSecondarySupport: false
        )

        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            representation: representation
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Artwork Representation lacks secondary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(
            prepared.collection.count,
            prepared.strategy.count + prepared.primary.count
        )
    }

    func testSecondaryRegionConstructorRejectsMismatchedConstructionPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            constructionPassID: "construction-pass-a"
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-b"),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched construction pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(
            prepared.collection.count,
            prepared.strategy.count + prepared.primary.count
        )
    }

    // MARK: - Artwork Representation lineage preservation

    func testSecondaryDecisionsPreserveArtworkRepresentationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-secondary-region-construction-lineage")
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let representation = try makeRepresentation(
            for: run,
            authoringPassID: "authoring-pass-lineage"
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            representation: representation,
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            reference: "fixture-secondary-region-construction-lineage"
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-lineage"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        let authoringIDs = Set(prepared.representation.orderedDecisions.map(\.identifier))
        for item in construction.secondaryDecisions {
            XCTAssertTrue(item.context.preservesArtworkRepresentationLineage(of: authoringPass))
            let sourceAuthoringID = try XCTUnwrap(item.sourceAuthoringDecisionIdentifier)
            XCTAssertTrue(authoringIDs.contains(sourceAuthoringID))
        }

        XCTAssertEqual(construction.authoringPassIdentity, authoringPass)
    }

    // MARK: - Construction Strategy lineage preservation

    func testSecondaryDecisionsPreserveConstructionStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in construction.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
        }

        for strategyDecision in prepared.strategy.strategyDecisions {
            XCTAssertTrue(prepared.collection.contains(identifier: strategyDecision.identifier))
        }
    }

    // MARK: - Primary Region Construction lineage preservation

    func testSecondaryDecisionsPreservePrimaryRegionConstructionLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let primaryDecisionsBefore = Dictionary(
            uniqueKeysWithValues: prepared.primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        for item in construction.secondaryDecisions {
            XCTAssertTrue(primaryIDs.contains(item.sourcePrimaryDecisionIdentifier))
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3RegionConstructionPassIdentity(
                        "construction-pass-secondary-region-construction-1"
                    )
                )
            )
        }

        for (identifier, decisionBefore) in primaryDecisionsBefore {
            XCTAssertEqual(prepared.collection.decision(for: identifier), decisionBefore)
        }
    }

    // MARK: - Deterministic ordering

    func testSecondaryRegionConstructionDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let collectionCountBefore = prepared.collection.count

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        XCTAssertEqual(
            construction.secondaryDecisions.map(\.ordinal),
            Array(
                UInt64(collectionCountBefore)..<UInt64(collectionCountBefore + construction.count)
            )
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(
            construction.kinds.first,
            GenerationEngine3SecondaryRegionConstructionKind.secondaryRegionCreation
        )
    }

    // MARK: - Diagnostics recording

    func testSecondaryRegionConstructorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: prepared.primary,
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Secondary Region Construction")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["secondaryRegionConstructionDecisionCount"],
            String(construction.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            construction.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["primaryRegionConstructionDecisionCount"],
            String(prepared.primary.count)
        )
        XCTAssertEqual(
            last.metadata.entries["constructionStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
    }

    func testSecondaryRegionConstructorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)

        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Construction Strategy fixture")
        }

        let emptyPrimary = GenerationEngine3PrimaryRegionConstruction(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            primaryDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: emptyPrimary,
            strategy: strategy,
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-secondary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testSecondaryRegionConstructionIsRepeatable() throws {
        var runA = makeRun(runID: "run-secondary-region-construction-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-secondary-region-construction-repeat"
        )

        let resultA = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: preparedA.primary,
            strategy: preparedA.strategy,
            representation: preparedA.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-repeat"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-secondary-region-construction-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-secondary-region-construction-repeat"
        )

        let resultB = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: preparedB.primary,
            strategy: preparedB.strategy,
            representation: preparedB.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-repeat"
            ),
            into: &runB,
            decisionCollection: &preparedB.collection,
            diagnostics: &diagnosticsB
        )

        guard
            case let .constructed(constructionA) = resultA,
            case let .constructed(constructionB) = resultB
        else {
            return XCTFail("Expected both Secondary Region Construction passes to succeed")
        }

        XCTAssertEqual(constructionA.count, constructionB.count)
        XCTAssertEqual(constructionA.kinds, constructionB.kinds)
        XCTAssertEqual(
            constructionA.secondaryDecisions.map(\.descriptor),
            constructionB.secondaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            constructionA.secondaryDecisions.map(\.confidence),
            constructionB.secondaryDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(constructionA.secondaryDecisions.map(\.descriptor)),
            constructionA.secondaryDecisions.map(\.descriptor)
        )
    }
}
