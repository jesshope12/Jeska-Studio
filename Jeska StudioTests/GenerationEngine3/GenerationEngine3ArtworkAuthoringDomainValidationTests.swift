//
//  GenerationEngine3ArtworkAuthoringDomainValidationTests.swift
//  Jeska StudioTests
//
//  I3.8.6 — Artwork Authoring domain validation.
//
//  Proves the implemented Artwork Authoring pipeline (I3.8.1–I3.8.5)
//  satisfies ARTWORK_AUTHORING_ARCHITECTURE.md. No Region Construction,
//  Geometry Refinement, Paintability, Quality Validation, Annotation,
//  Publication, or generation behaviour is exercised. No new Artwork
//  Authoring functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3ArtworkAuthoringDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-aa-domain",
        artworkID: String = "artwork-aa-domain",
        configID: String = "config-aa-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-aa-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "aa-domain-source"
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
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Artwork Authoring domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    private func makePlanningContext(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-aa-domain",
        interpretationPassID: String = "interpretation-pass-aa-domain"
    ) throws -> GenerationEngine3PlanningDecisionContext {
        try GenerationEngine3PlanningDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                interpretationPassID
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(planningPassID)
        )
    }

    private func makePlan(
        for run: GenerationEngine3Run,
        planningPassID: String = "planning-pass-aa-domain",
        interpretationPassID: String = "interpretation-pass-aa-domain",
        planningConfidence: GenerationEngine3PlanningConfidence = .strong,
        categories: [GenerationEngine3PlanningDecisionCategory] = [
            .preservation,
            .simplification,
            .detail,
            .regionDensity,
        ]
    ) throws -> GenerationEngine3ArtworkPlan {
        let context = try makePlanningContext(
            for: run,
            planningPassID: planningPassID,
            interpretationPassID: interpretationPassID
        )
        var collection = GenerationEngine3PlanningDecisionCollection(context: context)

        for (index, category) in categories.enumerated() {
            try collection.record(
                identifier: GenerationEngine3PlanningDecisionIdentifier(
                    "planning.\(category.rawValue).\(index)"
                ),
                category: category,
                confidence: index == 0 ? .strong : .moderate,
                descriptor: "planning.\(category.rawValue):token-\(index)",
                sourceFindingIdentifier: GenerationEngine3ArtisticFindingIdentifier(
                    "finding.\(category.rawValue).\(index)"
                )
            )
        }

        return try GenerationEngine3ArtworkPlan(
            context: context,
            decisions: collection,
            planningConfidence: planningConfidence
        )
    }

    private func makeAuthoringCollection(
        for plan: GenerationEngine3ArtworkPlan,
        authoringPassID: String = "authoring-pass-aa-domain"
    ) -> GenerationEngine3AuthoringDecisionCollection {
        let context = GenerationEngine3AuthoringDecisionContext(
            planningContext: plan.context,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
        )
        return GenerationEngine3AuthoringDecisionCollection(context: context)
    }

    /// Full Artwork Authoring pipeline through Representation Assembly.
    private func runSuccessfulArtworkAuthoring(
        reference: String = "aa-domain-source",
        planningPassID: String = "planning-pass-aa-domain",
        interpretationPassID: String = "interpretation-pass-aa-domain",
        authoringPassID: String = "authoring-pass-aa-domain",
        planningConfidence: GenerationEngine3PlanningConfidence = .strong,
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        sourceIdentity: GenerationEngine3SourceIdentity,
        plan: GenerationEngine3ArtworkPlan,
        decisionCollection: GenerationEngine3AuthoringDecisionCollection,
        strategy: GenerationEngine3AuthoringStrategy,
        structural: GenerationEngine3StructuralAuthoring,
        detail: GenerationEngine3DetailAuthoring,
        assembly: GenerationEngine3RepresentationAssembly
    ) {
        let sourceIdentity: GenerationEngine3SourceIdentity
        if run.lifecycleStage == .sourced {
            sourceIdentity = try admit(&run, diagnostics: &diagnostics, reference: reference)
        } else {
            sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        }

        let plan = try makePlan(
            for: run,
            planningPassID: planningPassID,
            interpretationPassID: interpretationPassID,
            planningConfidence: planningConfidence
        )
        var collection = makeAuthoringCollection(for: plan, authoringPassID: authoringPassID)
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)

        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Artwork Authoring domain validation expected Authoring Strategy success."
            )
        }

        let structuralResult = try GenerationEngine3StructuralAuthor.author(
            strategy: strategy,
            plan: plan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .authored(structural) = structuralResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Artwork Authoring domain validation expected Structural Authoring success."
            )
        }

        let detailResult = try GenerationEngine3DetailAuthor.author(
            structural: structural,
            strategy: strategy,
            plan: plan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .authored(detail) = detailResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Artwork Authoring domain validation expected Detail Authoring success."
            )
        }

        let assemblyResult = try GenerationEngine3RepresentationAssembler.assemble(
            collection: collection,
            authoringPassIdentity: authoringPass,
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .artworkAuthoring,
                kind: .contractUnmet,
                detail: "Artwork Authoring domain validation expected Representation Assembly success."
            )
        }

        return (sourceIdentity, plan, collection, strategy, structural, detail, assembly)
    }

    private func assertPostAuthoringFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // Artwork Authoring organises Authoring Decisions into Representation
        // values without writing CAM facets or advancing lifecycle (I3.8.x contract).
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
                "Facet \(slot.rawValue) must remain absent after Artwork Authoring.",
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

    // MARK: - Full Artwork Authoring pipeline

    func testSuccessfulArtworkAuthoringPipelineCompletesWithoutAdvancingLifecycle() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulArtworkAuthoring(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostAuthoringFacetsAbsent(on: run)

        XCTAssertEqual(pipeline.strategy.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.structural.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.detail.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)

        XCTAssertEqual(
            pipeline.decisionCollection.count,
            pipeline.strategy.count
                + pipeline.structural.count
                + pipeline.detail.count
        )
        XCTAssertEqual(pipeline.assembly.decisionCount, pipeline.decisionCollection.count)
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups
        )
    }

    // MARK: - Artwork Representation Framework integrity (I3.8.1)

    func testArtworkRepresentationFrameworkInvariants() throws {
        let context = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-fw"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3AuthoringDecision.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3AuthoringDecisionCollection.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3AuthoringDecisionContext.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3ArtworkRepresentation.owningDomain, .artworkAuthoring)

        XCTAssertEqual(
            GenerationEngine3AuthoringDecisionCategory.allCases,
            [
                .preservation,
                .simplification,
                .detail,
                .regionDensity,
                .executionPriority,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3AuthoringState.allCases,
            [.incomplete, .coherent, .constructionReady, .invalidated]
        )

        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("framework.preservation"),
            category: .preservation,
            confidence: .moderate,
            descriptor: "structuralAuthoring.structuralExecution:preservation:framework",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                "planning.preservation.0"
            )
        )

        let representation = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: .moderate,
            authoringState: .constructionReady
        )

        XCTAssertEqual(decision.category, .preservation)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(representation.decisionCount, 1)
        XCTAssertTrue(
            representation.preservesArtworkPlanLineage(
                of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-fw")
            )
        )
        XCTAssertTrue(
            representation.belongs(
                to: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-fw")
            )
        )
    }

    func testAuthoringDecisionIdentityCategoriesContextAndConfidence() throws {
        let context = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
            runIdentity: GenerationEngine3RunIdentity("run-id"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-id"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-id"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id")
        )

        let identifierA = GenerationEngine3AuthoringDecisionIdentifier("decision-a")
        let identifierB = GenerationEngine3AuthoringDecisionIdentifier("decision-b")
        XCTAssertNotEqual(identifierA, identifierB)
        XCTAssertEqual(identifierA, GenerationEngine3AuthoringDecisionIdentifier("decision-a"))

        let passA = GenerationEngine3ArtworkAuthoringPassIdentity("pass-a")
        let passB = GenerationEngine3ArtworkAuthoringPassIdentity("pass-b")
        XCTAssertNotEqual(passA, passB)

        let decision = GenerationEngine3AuthoringDecision(
            identifier: identifierA,
            category: .executionPriority,
            confidence: .strong,
            context: context,
            ordinal: 3,
            descriptor: "authoringStrategy.executionPriority:detail:token",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                "planning.detail.2"
            )
        )

        XCTAssertEqual(decision.identifier, identifierA)
        XCTAssertEqual(decision.category, .executionPriority)
        XCTAssertEqual(decision.confidence, .strong)
        XCTAssertEqual(decision.ordinal, 3)
        XCTAssertTrue(decision.context.isOwnedBy(runIdentity: GenerationEngine3RunIdentity("run-id")))
        XCTAssertTrue(decision.context.isLinked(to: GenerationEngine3SourceIdentity("source-id")))
        XCTAssertTrue(
            decision.context.preservesArtworkPlanLineage(
                of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-id")
            )
        )
        XCTAssertTrue(decision.context.belongs(to: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id")))
        XCTAssertEqual(
            decision.sourcePlanningDecisionIdentifier,
            GenerationEngine3PlanningDecisionIdentifier("planning.detail.2")
        )

        // Context from planning context preserves plan pass lineage.
        let planningContext = try GenerationEngine3PlanningDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-id"),
                runIdentity: GenerationEngine3RunIdentity("run-id"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-id"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-id")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-id"),
            interpretationPassIdentity: GenerationEngine3ArtisticInterpretationPassIdentity(
                "interpretation-pass-id"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-id")
        )
        let fromPlanning = GenerationEngine3AuthoringDecisionContext(
            planningContext: planningContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-id")
        )
        XCTAssertEqual(fromPlanning, context)
    }

    func testAuthoringDecisionCollectionOrdersDeterministically() throws {
        let context = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-order"),
            runIdentity: GenerationEngine3RunIdentity("run-order"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-order"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-order"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-order"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-order")
        )

        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        try collection.append(
            GenerationEngine3AuthoringDecision(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("z-late"),
                category: .detail,
                confidence: .strong,
                context: context,
                ordinal: 2,
                descriptor: "detailAuthoring.detailExecution:detail:z"
            )
        )
        try collection.append(
            GenerationEngine3AuthoringDecision(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("a-early"),
                category: .preservation,
                confidence: .strong,
                context: context,
                ordinal: 0,
                descriptor: "structuralAuthoring.structuralExecution:preservation:a"
            )
        )
        try collection.append(
            GenerationEngine3AuthoringDecision(
                identifier: GenerationEngine3AuthoringDecisionIdentifier("b-mid"),
                category: .executionPriority,
                confidence: .moderate,
                context: context,
                ordinal: 1,
                descriptor: "authoringStrategy.executionPriority:simplification:b"
            )
        )

        XCTAssertEqual(
            collection.ordered.map(\.identifier),
            [
                GenerationEngine3AuthoringDecisionIdentifier("a-early"),
                GenerationEngine3AuthoringDecisionIdentifier("b-mid"),
                GenerationEngine3AuthoringDecisionIdentifier("z-late"),
            ]
        )
        XCTAssertEqual(collection.ordered, collection.ordered.sorted())
    }

    // MARK: - Ownership boundaries

    func testArtworkAuthoringOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3AuthoringStrategist.domain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3StructuralAuthor.domain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3DetailAuthor.domain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3RepresentationAssembler.domain, .artworkAuthoring)

        XCTAssertEqual(GenerationEngine3AuthoringStrategy.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3StructuralAuthoring.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3DetailAuthoring.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3RepresentationAssembly.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3AuthoringStrategyDecision.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3StructuralAuthoringDecision.owningDomain, .artworkAuthoring)
        XCTAssertEqual(GenerationEngine3DetailAuthoringDecision.owningDomain, .artworkAuthoring)

        // Artwork Authoring owns working Representation / Decisions; it must not
        // write CAM facets (including Artwork Plan and later construction facets).
        for slot in GenerationEngine3FacetSlot.allCases {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                    slot: slot,
                    by: .artworkAuthoring
                ),
                "Artwork Authoring must not write facet \(slot.rawValue)."
            )
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.writers(for: slot).contains(.artworkAuthoring),
                "Artwork Authoring must not be a writer for facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .artworkPlan),
            [.artworkPlanning]
        )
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
    }

    // MARK: - Non-production of later-domain artefacts

    func testPipelineDoesNotProduceRegionsGeometryPaintabilityOrFacetWrites() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulArtworkAuthoring(
            into: &run,
            diagnostics: &diagnostics
        )

        // Assembly organises Authoring Decisions into a representation — not regions.
        XCTAssertFalse(pipeline.assembly.representation.groups.isEmpty)
        XCTAssertTrue(
            pipeline.assembly.orderedDecisions.allSatisfy { decision in
                GenerationEngine3AuthoringDecisionCategory.allCases.contains(decision.category)
            }
        )
        XCTAssertEqual(
            Set(pipeline.assembly.kinds),
            Set(GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups)
        )

        // Artwork Authoring must not mutate CAM facets, identity, or provenance.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostAuthoringFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        XCTAssertEqual(run.canonicalArtwork.artworkPlan.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.artisticIntent.presence, .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paletteDesign), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        // Descriptor lineage stays inside authoring subsystems — never region/geometry tokens.
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.contains("regionConstruction"))
            XCTAssertFalse(decision.descriptor.contains("geometryRefinement"))
            XCTAssertFalse(decision.descriptor.contains("paintability"))
            XCTAssertFalse(decision.descriptor.contains("qualityValidation"))
            XCTAssertFalse(decision.descriptor.contains("publication"))
        }
    }

    // MARK: - Provenance preservation

    func testArtworkAuthoringPreservesProvenanceAcrossPipeline() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulArtworkAuthoring(
            reference: "prov-source",
            planningPassID: "planning-pass-prov",
            interpretationPassID: "interpretation-pass-prov",
            authoringPassID: "authoring-pass-prov",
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
        XCTAssertEqual(pipeline.assembly.representation.context, expectedContext)
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(
                decision.context.belongs(
                    to: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-prov")
                )
            )
            XCTAssertTrue(
                decision.context.preservesArtworkPlanLineage(
                    of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-prov")
                )
            )
        }
    }

    // MARK: - Authoring Decision & Artwork Plan lineage

    func testAuthoringDecisionsPreserveArtworkPlanAndStrategyLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let planningPass = GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-lineage")
        let pipeline = try runSuccessfulArtworkAuthoring(
            planningPassID: "planning-pass-lineage",
            authoringPassID: "authoring-pass-lineage",
            into: &run,
            diagnostics: &diagnostics
        )

        let planIDs = Set(pipeline.plan.orderedDecisions.map(\.identifier))
        XCTAssertTrue(pipeline.assembly.representation.preservesArtworkPlanLineage(of: planningPass))
        XCTAssertEqual(pipeline.assembly.planningPassIdentity, planningPass)

        for decision in pipeline.assembly.orderedDecisions {
            let sourcePlanning = try XCTUnwrap(decision.sourcePlanningDecisionIdentifier)
            XCTAssertTrue(planIDs.contains(sourcePlanning))
            XCTAssertTrue(decision.context.preservesArtworkPlanLineage(of: planningPass))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for structural in pipeline.structural.structuralDecisions {
            XCTAssertTrue(strategyIDs.contains(structural.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(structural.decision.sourcePlanningDecisionIdentifier)
        }

        let structuralIDs = Set(pipeline.structural.structuralDecisions.map(\.identifier))
        for detail in pipeline.detail.detailDecisions {
            XCTAssertTrue(strategyIDs.contains(detail.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(structuralIDs.contains(detail.sourceStructuralDecisionIdentifier))
            XCTAssertNotNil(detail.decision.sourcePlanningDecisionIdentifier)
        }
    }

    // MARK: - Artwork Representation integrity & grouping

    func testRepresentationAssemblyGroupsAndOrdersAuthoringDomains() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .authoringStrategy,
                .structuralAuthoring,
                .detailAuthoring,
            ]
        )
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups
        )

        for group in pipeline.assembly.representation.groups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3ArtworkRepresentationGroupKind.classifying(decision),
                    group.kind
                )
            }
        }

        // Flattened ordered decisions preserve group-then-decision order.
        var cursor = 0
        for group in pipeline.assembly.representation.groups {
            let slice = Array(
                pipeline.assembly.orderedDecisions[cursor..<(cursor + group.count)]
            )
            XCTAssertEqual(slice.map(\.identifier), group.decisions.map(\.identifier))
            cursor += group.count
        }
        XCTAssertEqual(cursor, pipeline.assembly.decisionCount)
    }

    func testAggregateAuthoringConfidenceIsWeakestDecisionConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3RepresentationAssemblyPolicy.authoringConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.authoringConfidence, expected)
        XCTAssertEqual(pipeline.assembly.representation.authoringConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.authoringState,
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: expected)
        )

        // Explicit weakness aggregation contract.
        XCTAssertEqual(
            try GenerationEngine3RepresentationAssemblyPolicy.authoringConfidence(
                from: [
                    GenerationEngine3AuthoringDecision(
                        identifier: GenerationEngine3AuthoringDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "authoringStrategy.representationConfidence:strong:token",
                        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("p1")
                    ),
                    GenerationEngine3AuthoringDecision(
                        identifier: GenerationEngine3AuthoringDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "authoringStrategy.representationConfidence:weak:token",
                        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("p2")
                    ),
                    GenerationEngine3AuthoringDecision(
                        identifier: GenerationEngine3AuthoringDecisionIdentifier("moderate"),
                        category: .confidence,
                        confidence: .moderate,
                        context: pipeline.decisionCollection.context,
                        ordinal: 2,
                        descriptor: "authoringStrategy.representationConfidence:moderate:token",
                        sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier("p3")
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: .strong),
            .constructionReady
        )
        XCTAssertEqual(
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: .moderate),
            .constructionReady
        )
        XCTAssertEqual(
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3RepresentationAssemblyPolicy.authoringState(from: .conflicting),
            .incomplete
        )
    }

    // MARK: - Diagnostics consistency

    func testArtworkAuthoringPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulArtworkAuthoring(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let aaDiagnostics = run.diagnostics.filter { $0.domain == .artworkAuthoring }
        XCTAssertGreaterThanOrEqual(aaDiagnostics.count, 4)

        XCTAssertTrue(aaDiagnostics.contains { $0.detail.contains("Authoring Strategy complete") })
        XCTAssertTrue(aaDiagnostics.contains { $0.detail.contains("Structural Authoring complete") })
        XCTAssertTrue(aaDiagnostics.contains { $0.detail.contains("Detail Authoring complete") })
        XCTAssertTrue(aaDiagnostics.contains { $0.detail.contains("Artwork representation assembled") })
        XCTAssertTrue(aaDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(aaDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(aaDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })
    }

    // MARK: - Deterministic Artwork Authoring

    func testDeterministicArtworkAuthoringPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-aa", configID: "config-det-aa")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulArtworkAuthoring(
                reference: "deterministic-aa",
                planningPassID: "planning-pass-det-aa",
                interpretationPassID: "interpretation-pass-det-aa",
                authoringPassID: "authoring-pass-det-aa",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return ArtworkAuthoringDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                structuralIdentifiers: pipeline.structural.structuralDecisions.map(\.identifier),
                detailIdentifiers: pipeline.detail.detailDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                authoringConfidence: pipeline.assembly.authoringConfidence,
                authoringState: pipeline.assembly.authoringState,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                artworkPlanPresence: run.canonicalArtwork.facetPresence(for: .artworkPlan),
                regionDesignPresence: run.canonicalArtwork.facetPresence(for: .regionDesign),
                geometryPresence: run.canonicalArtwork.facetPresence(for: .geometry),
                paintabilityPresence: run.canonicalArtwork.facetPresence(for: .paintabilityFindings),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Artwork Authoring determinism checks.
    nonisolated private struct ArtworkAuthoringDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3AuthoringDecisionIdentifier]
        let structuralIdentifiers: [GenerationEngine3AuthoringDecisionIdentifier]
        let detailIdentifiers: [GenerationEngine3AuthoringDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3ArtworkRepresentationGroupKind]
        let assemblyIdentifiers: [GenerationEngine3AuthoringDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3AuthoringDecisionCategory]
        let authoringConfidence: GenerationEngine3AuthoringConfidence
        let authoringState: GenerationEngine3AuthoringState
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let artworkPlanPresence: GenerationEngine3FacetPresence
        let regionDesignPresence: GenerationEngine3FacetPresence
        let geometryPresence: GenerationEngine3FacetPresence
        let paintabilityPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testArtworkAuthoringFailsClosedOnMismatchedAuthoringPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(
            authoringPassID: "authoring-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: pipeline.decisionCollection,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-b"),
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for mismatched authoring pass identity")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        assertLifecycleRemainsAdmitted(run)
        assertPostAuthoringFacetsAbsent(on: run)
    }

    func testRepresentationAssemblyFailsClosedWhenAuthoringDomainsIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let plan = try makePlan(for: run)
        var collection = makeAuthoringCollection(for: plan)
        let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-aa-domain")

        // Strategy only — Structural / Detail groups missing.
        let strategyResult = try GenerationEngine3AuthoringStrategist.strategise(
            plan: plan,
            authoringPassIdentity: authoringPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        XCTAssertTrue(strategyResult.isStrategised)

        let result = try GenerationEngine3RepresentationAssembler.assemble(
            collection: collection,
            authoringPassIdentity: authoringPass,
            into: &run,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection when authoring domain groups are incomplete")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        assertLifecycleRemainsAdmitted(run)
        assertPostAuthoringFacetsAbsent(on: run)
    }

    // MARK: - Regression coverage I3.8.1 – I3.8.5

    func testRegressionI381ArtworkRepresentationFramework() throws {
        let context = try GenerationEngine3AuthoringDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-i381"),
                runIdentity: GenerationEngine3RunIdentity("run-i381"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-i381"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-i381")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-i381"),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-i381"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-i381")
        )
        var collection = GenerationEngine3AuthoringDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("framework.executionPriority"),
            category: .executionPriority,
            confidence: .moderate,
            descriptor: "authoringStrategy.executionPriority:preservation:framework",
            sourcePlanningDecisionIdentifier: GenerationEngine3PlanningDecisionIdentifier(
                "planning.preservation.0"
            )
        )

        let representation = try GenerationEngine3ArtworkRepresentation(
            context: context,
            decisions: collection,
            authoringConfidence: .moderate,
            authoringState: .constructionReady
        )

        XCTAssertEqual(decision.category, .executionPriority)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(
            decision.sourcePlanningDecisionIdentifier,
            GenerationEngine3PlanningDecisionIdentifier("planning.preservation.0")
        )
        XCTAssertEqual(representation.decisionCount, 1)
        XCTAssertEqual(representation.kinds, [.authoringStrategy])
        XCTAssertTrue(
            representation.preservesArtworkPlanLineage(
                of: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-i381")
            )
        )
    }

    func testRegressionI382AuthoringStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(
            reference: "i382",
            planningPassID: "planning-pass-i382",
            authoringPassID: "authoring-pass-i382",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("authoringStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourcePlanningDecisionIdentifier != nil
            }
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .artworkPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .regionDesign), .absent)
    }

    func testRegressionI383StructuralAuthoring() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(
            reference: "i383",
            planningPassID: "planning-pass-i383",
            authoringPassID: "authoring-pass-i383",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.structural.isEmpty)
        XCTAssertTrue(
            pipeline.structural.structuralDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("structuralAuthoring.")
            }
        )
        XCTAssertTrue(
            pipeline.structural.structuralDecisions.allSatisfy { decision in
                decision.decision.category == .preservation
                    || decision.decision.category == .simplification
                    || decision.decision.category == .executionPriority
                    || decision.decision.category == .confidence
            }
        )
        // Structural respects Strategy — both remain in the collection.
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .geometry), .absent)
    }

    func testRegressionI384DetailAuthoring() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(
            reference: "i384",
            planningPassID: "planning-pass-i384",
            authoringPassID: "authoring-pass-i384",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.detail.isEmpty)
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("detailAuthoring.")
            }
        )
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy { decision in
                decision.decision.category == .detail
                    || decision.decision.category == .regionDensity
                    || decision.decision.category == .executionPriority
                    || decision.decision.category == .confidence
            }
        )
        XCTAssertFalse(pipeline.structural.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
    }

    func testRegressionI385RepresentationAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(
            reference: "i385",
            planningPassID: "planning-pass-i385",
            authoringPassID: "authoring-pass-i385",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3RepresentationAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3ArtworkRepresentationGroupKind.artworkAuthoringDomainGroups
        )
        XCTAssertFalse(pipeline.assembly.representation.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.authoringConfidence,
            pipeline.assembly.representation.authoringConfidence
        )
        // Assembly does not create decisions — same identifiers as the collection.
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostAuthoringFacetsAbsent(on: run)
    }

    // MARK: - Authoring domain bindings

    func testAuthoringDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulArtworkAuthoring(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0.decision)
                    == .authoringStrategy
            }
        )
        XCTAssertTrue(
            pipeline.structural.structuralDecisions.allSatisfy {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0.decision)
                    == .structuralAuthoring
            }
        )
        XCTAssertTrue(
            pipeline.detail.detailDecisions.allSatisfy {
                GenerationEngine3ArtworkRepresentationGroupKind.classifying($0.decision)
                    == .detailAuthoring
            }
        )
    }
}
