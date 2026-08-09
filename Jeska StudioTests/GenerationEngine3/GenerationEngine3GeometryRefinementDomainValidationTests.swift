//
//  GenerationEngine3GeometryRefinementDomainValidationTests.swift
//  Jeska StudioTests
//
//  E3.30 — Geometry Refinement domain validation.
//
//  Proves the implemented Geometry Refinement pipeline (E3.25–E3.29)
//  satisfies GEOMETRY_REFINEMENT_ARCHITECTURE.md. No Paintability Evaluation,
//  Quality Validation, Annotation, Publication, or generation behaviour is
//  exercised. No new Geometry Refinement functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3GeometryRefinementDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-gr-domain",
        artworkID: String = "artwork-gr-domain",
        configID: String = "config-gr-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-gr-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "gr-domain-source"
    ) throws -> GenerationEngine3SourceIdentity {
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: GenerationEngine3SourceDescriptor(
                sourceReference: reference,
                sourceKind: .rasterImage
            ),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-gr-domain",
        authoringPassID: String = "authoring-pass-gr-domain"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRegionModel(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-gr-domain",
        authoringPassID: String = "authoring-pass-gr-domain",
        constructionConfidence: GenerationEngine3RegionConstructionConfidence = .strong,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        includePrimarySupport: Bool = true,
        includeSecondarySupport: Bool = true
    ) throws -> GenerationEngine3RegionModel {
        let context = try makeConstructionContext(
            for: run,
            constructionPassID: constructionPassID,
            authoringPassID: authoringPassID
        )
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
        refinementPassID: String = "refinement-pass-gr-domain"
    ) -> GenerationEngine3GeometryRefinementDecisionCollection {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: regionModel.context,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        return GenerationEngine3GeometryRefinementDecisionCollection(context: context)
    }

    /// Full Geometry Refinement pipeline through Refined Geometry Assembly.
    private func runSuccessfulGeometryRefinement(
        reference: String = "gr-domain-source",
        constructionPassID: String = "construction-pass-gr-domain",
        authoringPassID: String = "authoring-pass-gr-domain",
        refinementPassID: String = "refinement-pass-gr-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        sourceIdentity: GenerationEngine3SourceIdentity,
        regionModel: GenerationEngine3RegionModel,
        decisionCollection: GenerationEngine3GeometryRefinementDecisionCollection,
        strategy: GenerationEngine3GeometryRefinementStrategy,
        primary: GenerationEngine3PrimaryGeometryRefinement,
        secondary: GenerationEngine3SecondaryGeometryRefinement,
        assembly: GenerationEngine3RefinedGeometryAssembly
    ) {
        let sourceIdentity: GenerationEngine3SourceIdentity
        if run.lifecycleStage == .sourced {
            sourceIdentity = try admit(&run, diagnostics: &diagnostics, reference: reference)
        } else {
            sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        }

        let regionModel = try makeRegionModel(
            for: run,
            constructionPassID: constructionPassID,
            authoringPassID: authoringPassID
        )
        var collection = makeRefinementCollection(
            for: regionModel,
            refinementPassID: refinementPassID
        )
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement domain validation expected Geometry Refinement Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement domain validation expected Primary Geometry Refinement success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: primary,
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement domain validation expected Secondary Geometry Refinement success."
            )
        }

        let assemblyResult = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: refinementPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .geometryRefinement,
                kind: .contractUnmet,
                detail: "Geometry Refinement domain validation expected Refined Geometry Assembly success."
            )
        }

        return (sourceIdentity, regionModel, collection, strategy, primary, secondary, assembly)
    }

    private func assertPostRefinementFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // E3.25–E3.29 organise Geometry Refinement Decisions into working
        // Refined Geometry without writing CAM facets or advancing lifecycle.
        let slots: [GenerationEngine3FacetSlot] = [
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in slots {
            XCTAssertEqual(
                run.canonicalArtwork.facetPresence(for: slot),
                .absent,
                "Facet \(slot.rawValue) must remain absent after Geometry Refinement E3.25–E3.29.",
                file: file,
                line: line
            )
        }
    }

    private func assertLifecycleRemainsAdmitted(
        _ run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(run.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertEqual(run.canonicalArtwork.lifecycleStage, .admitted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .understood, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .interpreted, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .planned, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .constructed, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .evaluated, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .refined, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .labelled, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .validated, file: file, line: line)
        XCTAssertNotEqual(run.lifecycleStage, .published, file: file, line: line)
    }

    // MARK: - Full Geometry Refinement pipeline

    func testSuccessfulGeometryRefinementPipelineCompletesWithEvaluationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulGeometryRefinement(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostRefinementFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.strategy.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.primary.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.secondary.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)

        XCTAssertEqual(
            pipeline.decisionCollection.count,
            pipeline.strategy.count
                + pipeline.primary.count
                + pipeline.secondary.count
        )
        XCTAssertEqual(pipeline.assembly.decisionCount, pipeline.decisionCollection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages
        )
        XCTAssertEqual(pipeline.assembly.refinementState, .evaluationReady)
        XCTAssertEqual(pipeline.assembly.refinedGeometry.refinementState, .evaluationReady)
    }

    // MARK: - Geometry Refinement Representation Framework integrity (E3.25)

    func testRefinedGeometryFrameworkInvariants() throws {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3GeometryRefinementDecision.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3GeometryRefinementDecisionCollection.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3GeometryRefinementDecisionContext.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3RefinedGeometry.owningDomain, .geometryRefinement)

        XCTAssertEqual(
            GenerationEngine3GeometryRefinementDecisionCategory.allCases,
            [
                .geometryForm,
                .boundaryQuality,
                .regionReadability,
                .topologicalCurrency,
                .identityContinuity,
                .refinementPriority,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementState.allCases,
            [.incomplete, .coherent, .evaluationReady, .invalidated]
        )

        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("framework.geometryForm"),
            category: .geometryForm,
            confidence: .moderate,
            descriptor: "primaryGeometryRefinement.primaryGeometryForm:framework",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )

        let refined = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: .moderate,
            refinementState: .evaluationReady
        )

        XCTAssertEqual(decision.category, .geometryForm)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(refined.decisionCount, 1)
        XCTAssertTrue(
            refined.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw")
            )
        )
        XCTAssertTrue(
            refined.belongs(
                to: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw")
            )
        )
    }

    func testGeometryRefinementDecisionIdentityCategoriesContextAndConfidence() throws {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-id")
        )

        let identifierA = GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a")
        let identifierB = GenerationEngine3GeometryRefinementDecisionIdentifier("decision-b")
        XCTAssertNotEqual(identifierA, identifierB)
        XCTAssertEqual(identifierA, GenerationEngine3GeometryRefinementDecisionIdentifier("decision-a"))

        let passA = GenerationEngine3GeometryRefinementPassIdentity("pass-a")
        let passB = GenerationEngine3GeometryRefinementPassIdentity("pass-b")
        XCTAssertNotEqual(passA, passB)

        let decision = GenerationEngine3GeometryRefinementDecision(
            identifier: identifierA,
            category: .refinementPriority,
            confidence: .strong,
            context: context,
            ordinal: 3,
            descriptor: "geometryRefinementStrategy.refinementPriority:detail:token",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.strategy.0"
            )
        )

        XCTAssertEqual(decision.identifier, identifierA)
        XCTAssertEqual(decision.category, .refinementPriority)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertTrue(decision.context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-id")))
        XCTAssertTrue(decision.context.isLinked(to: GenerationEngine3SourceIdentity("source-id")))
        XCTAssertTrue(
            decision.context.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id")
            )
        )
        XCTAssertTrue(
            decision.context.belongs(
                to: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-id")
            )
        )
        XCTAssertEqual(
            decision.sourceRegionConstructionDecisionIdentifier,
            GenerationEngine3RegionConstructionDecisionIdentifier("construction.strategy.0")
        )

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id")
        )
        let fromConstruction = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-id")
        )
        XCTAssertEqual(fromConstruction, context)
    }

    func testGeometryRefinementDecisionCollectionOrdersDeterministically() throws {
        let context = GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-order"),
            runIdentity: GenerationEngine3RunIdentity("run-order"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-order"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-order"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-order"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-order")
        )

        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3GeometryRefinementDecision(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("z-late"),
                category: .boundaryQuality,
                confidence: .strong,
                context: context,
                ordinal: 2,
                descriptor: "secondaryGeometryRefinement.secondaryBoundaryQuality:z",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.0"
                )
            )
        )
        try collection.append(
            GenerationEngine3GeometryRefinementDecision(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("a-early"),
                category: .refinementPriority,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "geometryRefinementStrategy.refinementPriority:a",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.strategy.0"
                )
            )
        )
        try collection.append(
            GenerationEngine3GeometryRefinementDecision(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("b-mid"),
                category: .geometryForm,
                confidence: .moderate,
                context: context,
                ordinal: 1,
                descriptor: "primaryGeometryRefinement.primaryGeometryForm:b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.primary.0"
                )
            )
        )

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3GeometryRefinementDecisionIdentifier("a-early"),
                GenerationEngine3GeometryRefinementDecisionIdentifier("b-mid"),
                GenerationEngine3GeometryRefinementDecisionIdentifier("z-late"),
            ]
        )
        XCTAssertEqual(collection.ordered, collection.ordered.sorted())
    }

    // MARK: - Ownership boundaries

    func testGeometryRefinementOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3GeometryRefinementStrategist.domain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3PrimaryGeometryRefiner.domain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3SecondaryGeometryRefiner.domain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3RefinedGeometryAssembler.domain, .geometryRefinement)

        XCTAssertEqual(GenerationEngine3GeometryRefinementStrategy.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3PrimaryGeometryRefinement.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3SecondaryGeometryRefinement.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3RefinedGeometryAssembly.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3GeometryRefinementStrategyDecision.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3PrimaryGeometryRefinementDecision.owningDomain, .geometryRefinement)
        XCTAssertEqual(GenerationEngine3SecondaryGeometryRefinementDecision.owningDomain, .geometryRefinement)

        // Geometry Refinement may write owned geometry / region-design facets;
        // must not write upstream interpretive / planning facets or later evaluative facets.
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: .geometry, by: .geometryRefinement)
        )
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: .regionDesign, by: .geometryRefinement)
        )

        let forbidden: [GenerationEngine3FacetSlot] = [
            .sourceIdentity,
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .geometryRefinement),
                "Geometry Refinement must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .regionDesign),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .paintabilityFindings),
            [.paintabilityEvaluation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.qualityValidation, .publication]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .artworkPlan),
            [.artworkPlanning]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .artisticIntent),
            [.artisticInterpretation]
        )
    }

    // MARK: - Non-production of later-domain artefacts / input boundaries

    func testPipelineDoesNotProducePaintabilityQualityOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulGeometryRefinement(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.assembly.lineageGroups.isEmpty)
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy { decision in
                GenerationEngine3GeometryRefinementDecisionCategory.allCases.contains(decision.category)
            }
        )
        XCTAssertEqual(
            Set(pipeline.assembly.kinds),
            Set(GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages)
        )

        // Geometry Refinement E3.25–E3.29 must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostRefinementFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        // Descriptor lineage stays inside Geometry Refinement subsystems.
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.contains("paintability"))
            XCTAssertFalse(decision.descriptor.contains("qualityValidation"))
            XCTAssertFalse(decision.descriptor.contains("publication"))
            XCTAssertFalse(decision.descriptor.contains("labelPlanning"))
            XCTAssertFalse(decision.descriptor.hasPrefix("authoringStrategy."))
            XCTAssertFalse(decision.descriptor.hasPrefix("constructionStrategy."))
            let classified = GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Provenance preservation

    func testGeometryRefinementPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulGeometryRefinement(
            reference: "prov-source",
            constructionPassID: "construction-pass-prov",
            authoringPassID: "authoring-pass-prov",
            refinementPassID: "refinement-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.sourceIdentity)

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.refinedGeometry.context, expectedContext)
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                decision.context.belongs(
                    to: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-prov")
                )
            )
            XCTAssertTrue(
                decision.context.preservesRegionModelLineage(
                    of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-prov")
                )
            )
        }

        XCTAssertEqual(pipeline.strategy.constructionConfidence, pipeline.regionModel.constructionConfidence)
        XCTAssertEqual(pipeline.primary.constructionConfidence, pipeline.regionModel.constructionConfidence)
        XCTAssertEqual(pipeline.secondary.constructionConfidence, pipeline.regionModel.constructionConfidence)
        XCTAssertEqual(pipeline.strategy.constructionState, pipeline.regionModel.constructionState)
        XCTAssertEqual(pipeline.primary.constructionState, pipeline.regionModel.constructionState)
        XCTAssertEqual(pipeline.secondary.constructionState, pipeline.regionModel.constructionState)
    }

    // MARK: - Lineage preservation

    func testGeometryRefinementDecisionsPreserveRegionModelAndStageLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
        let pipeline = try runSuccessfulGeometryRefinement(
            constructionPassID: "construction-pass-lineage",
            authoringPassID: "authoring-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            into: &run,
            diagnostics: &diagnostics
        )

        let constructionIDs = Set(pipeline.regionModel.orderedDecisions.map(\.identifier))
        XCTAssertTrue(
            pipeline.assembly.refinedGeometry.preservesRegionModelLineage(of: constructionPass)
        )
        XCTAssertEqual(pipeline.assembly.constructionPassIdentity, constructionPass)

        for decision in pipeline.assembly.orderedDecisions {
            let sourceConstruction = try XCTUnwrap(decision.sourceRegionConstructionDecisionIdentifier)
            XCTAssertTrue(constructionIDs.contains(sourceConstruction))
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourceRegionConstructionDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourceRegionConstructionDecisionIdentifier)
        }
    }

    // MARK: - Primary / Secondary separation

    func testPrimarySecondarySeparationAndPrimaryImmutability() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain")

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Geometry Refinement Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(primary) = primaryResult else {
            return XCTFail("Expected Primary Geometry Refinement")
        }

        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let collectionCountAfterPrimary = collection.count
        XCTAssertEqual(collectionCountAfterPrimary, strategy.count + primary.count)

        // Primary must not emit Secondary categories / descriptors.
        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryGeometryRefinement."))
            XCTAssertNotEqual(decision.category, .boundaryQuality)
            XCTAssertFalse(decision.descriptor.hasPrefix("secondaryGeometryRefinement."))
        }

        let secondaryResult = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: primary,
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary Geometry Refinement")
        }

        XCTAssertEqual(collection.count, collectionCountAfterPrimary + secondary.count)
        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryGeometryRefinement."))
            XCTAssertNotEqual(decision.category, .geometryForm)
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryGeometryRefinement."))
        }

        // Assembly is the first stage that consolidates both lineages.
        let assemblyResult = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: refinementPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Refined Geometry Assembly")
        }

        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryGeometryRefinement }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryGeometryRefinement }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(secondary.secondaryDecisions.map(\.identifier))
        )
    }

    // MARK: - Assembly integrity & grouping

    func testRefinedGeometryAssemblyGroupsAndOrdersRefinementLineages() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .geometryRefinementStrategy,
                .primaryGeometryRefinement,
                .secondaryGeometryRefinement,
            ]
        )
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages
        )

        for group in pipeline.assembly.lineageGroups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }

        var cursor = 0
        for group in pipeline.assembly.lineageGroups {
            let slice = Array(
                pipeline.assembly.orderedDecisions[cursor..<(cursor + group.count)]
            )
            XCTAssertEqual(slice.map(\.identifier), group.decisions.map(\.identifier))
            cursor += group.count
        }
        XCTAssertEqual(cursor, pipeline.assembly.decisionCount)
    }

    func testAggregateGeometryRefinementConfidenceIsWeakestDecisionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3RefinedGeometryAssemblyPolicy.refinementConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.refinementConfidence, expected)
        XCTAssertEqual(pipeline.assembly.refinedGeometry.refinementConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.refinementState,
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: expected)
        )

        XCTAssertEqual(
            try GenerationEngine3RefinedGeometryAssemblyPolicy.refinementConfidence(
                from: [
                    GenerationEngine3GeometryRefinementDecision(
                        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "geometryRefinementStrategy.refinementConfidence:strong:token",
                        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                            "construction.1"
                        )
                    ),
                    GenerationEngine3GeometryRefinementDecision(
                        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryGeometryRefinement.primaryRefinementConfidence:weak:token",
                        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                            "construction.2"
                        )
                    ),
                    GenerationEngine3GeometryRefinementDecision(
                        identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 2,
                        descriptor: "secondaryGeometryRefinement.secondaryRefinementConfidence:moderate:token",
                        sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                            "construction.3"
                        )
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .strong),
            .evaluationReady
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .moderate),
            .evaluationReady
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3RefinedGeometryAssemblyPolicy.refinementState(from: .conflicting),
            .incomplete
        )
    }

    // MARK: - Assembly owns evaluationReady

    func testOnlyAssemblyAdvancesDomainStateToEvaluationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain")

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        assertLifecycleRemainsAdmitted(run)

        let primaryResult = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }
        assertLifecycleRemainsAdmitted(run)

        let secondaryResult = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: primary,
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case .refined = secondaryResult else {
            return XCTFail("Expected Secondary")
        }
        assertLifecycleRemainsAdmitted(run)

        // No authoritative Refined Geometry / evaluationReady before Assembly.
        let assemblyResult = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: refinementPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.refinementState, .evaluationReady)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics consistency

    func testGeometryRefinementPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulGeometryRefinement(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let grDiagnostics = run.diagnostics.filter { $0.domain == .geometryRefinement }
        XCTAssertGreaterThanOrEqual(grDiagnostics.count, 4)

        XCTAssertTrue(grDiagnostics.contains { $0.detail.contains("Geometry Refinement Strategy complete") })
        XCTAssertTrue(grDiagnostics.contains { $0.detail.contains("Primary Geometry Refinement complete") })
        XCTAssertTrue(grDiagnostics.contains { $0.detail.contains("Secondary Geometry Refinement complete") })
        XCTAssertTrue(grDiagnostics.contains { $0.detail.contains("Refined Geometry assembled") })
        XCTAssertTrue(grDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(grDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(grDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })

        let assemblyDiagnostic = try XCTUnwrap(
            grDiagnostics.first { $0.detail.contains("Refined Geometry assembled") }
        )
        XCTAssertEqual(assemblyDiagnostic.metadata.entries["refinementState"], "evaluationReady")
    }

    // MARK: - Deterministic Geometry Refinement

    func testDeterministicGeometryRefinementPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-gr", configID: "config-det-gr")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulGeometryRefinement(
                reference: "deterministic-gr",
                constructionPassID: "construction-pass-det-gr",
                authoringPassID: "authoring-pass-det-gr",
                refinementPassID: "refinement-pass-det-gr",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return GeometryRefinementDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                refinementConfidence: pipeline.assembly.refinementConfidence,
                refinementState: pipeline.assembly.refinementState,
                constructionConfidence: pipeline.regionModel.constructionConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                geometryPresence: run.canonicalArtwork.facetPresence(for: .geometry),
                paintabilityPresence: run.canonicalArtwork.facetPresence(for: .paintabilityFindings),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness),
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Geometry Refinement determinism checks.
    nonisolated private struct GeometryRefinementDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3RefinedGeometryAssemblyLineageKind]
        let assemblyIdentifiers: [GenerationEngine3GeometryRefinementDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3GeometryRefinementDecisionCategory]
        let refinementConfidence: GenerationEngine3GeometryRefinementConfidence
        let refinementState: GenerationEngine3GeometryRefinementState
        let constructionConfidence: GenerationEngine3RegionConstructionConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let geometryPresence: GenerationEngine3FacetPresence
        let paintabilityPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
        let labelPlanPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testGeometryRefinementStrategyFailsClosedOnEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let emptyContext = try makeConstructionContext(for: run)
        let emptyRegionModel = GenerationEngine3RegionModel(
            context: emptyContext,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        var collection = makeRefinementCollection(for: emptyRegionModel)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: emptyRegionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Region Model")
        }

        XCTAssertEqual(error.domain, .geometryRefinement)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    func testPrimaryGeometryRefinementFailsClosedOnEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)

        let emptyStrategy = GenerationEngine3GeometryRefinementStrategy(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain"),
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            constructionConfidence: regionModel.constructionConfidence,
            constructionState: regionModel.constructionState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: emptyStrategy,
            regionModel: regionModel,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    func testSecondaryGeometryRefinementFailsClosedWithoutPrimaryAndLeavesCollectionUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain")

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let countBefore = collection.count
        let emptyPrimary = GenerationEngine3PrimaryGeometryRefinement(
            sourceIdentity: regionModel.context.sourceIdentity,
            constructionPassIdentity: regionModel.context.constructionPassIdentity,
            refinementPassIdentity: refinementPass,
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
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countBefore)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    func testSecondaryGeometryRefinementFailsClosedWithoutSecondarySupportLeavingPrimaryIntact() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let regionModel = try makeRegionModel(
            for: run,
            includePrimarySupport: true,
            includeSecondarySupport: false
        )
        var collection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain")

        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryGeometryRefiner.refine(
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .refined(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let countBefore = collection.count

        let result = try GenerationEngine3SecondaryGeometryRefiner.refine(
            primary: primary,
            strategy: strategy,
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when Region Model lacks secondary support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countBefore)
        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        assertLifecycleRemainsAdmitted(run)
    }

    func testRefinedGeometryAssemblyFailsClosedOnMismatchedRefinementPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(
            refinementPassID: "refinement-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: pipeline.decisionCollection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched refinement pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    func testRefinedGeometryAssemblyFailsClosedWhenRefinementLineagesIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain")

        // Strategy only — Primary / Secondary lineages missing.
        let strategyResult = try GenerationEngine3GeometryRefinementStrategist.strategise(
            regionModel: regionModel,
            refinementPassIdentity: refinementPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(strategyResult.isStrategised)

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: refinementPass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection when Geometry Refinement lineages are incomplete")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    func testRefinedGeometryAssemblyFailsClosedOnMismatchedDescriptorLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let regionModel = try makeRegionModel(for: run)
        var collection = makeRefinementCollection(for: regionModel)
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("unclassified"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "notAGeometryRefinementSubsystem.form:token",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )

        let result = try GenerationEngine3RefinedGeometryAssembler.assemble(
            collection: collection,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-gr-domain"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched descriptor lineage")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    // MARK: - Downstream boundary

    func testEvaluationReadyExposesOnlyGeometryRefinementAuthoritativeOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(pipeline.assembly.refinementState, .evaluationReady)
        XCTAssertFalse(pipeline.assembly.refinedGeometry.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.refinementConfidence,
            pipeline.assembly.refinedGeometry.refinementConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        // evaluationReady means Geometry Refinement completed for Paintability Evaluation —
        // not paintability validated, quality validated, or published.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        assertLifecycleRemainsAdmitted(run)

        // Downstream boundary surface: refined geometry, decisions, confidence, provenance, diagnostics.
        XCTAssertEqual(GenerationEngine3RefinedGeometry.owningDomain, .geometryRefinement)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(
            pipeline.assembly.constructionPassIdentity,
            pipeline.regionModel.context.constructionPassIdentity
        )
        XCTAssertFalse(run.diagnostics.filter { $0.domain == .geometryRefinement }.isEmpty)
    }

    // MARK: - Regression coverage E3.25 – E3.29

    func testRegressionE325RefinedGeometryFramework() throws {
        let context = try GenerationEngine3GeometryRefinementDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-e325"),
                runIdentity: GenerationEngine3RunIdentity("run-e325"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-e325"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-e325")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-e325"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e325"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e325")
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("framework.geometryForm"),
            category: .geometryForm,
            confidence: .moderate,
            descriptor: "primaryGeometryRefinement.primaryGeometryForm:framework",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )

        let refined = try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: .moderate,
            refinementState: .evaluationReady
        )

        XCTAssertEqual(decision.category, .geometryForm)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(
            decision.sourceRegionConstructionDecisionIdentifier,
            GenerationEngine3RegionConstructionDecisionIdentifier("construction.primary.0")
        )
        XCTAssertEqual(refined.decisionCount, 1)
        XCTAssertEqual(refined.kinds, [.geometryForm])
        XCTAssertTrue(
            refined.preservesRegionModelLineage(
                of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e325")
            )
        )
    }

    func testRegressionE326GeometryRefinementStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(
            reference: "e326",
            constructionPassID: "construction-pass-e326",
            refinementPassID: "refinement-pass-e326",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("geometryRefinementStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourceRegionConstructionDecisionIdentifier != nil
            }
        )
        XCTAssertEqual(
            GenerationEngine3GeometryRefinementStrategyKind.allCases,
            [
                .refinementSequencing,
                .refinementPriority,
                .refinementOrder,
                .refinedGeometryReadiness,
                .refinementConfidence,
            ]
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
    }

    func testRegressionE327PrimaryGeometryRefinement() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(
            reference: "e327",
            constructionPassID: "construction-pass-e327",
            refinementPassID: "refinement-pass-e327",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryGeometryRefinement.")
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy { decision in
                decision.decision.category == .geometryForm
                    || decision.decision.category == .refinementPriority
                    || decision.decision.category == .confidence
            }
        )
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
    }

    func testRegressionE328SecondaryGeometryRefinement() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(
            reference: "e328",
            constructionPassID: "construction-pass-e328",
            refinementPassID: "refinement-pass-e328",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryGeometryRefinement.")
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy { decision in
                decision.decision.category == .boundaryQuality
                    || decision.decision.category == .refinementPriority
                    || decision.decision.category == .confidence
            }
        )
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    func testRegressionE329RefinedGeometryAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(
            reference: "e329",
            constructionPassID: "construction-pass-e329",
            refinementPassID: "refinement-pass-e329",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3RefinedGeometryAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3RefinedGeometryAssemblyLineageKind.geometryRefinementDomainLineages
        )
        XCTAssertFalse(pipeline.assembly.refinedGeometry.isEmpty)
        XCTAssertEqual(pipeline.assembly.refinementState, .evaluationReady)
        XCTAssertEqual(
            pipeline.assembly.refinementConfidence,
            pipeline.assembly.refinedGeometry.refinementConfidence
        )
        // Assembly does not create decisions — same identifiers as the collection.
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostRefinementFacetsAbsent(on: run)
    }

    // MARK: - Geometry Refinement domain bindings

    func testGeometryRefinementDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulGeometryRefinement(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0.decision)
                    == .geometryRefinementStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0.decision)
                    == .primaryGeometryRefinement
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3RefinedGeometryAssemblyLineageKind.classifying($0.decision)
                    == .secondaryGeometryRefinement
            }
        )
    }
}
