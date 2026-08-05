//
//  GenerationEngine3ConstructionStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Construction Strategy.
//  No Primary Region Construction, Secondary Region Construction,
//  Region Model Assembly, Geometry Refinement, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ConstructionStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-construction-strategy",
        artworkID: String = "artwork-construction-strategy",
        configID: String = "config-construction-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-construction-strategy")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "fixture-construction-strategy-1"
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
                detail: "Test fixture admission failed for Construction Strategy."
            )
        }
    }

    private func makeAuthoringContext(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-construction-strategy-1"
    ) throws -> GenerationEngine3AuthoringDecisionContext {
        try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-construction-strategy-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeRepresentation(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-construction-strategy-1",
        authoringConfidence: GenerationEngine3AuthoringConfidence = .strong,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includeGroupedDecisions: Bool = true
    ) throws -> GenerationEngine3ArtworkRepresentation {
        let context = try makeAuthoringContext(for: run, authoringPassID: authoringPassID)
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)

        if includeGroupedDecisions {
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.strategy.0"),
                category: .executionPriority,
                confidence: .strong,
                descriptor: "authoringStrategy.executionPriority:preservation:planning.preservation:token-0",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
            )
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.structural.0"),
                category: .preservation,
                confidence: .moderate,
                descriptor: "structuralAuthoring.preservation:mass-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
            )
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
                category: .detail,
                confidence: .moderate,
                descriptor: "detailAuthoring.detail:essential-a",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning.detail.0")
            )
        } else {
            try collection.record(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.flat.0"),
                category: .preservation,
                confidence: .strong,
                descriptor: "flat.preservation:token-0",
                sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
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
        constructionPassID: String = "construction-pass-construction-strategy-1"
    ) -> GenerationEngine3RegionConstructionDecisionCollection {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: representation.context,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        return GenerationEngine3RegionConstructionDecisionCollection(context: context)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Region Construction Decision creation

    func testConstructionStrategyDecisionCreation() throws {
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let sourceAuthoring = GenerationEngine3AuthoringDecisionIdentifier("authoring.strategy.0")
        let framework = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "constructionStrategy.constructionPriority.executionPriority.0"
            ),
            category: .constructionPriority,
            confidence: .moderate,
            context: constructionContext,
            ordinal: 0,
            descriptor: "constructionStrategy.constructionPriority:executionPriority:authoring.strategy.0",
            sourceAuthoringDecisionIdentifier: sourceAuthoring
        )

        let strategyDecision = try GenerationEngine3ConstructionStrategyDecision(
            kind: .constructionPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .constructionPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, constructionContext)
        XCTAssertEqual(strategyDecision.sourceAuthoringDecisionIdentifier, sourceAuthoring)
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.owningDomain,
            .regionConstruction
        )
    }

    func testConstructionStrategyDecisionRejectsMismatchedCategory() {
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
            category: .regionIdentity,
            confidence: .strong,
            context: constructionContext,
            ordinal: 0,
            descriptor: "not-strategy",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("authoring-1")
        )

        XCTAssertThrowsError(
            try GenerationEngine3ConstructionStrategyDecision(
                kind: .constructionPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testConstructionStrategyDecisionRequiresRepresentationLineage() {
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
            category: .constructionPriority,
            confidence: .strong,
            context: constructionContext,
            ordinal: 0,
            descriptor: "constructionStrategy.constructionPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3ConstructionStrategyDecision(
                kind: .constructionPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testConstructionStrategyKindCatalogue() {
        let expected: [GenerationEngine3ConstructionStrategyKind] = [
            .constructionSequencing,
            .constructionPriority,
            .constructionOrder,
            .regionModelReadiness,
            .constructionConfidence,
        ]
        XCTAssertEqual(GenerationEngine3ConstructionStrategyKind.allCases, expected)
    }

    func testConstructionStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.category(for: .constructionSequencing),
            .constructionPriority
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.category(for: .constructionPriority),
            .constructionPriority
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.category(for: .constructionOrder),
            .constructionPriority
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.category(for: .regionModelReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyDecision.category(for: .constructionConfidence),
            .confidence
        )
    }

    // MARK: - Artwork Representation → Construction Strategy transformation

    func testConstructionStrategistTransformsRepresentationIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(for: representation)
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity(
            "construction-pass-construction-strategy-1"
        )

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, representation.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.authoringPassIdentity, representation.context.authoringPassIdentity)
        XCTAssertEqual(strategy.constructionPassIdentity, constructionPass)
        XCTAssertEqual(strategy.authoringConfidence, representation.authoringConfidence)
        XCTAssertEqual(strategy.authoringState, representation.authoringState)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .constructionPriority || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourceAuthoringDecisionIdentifier)
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(decisionCollection.decisions(in: .regionIdentity).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .structuralRelationship).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .boundaryParticipation).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .paletteRealisation).count, 0)
    }

    func testConstructionStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(for: representation)
        let policy = GenerationEngine3ConstructionStrategyPolicy(
            kinds: [.constructionSequencing, .constructionConfidence]
        )

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            policy: policy,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .constructionSequencing && $0 != .constructionConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.constructionSequencing, .constructionConfidence])
        )
    }

    func testConstructionStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(for: representation)

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.constructionSequencing))
        XCTAssertTrue(strategy.kinds.contains(.constructionPriority))
        XCTAssertTrue(strategy.kinds.contains(.constructionOrder))
        XCTAssertTrue(strategy.kinds.contains(.regionModelReadiness))
        XCTAssertTrue(strategy.kinds.contains(.constructionConfidence))

        XCTAssertEqual(
            strategy.kinds.filter { $0 == .constructionSequencing }.count,
            representation.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .constructionOrder }.count,
            representation.groupCount
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .constructionPriority }.count,
            representation.decisionCount
        )
        XCTAssertEqual(strategy.kinds.filter { $0 == .regionModelReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .constructionConfidence }.count, 1)
    }

    func testConstructionStrategistRejectsEmptyRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeAuthoringContext(for: run, authoringPassID: "authoring-pass-empty")
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        var decisionCollection = makeConstructionCollection(
            for: emptyRepresentation,
            constructionPassID: "construction-pass-empty"
        )

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: emptyRepresentation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Representation")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testConstructionStrategistRejectsInsufficientAuthoringConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run, authoringConfidence: .weak)
        var decisionCollection = makeConstructionCollection(for: representation)

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Authoring Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testConstructionStrategistRejectsNonConstructionReadyRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run, authoringState: .coherent)
        var decisionCollection = makeConstructionCollection(for: representation)

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-construction-ready Representation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testConstructionStrategistRejectsMismatchedConstructionPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(
            for: representation,
            constructionPassID: "construction-pass-a"
        )

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-b"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched construction pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Artwork Representation lineage preservation

    func testConstructionDecisionsPreserveArtworkRepresentationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let representation = try makeRepresentation(
            for: run,
            authoringPassID: "authoring-pass-lineage"
        )
        var decisionCollection = makeConstructionCollection(
            for: representation,
            constructionPassID: "construction-pass-lineage"
        )

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
        }

        let authoringIDs = Set(representation.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(item.context.preservesArtworkRepresentationLineage(of: authoringPass))
            XCTAssertTrue(item.context.belongs(
                to: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            ))
            let sourceAuthoringID = try XCTUnwrap(item.sourceAuthoringDecisionIdentifier)
            XCTAssertTrue(authoringIDs.contains(sourceAuthoringID))
        }

        XCTAssertEqual(strategy.authoringPassIdentity, authoringPass)
        XCTAssertTrue(
            GenerationEngine3RegionConstructionDecisionContext(
                authoringContext: representation.context,
                constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
            ).preservesArtworkRepresentationLineage(of: authoringPass)
        )
    }

    // MARK: - Deterministic ordering

    func testConstructionStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(for: representation)

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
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

        let firstKinds = Array(strategy.kinds.prefix(representation.groupCount))
        XCTAssertEqual(
            firstKinds,
            Array(
                repeating: GenerationEngine3ConstructionStrategyKind.constructionSequencing,
                count: representation.groupCount
            )
        )
    }

    // MARK: - Diagnostics recording

    func testConstructionStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var decisionCollection = makeConstructionCollection(for: representation)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-construction-strategy-1"
            ),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Construction Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["constructionStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["authoringConfidence"],
            representation.authoringConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["authoringState"],
            representation.authoringState.rawValue
        )
    }

    func testConstructionStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let context = try makeAuthoringContext(for: run, authoringPassID: "authoring-pass-empty")
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        var decisionCollection = makeConstructionCollection(
            for: emptyRepresentation,
            constructionPassID: "construction-pass-empty"
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3ConstructionStrategist.strategise(
            representation: emptyRepresentation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-empty"),
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Representation")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability

    func testConstructionStrategyIsRepeatable() throws {
        var runA = makeRun(runID: "run-construction-strategy-a")
        var diagnosticsA = makeCollector(for: runA)
        try admit(&runA, diagnostics: &diagnosticsA, reference: "fixture-construction-strategy-repeat")
        let representationA = try makeRepresentation(
            for: runA,
            authoringPassID: "authoring-pass-repeat"
        )
        var decisionsA = makeConstructionCollection(
            for: representationA,
            constructionPassID: "construction-pass-repeat"
        )

        let resultA = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representationA,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-repeat"),
            into: &runA,
            decisionCollection: &decisionsA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-construction-strategy-b")
        var diagnosticsB = makeCollector(for: runB)
        try admit(&runB, diagnostics: &diagnosticsB, reference: "fixture-construction-strategy-repeat")
        let representationB = try makeRepresentation(
            for: runB,
            authoringPassID: "authoring-pass-repeat"
        )
        var decisionsB = makeConstructionCollection(
            for: representationB,
            constructionPassID: "construction-pass-repeat"
        )

        let resultB = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representationB,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-repeat"),
            into: &runB,
            decisionCollection: &decisionsB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .strategised(strategyA) = resultA,
            case let .strategised(strategyB) = resultB
        else {
            return XCTFail("Expected both Construction Strategy passes to succeed")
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

    func testConstructionConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.constructionConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.constructionConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.constructionConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.constructionConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.constructionConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .strong,
                authoringState: .constructionReady
            ),
            "refinementReady"
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .moderate,
                authoringState: .constructionReady
            ),
            "refinementReady"
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .weak,
                authoringState: .constructionReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .ambiguous,
                authoringState: .constructionReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .strong,
                authoringState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyPolicy.readinessToken(
                for: .strong,
                authoringState: .incomplete
            ),
            "incomplete"
        )
    }
}
