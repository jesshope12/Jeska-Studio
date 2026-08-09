//
//  GenerationEngine3RefinedGeometryAssemblyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Refined Geometry Assembly.
//  No Paintability Evaluation, Quality Validation, Annotation, Publication,
//  or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RefinedGeometryAssemblyTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-refined-geometry-assembly",
        artworkID: String = "artwork-refined-geometry-assembly",
        configID: String = "config-refined-geometry-assembly"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-refined-geometry-assembly"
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
        reference: String = "fixture-refined-geometry-assembly-1"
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
                detail: "Test fixture admission failed for Refined Geometry Assembly."
            )
        }
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-refined-geometry-assembly-1"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(
                "authoring-pass-refined-geometry-assembly-1"
            ),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRegionModel(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-refined-geometry-assembly-1",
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
        refinementPassID: String = "refinement-pass-refined-geometry-assembly-1"
    ) -> GenerationEngine3GeometryRefinementDecisionCollection {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: regionModel.context,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        return GenerationEngine3GeometryRefinementDecisionCollection(context: context)
    }

    private func prepareRefinedDecisionCollection(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        regionModel: GenerationEngine3RegionModel? = nil,
        constructionPassID: String = "construction-pass-refined-geometry-assembly-1",
        refinementPassID: String = "refinement-pass-refined-geometry-assembly-1",
        reference: String = "fixture-refined-geometry-assembly-1"
    ) throws -> (
        regionModel: GenerationEngine3RegionModel,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        primary: GenerationEngine3PrimaryGeometryRefinement,
        secondary: GenerationEngine3SecondaryGeometryRefinement,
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
                detail: "Test fixture Geometry Refinement Strategy failed for Refined Geometry Assembly."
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
                detail: "Test fixture Primary Geometry Refinement failed for Refined Geometry Assembly."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: primary,
            strategy: strategy,
            regionModel: resolvedRegionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Test fixture Secondary Geometry Refinement failed for Refined Geometry Assembly."
            )
        }

        return (resolvedRegionModel, strategy, primary, secondary, collection)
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
            GenerationEngine3RefinedGeometryAssemblyLineageKind.allCases,
            [
                .geometryRefinementStrategy,
                .primaryGeometryRefinement,
                .secondaryGeometryRefinement,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages,
            [
                .geometryRefinementStrategy,
                .primaryGeometryRefinement,
                .secondaryGeometryRefinement,
            ]
        )
        XCTAssertEqual(GenerationEngine3RefinedGeometryAssembly.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3RefinedGeometryAssembler.domain, .geometryRefinement)
    }

    func testAssemblyLineageGroupRejectsMismatchedDescriptorLineage() {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1")
        )
        let secondaryDecision = GenerationEngine3GeometryRefinementDecision(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("decision-secondary"),
            category: .refinementPriority,
            confidence: .strong,
            context: context,
            ordinal: 0,
            descriptor: "secondaryGeometryRefinement.secondaryGeometryPriority.detail.0",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.secondary.0"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3RefinedGeometryAssemblyLineageGroup(
                kind: .geometryRefinementStrategy,
                decisions: [secondaryDecision]
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .geometryRefinement)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    // MARK: - Consolidation

    func testAssemblerOrganisesDecisionsIntoAssemblyLineageGroups() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        XCTAssertEqual(
            assembly.kinds,
            [
                .geometryRefinementStrategy,
                .primaryGeometryRefinement,
                .secondaryGeometryRefinement,
            ]
        )
        XCTAssertEqual(assembly.groupCount, 3)
        XCTAssertEqual(assembly.decisionCount, prepared.collection.count)
        XCTAssertFalse(assembly.refinedGeometry.isEmpty)
        XCTAssertEqual(assembly.refinementState, .evaluationReady)

        for group in assembly.lineageGroups {
            XCTAssertFalse(group.isEmpty)
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
    }

    func testAssemblerDoesNotCreateNewGeometryRefinementDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let sourceIDs = Set(prepared.collection.ordered.map(\.identifier))

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        let assembledIDs = Set(assembly.orderedDecisions.map(\.identifier))
        XCTAssertEqual(assembledIDs, sourceIDs)
        for decision in assembly.orderedDecisions {
            let source = try XCTUnwrap(prepared.collection.decision(for: decision.identifier))
            XCTAssertEqual(
                decision.sourceRegionConstructionDecisionIdentifier,
                source.sourceRegionConstructionDecisionIdentifier
            )
            XCTAssertEqual(decision.descriptor, source.descriptor)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
        }
    }

    func testAssemblerPreservesPrimaryAndSecondaryOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        let strategyIDs = Set(prepared.strategy.strategyDecisions.map(\.identifier))
        let primaryIDs = Set(prepared.primary.primaryDecisions.map(\.identifier))
        let secondaryIDs = Set(prepared.secondary.secondaryDecisions.map(\.identifier))

        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .geometryRefinementStrategy }?
                    .decisions.map(\.identifier) ?? []
            ),
            strategyIDs
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryGeometryRefinement }?
                    .decisions.map(\.identifier) ?? []
            ),
            primaryIDs
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryGeometryRefinement }?
                    .decisions.map(\.identifier) ?? []
            ),
            secondaryIDs
        )
    }

    // MARK: - Deterministic ordering

    func testAssemblyOrderingIsDeterministicByLineageThenDecision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        XCTAssertEqual(assembly.kinds, [
            .geometryRefinementStrategy,
            .primaryGeometryRefinement,
            .secondaryGeometryRefinement,
        ])

        for group in assembly.lineageGroups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
        }

        for kind in assembly.kinds {
            let fromCollection = prepared.collection.ordered.filter {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0) == kind
            }
            let fromAssembly = assembly.lineageGroups.first { $0.kind == kind }?.decisions ?? []
            XCTAssertEqual(fromAssembly.map(\.identifier), fromCollection.map(\.identifier))
        }
    }

    // MARK: - Lineage / provenance preservation

    func testAssemblyPreservesRegionModelLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics, reference: "fixture-refined-geometry-assembly-lineage")
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let regionModel = try makeRegionModel(
            for: run,
            constructionPassID: "construction-pass-lineage"
        )
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics,
            regionModel: regionModel,
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            reference: "fixture-refined-geometry-assembly-lineage"
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-lineage"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        XCTAssertEqual(assembly.constructionPassIdentity, constructionPass)
        XCTAssertTrue(assembly.refinedGeometry.preservesRegionModelLineage(of: constructionPass))
        for decision in assembly.orderedDecisions {
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            XCTAssertNotNil(decision.sourceRegionConstructionDecisionIdentifier)
        }
    }

    func testAssemblyPreservesGeometryRefinementDecisionLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        XCTAssertTrue(
            assembly.refinedGeometry.belongs(
                to: GenerationEngine3GeometryRefinementPassIdentity(
                    "refinement-pass-refined-geometry-assembly-1"
                )
            )
        )
        XCTAssertEqual(
            assembly.refinementPassIdentity,
            GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            )
        )
        XCTAssertEqual(assembly.sourceIdentity, prepared.collection.context.sourceIdentity)
        XCTAssertEqual(assembly.configurationIdentity, run.configuration.identity)
        XCTAssertEqual(assembly.runIdentity, run.runIdentity)
    }

    // MARK: - Aggregate Geometry Refinement Confidence / evaluationReady

    func testAssemblyAggregatesWeakestGeometryRefinementConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        let expected = try GenerationEngine3RefinedGeometryAssemblyPolicy.refinementConfidence(
            from: prepared.collection.ordered
        )
        XCTAssertEqual(assembly.refinementConfidence, expected)
        XCTAssertEqual(assembly.refinedGeometry.refinementConfidence, expected)
        XCTAssertEqual(
            assembly.refinementState,
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: expected)
        )
        XCTAssertEqual(
            try GenerationEngine3RefinedGeometryAssemblyPolicy.refinementConfidence(
                from: [
                    GenerationEngine3GeometryRefinementDecision(
                        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("a"),
                        category: .confidence,
                        confidence: .strong,
                        context: prepared.collection.context,
                        ordinal: 0,
                        descriptor: "geometryRefinementStrategy.refinementConfidence:strong:token",
                        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                            "construction.1"
                        )
                    ),
                    GenerationEngine3GeometryRefinementDecision(
                        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("b"),
                        category: .confidence,
                        confidence: .weak,
                        context: prepared.collection.context,
                        ordinal: 1,
                        descriptor: "primaryGeometryRefinement.primaryRefinementConfidence:weak:token",
                        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                            "construction.2"
                        )
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .strong),
            .evaluationReady
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .ambiguous),
            .incomplete
        )
    }

    func testAssemblerRejectsMissingRequiredLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case .strategised = strategyResult else {
            return XCTFail("Expected Geometry Refinement Strategy fixture")
        }

        // Collection has Geometry Refinement Strategy only — missing Primary and Secondary lineages.
        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when required assembly lineages are missing")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
    }

    // MARK: - Diagnostics

    func testAssemblerRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let prepared = try prepareRefinedDecisionCollection(
            into: &run,
            diagnostics: &diagnostics
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: prepared.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .assembled(assembly) = result else {
            return XCTFail("Expected successful Refined Geometry Assembly")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .geometryRefinement)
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
            last.metadata.entries["refinementConfidence"],
            assembly.refinementConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["refinementState"],
            assembly.refinementState.rawValue
        )
    }

    func testAssemblerRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        let emptyCollection = makeRefinementCollection(for: regionModel)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: emptyCollection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-refined-geometry-assembly-1"
            ),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty collection")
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

    func testRefinedGeometryAssemblyIsRepeatable() throws {
        var runA = makeRun(runID: "run-refined-geometry-assembly-a")
        var diagnosticsA = makeCollector(for: runA)
        let preparedA = try prepareRefinedDecisionCollection(
            into: &runA,
            diagnostics: &diagnosticsA,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            reference: "fixture-refined-geometry-assembly-repeat"
        )

        let resultA = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: preparedA.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-repeat"
            ),
            into: &runA,
            diagnostics: &diagnosticsA
        )

        var runB = makeRun(runID: "run-refined-geometry-assembly-b")
        var diagnosticsB = makeCollector(for: runB)
        let preparedB = try prepareRefinedDecisionCollection(
            into: &runB,
            diagnostics: &diagnosticsB,
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            reference: "fixture-refined-geometry-assembly-repeat"
        )

        let resultB = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: preparedB.collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(
                "refinement-pass-repeat"
            ),
            into: &runB,
            diagnostics: &diagnosticsB
        )

        guard
            case let .assembled(assemblyA) = resultA,
            case let .assembled(assemblyB) = resultB
        else {
            return XCTFail("Expected both Refined Geometry Assembly passes to succeed")
        }

        XCTAssertEqual(assemblyA.decisionCount, assemblyB.decisionCount)
        XCTAssertEqual(assemblyA.kinds, assemblyB.kinds)
        XCTAssertEqual(assemblyA.refinementConfidence, assemblyB.refinementConfidence)
        XCTAssertEqual(assemblyA.refinementState, assemblyB.refinementState)
        XCTAssertEqual(
            assemblyA.orderedDecisions.map(\.descriptor),
            assemblyB.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            try roundTrip(assemblyA.orderedDecisions.map(\.descriptor)),
            assemblyA.orderedDecisions.map(\.descriptor)
        )
        XCTAssertEqual(try roundTrip(assemblyA.refinedGeometry), assemblyA.refinedGeometry)
        XCTAssertEqual(try roundTrip(assemblyA), assemblyA)
    }
}
