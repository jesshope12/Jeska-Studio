//
//  GenerationEngine3RegionConstructionDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.9.6 — Region Construction domain validation.
//
//  Proves the implemented Region Construction pipeline (I3.9.1–I3.9.5)
//  satisfies REGION_CONSTRUCTION_ARCHITECTURE.md. No Geometry Refinement,
//  Paintability Evaluation, Quality Validation, Annotation, Publication, or
//  generation behaviour is exercised. No new Region Construction functionality
//  is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3RegionConstructionDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-rc-domain",
        artworkID: String = "artwork-rc-domain",
        configID: String = "config-rc-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-rc-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "rc-domain-source"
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
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    private func makeAuthoringContext(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-rc-domain",
        planningPassID: String = "planning-pass-rc-domain"
    ) throws -> GenerationEngine3AuthoringDecisionContext {
        try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
    }

    private func makeRepresentation(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-rc-domain",
        planningPassID: String = "planning-pass-rc-domain",
        authoringConfidence: GenerationEngine3AuthoringConfidence = .strong,
        authoringState: GenerationEngine3AuthoringState = .constructionReady
    ) throws -> GenerationEngine3ArtworkRepresentation {
        let context = try makeAuthoringContext(
            for: run,
            authoringPassID: authoringPassID,
            planningPassID: planningPassID
        )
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

        return try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: authoringConfidence,
            authoringState: authoringState
        )
    }

    private func makeConstructionCollection(
        for representation: GenerationEngine3ArtworkRepresentation,
        constructionPassID: String = "construction-pass-rc-domain"
    ) -> GenerationEngine3RegionConstructionDecisionCollection {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: representation.context,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        return GenerationEngine3RegionConstructionDecisionCollection(context: context)
    }

    /// Full Region Construction pipeline through Region Model Assembly.
    private func runSuccessfulRegionConstruction(
        reference: String = "rc-domain-source",
        authoringPassID: String = "authoring-pass-rc-domain",
        planningPassID: String = "planning-pass-rc-domain",
        constructionPassID: String = "construction-pass-rc-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        sourceIdentity: GenerationEngine3SourceIdentity,
        representation: GenerationEngine3ArtworkRepresentation,
        decisionCollection: GenerationEngine3RegionConstructionDecisionCollection,
        strategy: GenerationEngine3ConstructionStrategy,
        primary: GenerationEngine3PrimaryRegionConstruction,
        secondary: GenerationEngine3SecondaryRegionConstruction,
        assembly: GenerationEngine3RegionModelAssembly
    ) {
        let sourceIdentity: GenerationEngine3SourceIdentity
        if run.lifecycleStage == .sourced {
            sourceIdentity = try admit(&run, diagnostics: &diagnostics, reference: reference)
        } else {
            sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        }

        let representation = try makeRepresentation(
            for: run,
            authoringPassID: authoringPassID,
            planningPassID: planningPassID
        )
        var collection = makeConstructionCollection(
            for: representation,
            constructionPassID: constructionPassID
        )
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity(constructionPassID)

        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction domain validation expected Construction Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryRegionConstructor.construct(
            strategy: strategy,
            representation: representation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .constructed(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction domain validation expected Primary Region Construction success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryRegionConstructor.construct(
            primary: primary,
            strategy: strategy,
            representation: representation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .constructed(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction domain validation expected Secondary Region Construction success."
            )
        }

        let assemblyResult = try GenerationEngine3RegionModelAssembler.assemble(
            collection: collection,
            constructionPassIdentity: constructionPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .regionConstruction,
                kind: .contractUnmet,
                detail: "Region Construction domain validation expected Region Model Assembly success."
            )
        }

        return (sourceIdentity, representation, collection, strategy, primary, secondary, assembly)
    }

    private func assertPostConstructionFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // I3.9.x organises Region Construction Decisions into a working Region
        // Model without writing CAM facets or advancing lifecycle.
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
                "Facet \(slot.rawValue) must remain absent after Region Construction I3.9.x.",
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

    // MARK: - Full Region Construction pipeline

    func testSuccessfulRegionConstructionPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulRegionConstruction(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostConstructionFacetsAbsent(on: run)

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
            GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups
        )
    }

    // MARK: - Region Model Framework integrity (I3.9.1)

    func testRegionModelFrameworkInvariants() throws {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3RegionConstructionDecision.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionConstructionDecisionCollection.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionConstructionDecisionContext.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionModel.owningDomain, .regionConstruction)

        XCTAssertEqual(
            GenerationEngine3RegionConstructionDecisionCategory.allCases,
            [
                .regionIdentity,
                .structuralRelationship,
                .boundaryParticipation,
                .paletteRealisation,
                .constructionPriority,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3RegionConstructionConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3RegionConstructionState.allCases,
            [.incomplete, .coherent, .refinementReady, .invalidated]
        )

        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("framework.regionIdentity"),
            category: .regionIdentity,
            confidence: .moderate,
            descriptor: "primaryRegionConstruction.primaryRegionCreation:framework",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.structural.0"
            )
        )

        let model = try GenerationEngine3RegionModel(
            context: context,
            decisions: collection,
            constructionConfidence: .moderate,
            constructionState: .refinementReady
        )

        XCTAssertEqual(decision.category, .regionIdentity)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(model.decisionCount, 1)
        XCTAssertTrue(
            model.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw")
            )
        )
        XCTAssertTrue(
            model.belongs(
                to: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw")
            )
        )
    }

    func testRegionConstructionDecisionIdentityCategoriesContextAndConfidence() throws {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id")
        )

        let identifierA = GenerationEngine3RegionConstructionDecisionIdentifier("decision-a")
        let identifierB = GenerationEngine3RegionConstructionDecisionIdentifier("decision-b")
        XCTAssertNotEqual(identifierA, identifierB)
        XCTAssertEqual(identifierA, GenerationEngine3RegionConstructionDecisionIdentifier("decision-a"))

        let passA = GenerationEngine3RegionConstructionPassIdentity("pass-a")
        let passB = GenerationEngine3RegionConstructionPassIdentity("pass-b")
        XCTAssertNotEqual(passA, passB)

        let decision = GenerationEngine3RegionConstructionDecision(
            identifier: identifierA,
            category: .constructionPriority,
            confidence: .strong,
            context: context,
            ordinal: 3,
            descriptor: "constructionStrategy.constructionPriority:detail:token",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.2"
            )
        )

        XCTAssertEqual(decision.identifier, identifierA)
        XCTAssertEqual(decision.category, .constructionPriority)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertTrue(decision.context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-id")))
        XCTAssertTrue(decision.context.isLinked(to: GenerationEngine3SourceIdentity("source-id")))
        XCTAssertTrue(
            decision.context.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id")
            )
        )
        XCTAssertTrue(
            decision.context.belongs(
                to: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id")
            )
        )
        XCTAssertEqual(
            decision.sourceAuthoringDecisionIdentifier,
            GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.2")
        )

        // Context from authoring context preserves representation pass lineage.
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-id"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id")
        )
        let fromAuthoring = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-id")
        )
        XCTAssertEqual(fromAuthoring, context)
    }

    func testRegionConstructionDecisionCollectionOrdersDeterministically() throws {
        let context = GenerationEngine3RegionConstructionDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-order"),
            runIdentity: GenerationEngine3RunIdentity("run-order"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-order"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-order"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-order"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-order")
        )

        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3RegionConstructionDecision(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("z-late"),
                category: .regionIdentity,
                confidence: .strong,
                context: context,
                ordinal: 2,
                descriptor: "secondaryRegionConstruction.secondaryRegionCreation:z",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a.detail.0")
            )
        )
        try collection.append(
            GenerationEngine3RegionConstructionDecision(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("a-early"),
                category: .constructionPriority,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "constructionStrategy.constructionPriority:a",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a.strategy.0")
            )
        )
        try collection.append(
            GenerationEngine3RegionConstructionDecision(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("b-mid"),
                category: .regionIdentity,
                confidence: .moderate,
                context: context,
                ordinal: 1,
                descriptor: "primaryRegionConstruction.primaryRegionCreation:b",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a.structural.0")
            )
        )

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3RegionConstructionDecisionIdentifier("a-early"),
                GenerationEngine3RegionConstructionDecisionIdentifier("b-mid"),
                GenerationEngine3RegionConstructionDecisionIdentifier("z-late"),
            ]
        )
        XCTAssertEqual(collection.ordered, collection.ordered.sorted())
    }

    // MARK: - Ownership boundaries

    func testRegionConstructionOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3ConstructionStrategist.domain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3PrimaryRegionConstructor.domain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3SecondaryRegionConstructor.domain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionModelAssembler.domain, .regionConstruction)

        XCTAssertEqual(GenerationEngine3ConstructionStrategy.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3PrimaryRegionConstruction.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3SecondaryRegionConstruction.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3RegionModelAssembly.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3ConstructionStrategyDecision.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3PrimaryRegionConstructionDecision.owningDomain, .regionConstruction)
        XCTAssertEqual(GenerationEngine3SecondaryRegionConstructionDecision.owningDomain, .regionConstruction)

        // Region Construction may write owned structural facets; must not write
        // upstream interpretive / planning facets or later evaluative facets.
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: .regionDesign, by: .regionConstruction)
        )
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: .paletteDesign, by: .regionConstruction)
        )
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: .geometry, by: .regionConstruction)
        )

        let forbidden: [GenerationEngine3FacetSlot] = [
            .sourceIdentity,
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paintabilityFindings,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .regionConstruction),
                "Region Construction must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .regionDesign),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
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
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProduceGeometryPaintabilityOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulRegionConstruction(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.assembly.regionModel.groups.isEmpty)
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy { decision in
                GenerationEngine3RegionConstructionDecisionCategory.allCases.contains(decision.category)
            }
        )
        XCTAssertEqual(
            Set(pipeline.assembly.kinds),
            Set(GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups)
        )

        // Region Construction I3.9.x must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostConstructionFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        // Descriptor lineage stays inside Region Construction subsystems.
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.contains("geometryRefinement"))
            XCTAssertFalse(decision.descriptor.contains("paintability"))
            XCTAssertFalse(decision.descriptor.contains("qualityValidation"))
            XCTAssertFalse(decision.descriptor.contains("publication"))
            XCTAssertFalse(decision.descriptor.contains("labelPlanning"))
            let classified = GenerationEngine3RegionModelGroupKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Provenance preservation

    func testRegionConstructionPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulRegionConstruction(
            reference: "prov-source",
            authoringPassID: "authoring-pass-prov",
            planningPassID: "planning-pass-prov",
            constructionPassID: "construction-pass-prov",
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
        XCTAssertEqual(pipeline.assembly.regionModel.context, expectedContext)
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                decision.context.belongs(
                    to: GenerationEngine3RegionConstructionPassIdentity("construction-pass-prov")
                )
            )
            XCTAssertTrue(
                decision.context.preservesArtworkRepresentationLineage(
                    of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-prov")
                )
            )
        }
    }

    // MARK: - Region Construction Decision & Artwork Representation lineage

    func testRegionConstructionDecisionsPreserveRepresentationAndStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
        let pipeline = try runSuccessfulRegionConstruction(
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            into: &run,
            diagnostics: &diagnostics
        )

        let representationIDs = Set(pipeline.representation.orderedDecisions.map(\.identifier))
        XCTAssertTrue(
            pipeline.assembly.regionModel.preservesArtworkRepresentationLineage(of: authoringPass)
        )
        XCTAssertEqual(pipeline.assembly.authoringPassIdentity, authoringPass)

        for decision in pipeline.assembly.orderedDecisions {
            let sourceAuthoring = try XCTUnwrap(decision.sourceAuthoringDecisionIdentifier)
            XCTAssertTrue(representationIDs.contains(sourceAuthoring))
            XCTAssertTrue(decision.context.preservesArtworkRepresentationLineage(of: authoringPass))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourceAuthoringDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourceAuthoringDecisionIdentifier)
        }
    }

    // MARK: - Region Model integrity & grouping

    func testRegionModelAssemblyGroupsAndOrdersConstructionDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .constructionStrategy,
                .primaryRegionConstruction,
                .secondaryRegionConstruction,
            ]
        )
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups
        )

        for group in pipeline.assembly.regionModel.groups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3RegionModelGroupKind.classifying(decision),
                    group.kind
                )
            }
        }

        var cursor = 0
        for group in pipeline.assembly.regionModel.groups {
            let slice = Array(
                pipeline.assembly.orderedDecisions[cursor..<(cursor + group.count)]
            )
            XCTAssertEqual(slice.map(\.identifier), group.decisions.map(\.identifier))
            cursor += group.count
        }
        XCTAssertEqual(cursor, pipeline.assembly.decisionCount)
    }

    func testAggregateRegionConstructionConfidenceIsWeakestDecisionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3RegionModelAssemblyPolicy.constructionConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.constructionConfidence, expected)
        XCTAssertEqual(pipeline.assembly.regionModel.constructionConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.constructionState,
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: expected)
        )

        XCTAssertEqual(
            try GenerationEngine3RegionModelAssemblyPolicy.constructionConfidence(
                from: [
                    GenerationEngine3RegionConstructionDecision(
                        identifier: GenerationEngine3RegionConstructionDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "constructionStrategy.constructionConfidence:strong:token",
                        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a1")
                    ),
                    GenerationEngine3RegionConstructionDecision(
                        identifier: GenerationEngine3RegionConstructionDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryRegionConstruction.primaryConstructionConfidence:weak:token",
                        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a2")
                    ),
                    GenerationEngine3RegionConstructionDecision(
                        identifier: GenerationEngine3RegionConstructionDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 2,
                        descriptor: "secondaryRegionConstruction.secondaryConstructionConfidence:moderate:token",
                        sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier("a3")
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: .strong),
            .refinementReady
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: .moderate),
            .refinementReady
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3RegionModelAssemblyPolicy.constructionState(from: .conflicting),
            .incomplete
        )
    }

    // MARK: - Diagnostics consistency

    func testRegionConstructionPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulRegionConstruction(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let rcDiagnostics = run.diagnostics.filter { $0.domain == .regionConstruction }
        XCTAssertGreaterThanOrEqual(rcDiagnostics.count, 4)

        XCTAssertTrue(rcDiagnostics.contains { $0.detail.contains("Construction Strategy complete") })
        XCTAssertTrue(rcDiagnostics.contains { $0.detail.contains("Primary Region Construction complete") })
        XCTAssertTrue(rcDiagnostics.contains { $0.detail.contains("Secondary Region Construction complete") })
        XCTAssertTrue(rcDiagnostics.contains { $0.detail.contains("Region Model assembled") })
        XCTAssertTrue(rcDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(rcDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(rcDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Region Construction

    func testDeterministicRegionConstructionPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-rc", configID: "config-det-rc")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulRegionConstruction(
                reference: "deterministic-rc",
                authoringPassID: "authoring-pass-det-rc",
                planningPassID: "planning-pass-det-rc",
                constructionPassID: "construction-pass-det-rc",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return RegionConstructionDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                constructionConfidence: pipeline.assembly.constructionConfidence,
                constructionState: pipeline.assembly.constructionState,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                regionDesignPresence: run.canonicalArtwork.facetPresence(for: .regionDesign),
                geometryPresence: run.canonicalArtwork.facetPresence(for: .geometry),
                paintabilityPresence: run.canonicalArtwork.facetPresence(for: .paintabilityFindings),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness),
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Region Construction determinism checks.
    nonisolated private struct RegionConstructionDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3RegionConstructionDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3RegionConstructionDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3RegionConstructionDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3RegionModelGroupKind]
        let assemblyIdentifiers: [GenerationEngine3RegionConstructionDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3RegionConstructionDecisionCategory]
        let constructionConfidence: GenerationEngine3RegionConstructionConfidence
        let constructionState: GenerationEngine3RegionConstructionState
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let regionDesignPresence: GenerationEngine3FacetPresence
        let geometryPresence: GenerationEngine3FacetPresence
        let paintabilityPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
        let labelPlanPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testRegionConstructionFailsClosedOnMismatchedConstructionPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(
            constructionPassID: "construction-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: pipeline.decisionCollection,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched construction pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        assertLifecycleRemainsAdmitted(run)
        assertPostConstructionFacetsAbsent(on: run)
    }

    func testRegionModelAssemblyFailsClosedWhenConstructionDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let representation = try makeRepresentation(for: run)
        var collection = makeConstructionCollection(for: representation)
        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-rc-domain")

        // Strategy only — Primary / Secondary groups missing.
        let strategyResult = try GenerationEngine3ConstructionStrategist.strategise(
            representation: representation,
            constructionPassIdentity: constructionPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(strategyResult.isStrategised)

        let result = try GenerationEngine3RegionModelAssembler.assemble(
            collection: collection,
            constructionPassIdentity: constructionPass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection when Region Construction domain groups are incomplete")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostConstructionFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.9.1 – I3.9.5

    func testRegressionI391RegionModelFramework() throws {
        let context = try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i391"),
                runIdentity: GenerationEngine3RunIdentity("run-i391"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i391"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i391")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i391"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-i391"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-i391")
        )
        var collection = GenerationEngine3RegionConstructionDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("framework.constructionPriority"),
            category: .constructionPriority,
            confidence: .moderate,
            descriptor: "constructionStrategy.constructionPriority:preservation:framework",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.strategy.0"
            )
        )

        let model = try GenerationEngine3RegionModel(
            context: context,
            decisions: collection,
            constructionConfidence: .moderate,
            constructionState: .refinementReady
        )

        XCTAssertEqual(decision.category, .constructionPriority)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(
            decision.sourceAuthoringDecisionIdentifier,
            GenerationEngine3AuthoringDecisionIdentifier("authoring.strategy.0")
        )
        XCTAssertEqual(model.decisionCount, 1)
        XCTAssertEqual(model.kinds, [.constructionStrategy])
        XCTAssertTrue(
            model.preservesArtworkRepresentationLineage(
                of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-i391")
            )
        )
    }

    func testRegressionI392ConstructionStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(
            reference: "i392",
            authoringPassID: "authoring-pass-i392",
            constructionPassID: "construction-pass-i392",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("constructionStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourceAuthoringDecisionIdentifier != nil
            }
        )
        XCTAssertEqual(
            GenerationEngine3ConstructionStrategyKind.allCases,
            [
                .constructionSequencing,
                .constructionPriority,
                .constructionOrder,
                .regionModelReadiness,
                .constructionConfidence,
            ]
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
    }

    func testRegressionI393PrimaryRegionConstruction() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(
            reference: "i393",
            authoringPassID: "authoring-pass-i393",
            constructionPassID: "construction-pass-i393",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryRegionConstruction.")
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy { decision in
                decision.decision.category == .regionIdentity
                    || decision.decision.category == .constructionPriority
                    || decision.decision.category == .confidence
            }
        )
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
    }

    func testRegressionI394SecondaryRegionConstruction() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(
            reference: "i394",
            authoringPassID: "authoring-pass-i394",
            constructionPassID: "construction-pass-i394",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryRegionConstruction.")
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy { decision in
                decision.decision.category == .regionIdentity
                    || decision.decision.category == .constructionPriority
                    || decision.decision.category == .confidence
            }
        )
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    func testRegressionI395RegionModelAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(
            reference: "i395",
            authoringPassID: "authoring-pass-i395",
            constructionPassID: "construction-pass-i395",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3RegionModelAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3RegionModelGroupKind.regionConstructionDomainGroups
        )
        XCTAssertFalse(pipeline.assembly.regionModel.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.constructionConfidence,
            pipeline.assembly.regionModel.constructionConfidence
        )
        // Assembly does not create decisions — same identifiers as the collection.
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostConstructionFacetsAbsent(on: run)
    }

    // MARK: - Construction domain bindings

    func testRegionConstructionDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulRegionConstruction(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3RegionModelGroupKind.classifying($0.decision)
                    == .constructionStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3RegionModelGroupKind.classifying($0.decision)
                    == .primaryRegionConstruction
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3RegionModelGroupKind.classifying($0.decision)
                    == .secondaryRegionConstruction
            }
        )
    }
}
