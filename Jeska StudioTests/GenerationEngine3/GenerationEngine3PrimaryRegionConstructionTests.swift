//
//  GenerationEngine3PrimaryRegionConstructionTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Region Construction.
//  No Secondary Region Construction, Region Model Assembly, Geometry,
//  Paintability, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryRegionConstructionTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-primary-region-construction",
        artworkID: String = "artwork-primary-region-construction",
        configID: String = "config-primary-region-construction"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-region-construction"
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
        reference: String = "fixture-primary-region-construction-1"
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
                detail: "Test fixture admission failed for Primary Region Construction."
            )
        }
    }

    private func makeAuthoringContext(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-primary-region-construction-1"
    ) throws -> GenerationEngine3AuthoringDecisionContext {
        try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-primary-region-construction-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeRepresentation(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-primary-region-construction-1",
        authoringConfidence: GenerationEngine3AuthoringConfidence = .strong,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includePrimarySupport: Bool = true,
        includeDetail: Bool = true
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

        if includeDetail {
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
                category: .detail,
                confidence: .moderate,
                descriptor: "detailAuthoring.detail:essential-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.detail.0"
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
        constructionPassID: String = "construction-pass-primary-region-construction-1"
    ) -> GenerationEngine3RegionConstructionDecisionCollection {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: representation.context,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        return GenerationEngine3RegionConstructionDecisionCollection(context: context)
    }

    private func prepareStrategy(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        representation: GenerationEngine3ArtworkRepresentation? = nil,
        authoringPassID: String = "authoring-pass-primary-region-construction-1",
        constructionPassID: String = "construction-pass-primary-region-construction-1",
        reference: String = "fixture-primary-region-construction-1"
    ) throws -> (
        representation: GenerationEngine3ArtworkRepresentation,
        strategy: GenerationEngine3ConstructionStrategy,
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

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: resolvedRepresentation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Test fixture Construction Strategy failed for Primary Region Construction."
            )
        }

        return (resolvedRepresentation, strategy, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Primary Region Construction Decision creation

    func testPrimaryRegionConstructionDecisionCreation() throws {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let sourceAuthoring = GenerationEngine3AuthoringDecisionIdentifier("authoring.structural.0")
        let sourceStrategy = GenerationEngine3RegionConstructionDecisionIdentifier(
            "constructionStrategy.constructionPriority.preservation.0"
        )
        let framework = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "primaryRegionConstruction.primaryRegionPriority.preservation.0"
            ),
            category: .constructionPriority,
            confidence: .moderate,
            context: constructionContext,
            ordinal: 0,
            descriptor: "primaryRegionConstruction.primaryRegionPriority:preservation:token",
            sourceAuthoringDecisionIdentifier: sourceAuthoring
        )

        let primary = try GenerationEngine3PrimaryRegionConstructionDecision(
            kind: .primaryRegionPriority,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(primary.kind, .primaryRegionPriority)
        XCTAssertEqual(primary.decision, framework)
        XCTAssertEqual(primary.confidence, .moderate)
        XCTAssertEqual(primary.context, constructionContext)
        XCTAssertEqual(primary.sourceAuthoringDecisionIdentifier, sourceAuthoring)
        XCTAssertEqual(primary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(
            GenerationEngine3PrimaryRegionConstructionDecision.owningDomain,
            .regionConstruction
        )
    }

    func testPrimaryRegionConstructionDecisionRejectsMismatchedCategory() {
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
            descriptor: "not-primary",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("authoring-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryRegionConstructionDecision(
                kind: .primaryRegionCreation,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryRegionConstructionDecisionRequiresRepresentationLineage() {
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
            descriptor: "primaryRegionConstruction.primaryRegionCreation:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryRegionConstructionDecision(
                kind: .primaryRegionCreation,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryRegionConstructionKindCatalogue() {
        let expected: [GenerationEngine3PrimaryRegionConstructionKind] = [
            .primaryRegionCreation,
            .primaryRegionOrdering,
            .primaryRegionPriority,
            .primaryRegionReadiness,
            .primaryConstructionConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryRegionConstructionKind.allCases, expected)
    }

    func testPrimaryAuthoringCategorySupport() {
        XCTAssertTrue(
            GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(.preservation)
        )
        XCTAssertTrue(
            GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(.simplification)
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(.detail)
        )
        XCTAssertFalse(
            GenerationEngine3PrimaryRegionConstructionDecision.isPrimaryAuthoringCategory(.regionDensity)
        )
    }

    // MARK: - Construction Strategy → Primary Region Construction transformation

    func testPrimaryRegionConstructorTransformsStrategyIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCountBefore = prepared.collection.count
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        XCTAssertFalse(construction.isEmpty)
        XCTAssertEqual(prepared.collection.count, strategyCountBefore + construction.count)
        XCTAssertEqual(construction.sourceIdentity, prepared.representation.context.sourceIdentity)
        XCTAssertEqual(construction.runIdentity, run.runIdentity)
        XCTAssertEqual(
            construction.authoringPassIdentity,
            prepared.representation.context.authoringPassIdentity
        )
        XCTAssertEqual(
            construction.constructionPassIdentity,
            GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            )
        )
        XCTAssertEqual(construction.authoringConfidence, prepared.representation.authoringConfidence)
        XCTAssertEqual(construction.authoringState, prepared.representation.authoringState)

        for decision in construction.primaryDecisions {
            XCTAssertNotEqual(decision.category, .paletteRealisation)
            XCTAssertNotEqual(decision.category, .boundaryParticipation)
            XCTAssertNotNil(decision.sourceAuthoringDecisionIdentifier)
            XCTAssertTrue(
                prepared.strategy.strategyDecisions.contains {
                    $0.identifier == decision.sourceStrategyDecisionIdentifier
                }
            )
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(prepared.collection.decisions(in: .paletteRealisation).count, 0)
        XCTAssertEqual(prepared.collection.decisions(in: .boundaryParticipation).count, 0)
    }

    func testPrimaryRegionConstructorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryRegionConstructionPolicy(
            kinds: [.primaryRegionCreation, .primaryConstructionConfidence]
        )

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            policy: policy,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        XCTAssertFalse(construction.kinds.contains(where: {
            $0 != .primaryRegionCreation && $0 != .primaryConstructionConfidence
        }))
        XCTAssertEqual(
            Set(construction.kinds),
            Set(construction.kinds).intersection([.primaryRegionCreation, .primaryConstructionConfidence])
        )
    }

    func testPrimaryRegionConstructorProducesPrimaryKindsWithoutSecondaryCategories() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        XCTAssertTrue(construction.kinds.contains(.primaryRegionCreation))
        XCTAssertTrue(construction.kinds.contains(.primaryRegionOrdering))
        XCTAssertTrue(construction.kinds.contains(.primaryRegionPriority))
        XCTAssertTrue(construction.kinds.contains(.primaryRegionReadiness))
        XCTAssertTrue(construction.kinds.contains(.primaryConstructionConfidence))

        for decision in construction.primaryDecisions {
            XCTAssertTrue(
                decision.category == .regionIdentity
                    || decision.category == .constructionPriority
                    || decision.category == .confidence
            )
        }
    }

    func testPrimaryRegionConstructorRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)

        let emptyStrategy = GenerationEngine3ConstructionStrategy(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: emptyStrategy,
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
    }

    func testPrimaryRegionConstructorRejectsRepresentationWithoutPrimarySupport() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(
            for: run,
            includePrimarySupport: false,
            includeDetail: true
        )

        var collection = makeConstructionCollection(for: representation)
        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Construction Strategy for non-primary representation fixture")
        }

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: strategy,
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Artwork Representation lacks primary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, strategy.count)
    }

    func testPrimaryRegionConstructorRejectsMismatchedConstructionPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            constructionPassID: "construction-pass-a"
        )

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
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
        XCTAssertEqual(prepared.collection.count, prepared.strategy.count)
    }

    // MARK: - Artwork Representation lineage preservation

    func testPrimaryDecisionsPreserveArtworkRepresentationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-primary-region-construction-lineage")
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let representation = try makeRepresentation(
            for: run,
            authoringPassID: "authoring-pass-lineage"
        )
        var prepared = try prepareStrategy(
            into: &run,
            diagnostics: &diagnostics,
            representation: representation,
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            reference: "fixture-primary-region-construction-lineage"
        )

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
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
            return XCTFail("Expected successful Primary Region Construction")
        }

        let authoringIDs = Set(prepared.representation.orderedDecisions.map(\.identifier))
        for item in construction.primaryDecisions {
            XCTAssertTrue(item.context.preservesArtworkRepresentationLineage(of: authoringPass))
            let sourceAuthoringID = try XCTUnwrap(item.sourceAuthoringDecisionIdentifier)
            XCTAssertTrue(authoringIDs.contains(sourceAuthoringID))
        }

        XCTAssertEqual(construction.authoringPassIdentity, authoringPass)
    }

    // MARK: - Construction Strategy lineage preservation

    func testPrimaryDecisionsPreserveConstructionStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        for item in construction.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(item.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3RegionConstructionPassIdentity(
                        "construction-pass-primary-region-construction-1"
                    )
                )
            )
        }

        // Existing strategy decisions remain in the shared collection.
        for strategyDecision in prepared.strategy.strategyDecisions {
            XCTAssertTrue(prepared.collection.contains(identifier: strategyDecision.identifier))
        }
    }

    // MARK: - Deterministic ordering

    func testPrimaryRegionConstructionDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let strategyCountBefore = prepared.collection.count

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        XCTAssertEqual(
            construction.primaryDecisions.map(\.ordinal),
            Array(
                UInt64(strategyCountBefore)..<UInt64(strategyCountBefore + construction.count)
            )
        )
        XCTAssertEqual(
            prepared.collection.ordered,
            prepared.collection.ordered.sorted()
        )
        XCTAssertEqual(
            construction.kinds.first,
            GenerationEngine3PrimaryRegionConstructionKind.primaryRegionCreation
        )
    }

    // MARK: - Diagnostics recording

    func testPrimaryRegionConstructorRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try prepareStrategy(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: prepared.strategy,
            representation: prepared.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &prepared.collection,
            diagnostics: &diagnostics
        )

        guard case let .constructed(construction) = result else {
            return XCTFail("Expected successful Primary Region Construction")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["primaryRegionConstructionDecisionCount"],
            String(construction.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            construction.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["constructionStrategyDecisionCount"],
            String(prepared.strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["authoringConfidence"],
            prepared.representation.authoringConfidence.rawValue
        )
    }

    func testPrimaryRegionConstructorRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)

        let emptyStrategy = GenerationEngine3ConstructionStrategy(
            sourceIdentity: representation.context.sourceIdentity,
            authoringPassIdentity: representation.context.authoringPassIdentity,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            authoringConfidence: representation.authoringConfidence,
            authoringState: representation.authoringState,
            strategyDecisions: []
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: emptyStrategy,
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-primary-region-construction-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testPrimaryRegionConstructionIsRepeatable() throws {
        var runA = makeRun(runID: "run-primary-region-construction-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try prepareStrategy(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-primary-region-construction-repeat"
        )

        let resultA = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: preparedA.strategy,
            representation: preparedA.representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-repeat"
            ),
            into: &runA,
            decisionCollection: &preparedA.collection,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-primary-region-construction-b")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try prepareStrategy(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-primary-region-construction-repeat"
        )

        let resultB = try GenerationEngine3PrimaryRegionConstructor.construct(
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
            return XCTFail("Expected both Primary Region Construction passes to succeed")
        }

        XCTAssertEqual(constructionA.count, constructionB.count)
        XCTAssertEqual(constructionA.kinds, constructionB.kinds)
        XCTAssertEqual(
            constructionA.primaryDecisions.map(\.descriptor),
            constructionB.primaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            constructionA.primaryDecisions.map(\.confidence),
            constructionB.primaryDecisions.map(\.confidence)
        )
        XCTAssertEqual(
            try roundTrip(constructionA.primaryDecisions.map(\.descriptor)),
            constructionA.primaryDecisions.map(\.descriptor)
        )
    }
}
