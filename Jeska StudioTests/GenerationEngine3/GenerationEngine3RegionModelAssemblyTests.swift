//
//  GenerationEngine3RegionModelAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Region Model Assembly.
//  No Geometry Refinement, Paintability, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RegionModelAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-region-model-assembly",
        artworkID: String = "artwork-region-model-assembly",
        configID: String = "config-region-model-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-region-model-assembly"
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
        reference: String = "fixture-region-model-assembly-1"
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
                detail: "Test fixture admission failed for Region Model Assembly."
            )
        }
    }

    private func makeAuthoringContext(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-region-model-assembly-1"
    ) throws -> GenerationEngine3AuthoringDecisionContext {
        try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-region-model-assembly-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeRepresentation(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-region-model-assembly-1",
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
        constructionPassID: String = "construction-pass-region-model-assembly-1"
    ) -> GenerationEngine3RegionConstructionDecisionCollection {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: representation.context,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        return GenerationEngine3RegionConstructionDecisionCollection(context: context)
    }

    private func prepareConstructedDecisionCollection(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        representation: GenerationEngine3ArtworkRepresentation? = nil,
        authoringPassID: String = "authoring-pass-region-model-assembly-1",
        constructionPassID: String = "construction-pass-region-model-assembly-1",
        reference: String = "fixture-region-model-assembly-1"
    ) throws -> (
        representation: GenerationEngine3ArtworkRepresentation,
        strategy: GenerationEngine3ConstructionStrategy,
        primary: GenerationEngine3PrimaryRegionConstruction,
        secondary: GenerationEngine3SecondaryRegionConstruction,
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
                detail: "Test fixture Construction Strategy failed for Region Model Assembly."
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
                detail: "Test fixture Primary Region Construction failed for Region Model Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: primary,
            strategy: strategy,
            representation: resolvedRepresentation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .constructed(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Test fixture Secondary Region Construction failed for Region Model Assembly."
            )
        }

        return (resolvedRepresentation, strategy, primary, secondary, collection)
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Region Model creation

    func testRegionModelCreationFromGroups() throws {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let strategyDecision = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-strategy"),
            category: .constructionPriority,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "constructionStrategy.constructionPriority:preservation:token",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.strategy.0"
            )
        )
        let group = try GenerationEngine3RegionConstructionDecisionGroup(
            kind: .constructionStrategy,
            decisions: [strategyDecision]
        )
        let model = try GenerationEngine3RegionModel(
            context: context,
            groups: [group],
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        XCTAssertEqual(model.groupCount, 1)
        XCTAssertEqual(model.decisionCount, 1)
        XCTAssertEqual(model.kinds, [.constructionStrategy])
        XCTAssertEqual(model.constructionConfidence, .strong)
        XCTAssertEqual(model.constructionState, .refinementReady)
        XCTAssertEqual(GenerationEngine3RegionModel.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionModelAssembly.owningDomain, .regionConstruction)
    }

    func testRegionModelGroupKindCatalogue() {
        XCTAssertEqual(
            GenerationEngine3RegionModelGroupKind.allCases,
            [.constructionStrategy, .primaryRegionConstruction, .secondaryRegionConstruction]
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups,
            [.constructionStrategy, .primaryRegionConstruction, .secondaryRegionConstruction]
        )
    }

    func testRegionConstructionDecisionGroupRejectsMismatchedDescriptorLineage() {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1")
        )
        let secondaryDecision = GenerationEngine3RegionConstructionDecision(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("decision-secondary"),
            category: .constructionPriority,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "secondaryRegionConstruction.secondaryRegionPriority.detail.0",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3RegionConstructionDecisionGroup(
                kind: .constructionStrategy,
                decisions: [secondaryDecision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .regionConstruction)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Region Construction Decision grouping

    func testAssemblerOrganisesDecisionsIntoRegionModelGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        XCTAssertEqual(
            assembly.kinds,
            [.constructionStrategy, .primaryRegionConstruction, .secondaryRegionConstruction]
        )
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.decisionCount, prepared.collection.count)
        XCTAssertFalse(assembly.regionModel.isEmpty)

        for group in assembly.regionModel.groups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3RegionModelGroupKind.classifying(decision),
                    group.kind
                )
            }
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }

    func testAssemblerDoesNotCreateNewRegionConstructionDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let sourceIDs = Set(prepared.collection.ordered.map(\.identifier))

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.collection.decision(for: decision.identifier))
            XCTAssertEqual(
                decision.sourceAuthoringDecisionIdentifier,
                source.sourceAuthoringDecisionIdentifier
            )
            XCTAssertEqual(decision.descriptor, source.descriptor)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
        }
    }

    // MARK: - Deterministic ordering

    func testAssemblyOrderingIsDeterministicByGroupThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .constructionStrategy,
            .primaryRegionConstruction,
            .secondaryRegionConstruction,
        ])

        for group in assembly.regionModel.groups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }

        for kind in assembly.kinds {
            let fromCollection = prepared.collection.ordered.filter {
                GenerationEngine3RegionModelGroupKind.classifying($0) == kind
            }
            let fromModel = assembly.regionModel.groups.first { $0.kind == kind }?.decisions ?? []
            XCTAssertEqual(fromModel.map(\.identifier), fromCollection.map(\.identifier))
        }
    }

    // MARK: - Artwork Representation lineage preservation

    func testAssemblyPreservesArtworkRepresentationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-region-model-assembly-lineage")
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let representation = try makeRepresentation(
            for: run,
            authoringPassID: "authoring-pass-lineage"
        )
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics,
            representation: representation,
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            reference: "fixture-region-model-assembly-lineage"
        )

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-lineage"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        XCTAssertEqual(assembly.authoringPassIdentity, authoringPass)
        XCTAssertTrue(assembly.regionModel.preservesArtworkRepresentationLineage(of: authoringPass))
        for decision in assembly.orderedDecisions {
            XCTAssertTrue(decision.context.preservesArtworkRepresentationLineage(of: authoringPass))
            XCTAssertNotNil(decision.sourceAuthoringDecisionIdentifier)
        }
    }

    // MARK: - Region Construction Decision lineage preservation

    func testAssemblyPreservesRegionConstructionDecisionLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        let secondaryIDs = Set(prepared.secondary.secondaryDecisions.map(\.identifier))

        XCTAssertEqual(
            Set(
                assembly.regionModel.groups
                    .first { $0.kind == .constructionStrategy }?
                    .decisions.map(\.identifier) ?? []
            ),
            strategyIDs
        )
        XCTAssertEqual(
            Set(
                assembly.regionModel.groups
                    .first { $0.kind == .primaryRegionConstruction }?
                    .decisions.map(\.identifier) ?? []
            ),
            primaryIDs
        )
        XCTAssertEqual(
            Set(
                assembly.regionModel.groups
                    .first { $0.kind == .secondaryRegionConstruction }?
                    .decisions.map(\.identifier) ?? []
            ),
            secondaryIDs
        )

        XCTAssertTrue(
            assembly.regionModel.belongs(
                to: GenerationEngine3RegionConstructionPassIdentity(
                    "construction-pass-region-model-assembly-1"
                )
            )
        )
        XCTAssertEqual(
            assembly.constructionPassIdentity,
            GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            )
        )
    }

    // MARK: - Aggregate Region Construction Confidence

    func testAssemblyAggregatesWeakestRegionConstructionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        let expected = try GenerationEngine3RegionModelAssemblyPolicy.constructionConfidence(
            from: prepared.collection.ordered
        )
        XCTAssertEqual(assembly.constructionConfidence, expected)
        XCTAssertEqual(assembly.regionModel.constructionConfidence, expected)
        XCTAssertEqual(
            assembly.constructionState,
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: expected)
        )
        XCTAssertEqual(
            try GenerationEngine3RegionModelAssemblyPolicy.constructionConfidence(
                from: [
                    GenerationEngine3RegionConstructionDecision(
                        identifier: GenerationEngine3RegionConstructionDecisionIdentifier("a"),
                        category: .confidence,
                        confidence: .strong,
                        context: prepared.collection.context,
                        ordinal: 0,
                        descriptor: "constructionStrategy.constructionConfidence:strong:token",
                        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                            "authoring.1"
                        )
                    ),
                    GenerationEngine3RegionConstructionDecision(
                        identifier: GenerationEngine3RegionConstructionDecisionIdentifier("b"),
                        category: .confidence,
                        confidence: .weak,
                        context: prepared.collection.context,
                        ordinal: 1,
                        descriptor: "primaryRegionConstruction.primaryConstructionConfidence:weak:token",
                        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                            "authoring.2"
                        )
                    ),
                ]
            ),
            .weak
        )
    }

    func testAssemblerRejectsMissingRequiredGroup() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)

        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case .strategised = strategyResult else {
            return XCTFail("Expected Construction Strategy fixture")
        }

        // Collection has Construction Strategy only — missing Primary and Secondary groups.
        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when required Region Model groups are missing")
        }

        XCTAssertEqual(error.domain, .regionConstruction)
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Diagnostics

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareConstructedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: prepared.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Region Model Assembly")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .regionConstruction)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["decisionCount"],
            String(assembly.decisionCount)
        )
        XCTAssertEqual(
            last.metadata.entries["groupCount"],
            String(assembly.groupCount)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            assembly.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["constructionConfidence"],
            assembly.constructionConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["constructionState"],
            assembly.constructionState.rawValue
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let representation = try makeRepresentation(for: run)
        let emptyCollection = makeConstructionCollection(for: representation)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: emptyCollection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-region-model-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty collection")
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

    func testRegionModelAssemblyIsRepeatable() throws {
        var runA = makeRun(runID: "run-region-model-assembly-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareConstructedDecisionCollection(
            into: &runA,
            diagnostics: &diagnosticsA,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-region-model-assembly-repeat"
        )

        let resultA = try GenerationEngine3RegionModelAssembler.assemble(
            collection: preparedA.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-repeat"
            ),
            into: &runA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-region-model-assembly-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareConstructedDecisionCollection(
            into: &runB,
            diagnostics: &diagnosticsB,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            reference: "fixture-region-model-assembly-repeat"
        )

        let resultB = try GenerationEngine3RegionModelAssembler.assemble(
            collection: preparedB.collection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(
                "construction-pass-repeat"
            ),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .assembled(assemblyA) = resultA,
            case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both Region Model Assembly passes to succeed")
        }

        XCTAssertEqual(assemblyA.decisionCount, assemblyB.decisionCount)
        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.constructionConfidence, assemblyB.constructionConfidence)
        XCTAssertEqual(assemblyA.constructionState, assemblyB.constructionState)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            try roundTrip(assemblyA.orderedDecisions.map(\.descriptor)),
            assemblyA.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(try roundTrip(assemblyA.regionModel), assemblyA.regionModel)
    }
}
