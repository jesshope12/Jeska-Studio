//
//  GenerationEngine3PaintabilityEvaluationDomainValidationTests.swift
//  Jeska StudioTests
//
//  E3.37 — Paintability Evaluation domain validation.
//
//  Proves the implemented Paintability Evaluation pipeline (E3.32–E3.36)
//  satisfies PAINTABILITY_EVALUATION_ARCHITECTURE.md. No Quality Validation,
//  Annotation, Publication, or generation behaviour is exercised. No new
//  Paintability Evaluation functionality is introduced.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PaintabilityEvaluationDomainValidationTests: XCTestCase {

    // MARK: - Fixtures

    private func makeRun(
        runID: String = "run-pe-domain",
        artworkID: String = "artwork-pe-domain",
        configID: String = "config-pe-domain"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-pe-domain")
            )
        )
    }

    private func makeCollector(for run: GenerationEngine3Run) -> GenerationEngine3DiagnosticCollector {
        GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        reference: String = "pe-domain-source"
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
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation domain validation expected admission success."
            )
        }
        return record.sourceIdentity
    }

    private func makeConstructionContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-pe-domain",
        authoringPassID: String = "authoring-pass-pe-domain"
    ) throws -> GenerationEngine3RegionConstructionDecisionContext {
        try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
    }

    private func makeRefinementContext(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-pe-domain",
        authoringPassID: String = "authoring-pass-pe-domain",
        refinementPassID: String = "refinement-pass-pe-domain"
    ) throws -> GenerationEngine3GeometryRefinementDecisionContext {
        let constructionContext = try makeConstructionContext(
            for: run,
            constructionPassID: constructionPassID,
            authoringPassID: authoringPassID
        )
        return GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
    }

    private func makeRefinedGeometry(
        for run: GenerationEngine3Run,
        constructionPassID: String = "construction-pass-pe-domain",
        authoringPassID: String = "authoring-pass-pe-domain",
        refinementPassID: String = "refinement-pass-pe-domain",
        refinementConfidence: GenerationEngine3GeometryRefinementConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        includeSecondarySupport: Bool = true
    ) throws -> GenerationEngine3RefinedGeometry {
        let context = try makeRefinementContext(
            for: run,
            constructionPassID: constructionPassID,
            authoringPassID: authoringPassID,
            refinementPassID: refinementPassID
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: context)

        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.regionReadability.0"),
            category: .regionReadability,
            confidence: .moderate,
            descriptor: "secondaryGeometryRefinement.regionReadability:extent-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.secondary.1"
            )
        )
        try collection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.identityContinuity.0"),
            category: .identityContinuity,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.identityContinuity:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.primary.0"
            )
        )

        if includeSecondarySupport {
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.boundaryQuality.0"),
                category: .boundaryQuality,
                confidence: .moderate,
                descriptor: "secondaryGeometryRefinement.boundaryQuality:edge-a-b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.0"
                )
            )
            try collection.record(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.topologicalCurrency.0"),
                category: .topologicalCurrency,
                confidence: .moderate,
                descriptor: "secondaryGeometryRefinement.topologicalCurrency:adjacency-a-b",
                sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                    "construction.secondary.2"
                )
            )
        }

        return try GenerationEngine3RefinedGeometry(
            context: context,
            decisions: collection,
            refinementConfidence: refinementConfidence,
            refinementState: refinementState
        )
    }

    private func makeEvaluationCollection(
        for refinedGeometry: GenerationEngine3RefinedGeometry,
        evaluationPassID: String = "evaluation-pass-pe-domain"
    ) -> GenerationEngine3PaintabilityEvaluationDecisionCollection {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinedGeometry.context,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        return GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
    }

    /// Full Paintability Evaluation pipeline through Assembly.
    private func runSuccessfulPaintabilityEvaluation(
        reference: String = "pe-domain-source",
        constructionPassID: String = "construction-pass-pe-domain",
        authoringPassID: String = "authoring-pass-pe-domain",
        refinementPassID: String = "refinement-pass-pe-domain",
        evaluationPassID: String = "evaluation-pass-pe-domain",
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> (
        sourceIdentity: GenerationEngine3SourceIdentity,
        refinedGeometry: GenerationEngine3RefinedGeometry,
        decisionCollection: GenerationEngine3PaintabilityEvaluationDecisionCollection,
        strategy: GenerationEngine3PaintabilityEvaluationStrategy,
        primary: GenerationEngine3PrimaryPaintabilityEvaluation,
        secondary: GenerationEngine3SecondaryPaintabilityEvaluation,
        assembly: GenerationEngine3PaintabilityEvaluationAssembly
    ) {
        let sourceIdentity: GenerationEngine3SourceIdentity
        if run.lifecycleStage == .sourced {
            sourceIdentity = try admit(&run, diagnostics: &diagnostics, reference: reference)
        } else {
            sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        }

        let refinedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: constructionPassID,
            authoringPassID: authoringPassID,
            refinementPassID: refinementPassID
        )
        var collection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: evaluationPassID
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation domain validation expected Strategy success."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation domain validation expected Primary success."
            )
        }

        let secondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation domain validation expected Secondary success."
            )
        }

        let assemblyResult = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "Paintability Evaluation domain validation expected Assembly success."
            )
        }

        return (sourceIdentity, refinedGeometry, collection, strategy, primary, secondary, assembly)
    }

    private func assertPostEvaluationFacetsAbsent(
        on run: GenerationEngine3Run,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        // E3.32–E3.36 organise Paintability Evaluation Decisions without writing
        // CAM facets or advancing lifecycle.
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
                "Facet \(slot.rawValue) must remain absent after Paintability Evaluation E3.32–E3.36.",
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

    // MARK: - Full Paintability Evaluation pipeline

    func testSuccessfulPaintabilityEvaluationPipelineCompletesWithValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)

        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)

        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .sourceIdentity), .current)
        assertPostEvaluationFacetsAbsent(on: run)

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
            GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.paintabilityEvaluationDomainLineages
        )
        XCTAssertEqual(pipeline.assembly.evaluationState, .validationReady)
        XCTAssertEqual(pipeline.assembly.evaluation.evaluationState, .validationReady)
        XCTAssertFalse(pipeline.assembly.evaluation.isEmpty)
    }

    // MARK: - Paintability Evaluation Representation Framework integrity (E3.32)

    func testPaintabilityEvaluationFrameworkInvariants() throws {
        let context = GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-fw"),
            runIdentity: GenerationEngine3RunIdentity("run-fw"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-fw"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-fw"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-fw"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw")
        )

        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationDecision.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationDecisionCollection.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationDecisionContext.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluation.owningDomain, .paintabilityEvaluation)

        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationDecisionCategory.allCases,
            [
                .regionUsability,
                .regionAccessibility,
                .regionReadability,
                .interactionSuitability,
                .geometricPaintability,
                .structuralPaintability,
                .evaluationPriority,
                .confidence,
            ]
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationConfidence.allCases,
            [.strong, .moderate, .weak, .ambiguous, .conflicting]
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationState.allCases,
            [.incomplete, .coherent, .validationReady, .invalidated]
        )

        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("framework.regionUsability"),
            category: .regionUsability,
            confidence: .moderate,
            descriptor: "primaryPaintabilityEvaluation.primaryRegionUsability:framework",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )

        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .moderate,
            evaluationState: .validationReady
        )

        XCTAssertEqual(decision.category, .regionUsability)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(evaluation.decisionCount, 1)
        XCTAssertTrue(
            evaluation.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-fw")
            )
        )
        XCTAssertTrue(
            evaluation.belongs(
                to: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-fw")
            )
        )
    }

    // MARK: - Ownership boundaries

    func testPaintabilityEvaluationOwnershipBoundaries() {
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationStrategist.domain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PrimaryPaintabilityEvaluator.domain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3SecondaryPaintabilityEvaluator.domain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationAssembler.domain, .paintabilityEvaluation)

        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationStrategy.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PrimaryPaintabilityEvaluation.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3SecondaryPaintabilityEvaluation.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationAssembly.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PaintabilityEvaluationStrategyDecision.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3PrimaryPaintabilityEvaluationDecision.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(GenerationEngine3SecondaryPaintabilityEvaluationDecision.owningDomain, .paintabilityEvaluation)

        // Paintability Evaluation may write paintabilityFindings only.
        XCTAssertTrue(
            GenerationEngine3FacetOwnershipPolicy.allowsWrite(
                slot: .paintabilityFindings,
                by: .paintabilityEvaluation
            )
        )

        let forbidden: [GenerationEngine3FacetSlot] = [
            .sourceIdentity,
            .sceneUnderstanding,
            .artisticIntent,
            .artworkPlan,
            .paletteDesign,
            .regionDesign,
            .geometry,
            .labelPlan,
            .qualityRecord,
            .publicationReadiness,
        ]
        for slot in forbidden {
            XCTAssertFalse(
                GenerationEngine3FacetOwnershipPolicy.allowsWrite(slot: slot, by: .paintabilityEvaluation),
                "Paintability Evaluation must not write facet \(slot.rawValue)."
            )
        }

        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .paintabilityFindings),
            [.paintabilityEvaluation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .geometry),
            [.regionConstruction, .geometryRefinement]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .qualityRecord),
            [.qualityValidation]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .labelPlan),
            [.labelPlanning]
        )
        XCTAssertEqual(
            GenerationEngine3FacetOwnershipPolicy.writers(for: .publicationReadiness),
            [.qualityValidation, .publication]
        )
    }

    // MARK: - Input / downstream boundaries

    func testPipelineDoesNotConsumeUpstreamLeakageOrProduceDownstreamArtefacts() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let sourceIdentity = try admit(&run, diagnostics: &diagnostics)
        let facetsAfterAdmission = run.canonicalArtwork.facets
        let identityAfterAdmission = run.canonicalArtwork.identity
        let provenanceAfterAdmission = run.provenance

        let pipeline = try runSuccessfulPaintabilityEvaluation(
            into: &run,
            diagnostics: &diagnostics
        )

        // CAM facets / identity / provenance unchanged by evaluation.
        XCTAssertEqual(run.canonicalArtwork.facets, facetsAfterAdmission)
        XCTAssertEqual(run.canonicalArtwork.identity, identityAfterAdmission)
        XCTAssertEqual(run.provenance, provenanceAfterAdmission)
        XCTAssertEqual(run.provenance.sourceIdentity, sourceIdentity)
        assertPostEvaluationFacetsAbsent(on: run)
        assertLifecycleRemainsAdmitted(run)

        // Downstream slots remain absent — Quality Validation / Annotation / Publication not started.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)

        // Descriptor lineage stays inside Paintability Evaluation subsystems.
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertFalse(decision.descriptor.contains("qualityValidation"))
            XCTAssertFalse(decision.descriptor.contains("publication"))
            XCTAssertFalse(decision.descriptor.contains("labelPlanning"))
            XCTAssertFalse(decision.descriptor.contains("artworkPlan"))
            XCTAssertFalse(decision.descriptor.contains("artisticIntent"))
            XCTAssertFalse(decision.descriptor.contains("visualEvidence"))
            XCTAssertFalse(decision.descriptor.hasPrefix("authoringStrategy."))
            XCTAssertFalse(decision.descriptor.hasPrefix("constructionStrategy."))
            let classified = GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision)
            XCTAssertNotNil(classified)
        }
    }

    // MARK: - Non-mutation

    func testPaintabilityEvaluationDoesNotMutateUpstreamGeometryOrConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        let geometryBefore = refinedGeometry
        let refinementConfidenceBefore = refinedGeometry.refinementConfidence
        let refinementStateBefore = refinedGeometry.refinementState
        let refinementDecisionsBefore = refinedGeometry.orderedDecisions

        let pipeline = try runSuccessfulPaintabilityEvaluation(
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(pipeline.refinedGeometry, geometryBefore)
        XCTAssertEqual(pipeline.refinedGeometry.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(pipeline.refinedGeometry.refinementState, refinementStateBefore)
        XCTAssertEqual(pipeline.refinedGeometry.orderedDecisions, refinementDecisionsBefore)

        XCTAssertEqual(pipeline.strategy.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(pipeline.primary.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(pipeline.secondary.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(pipeline.strategy.refinementState, refinementStateBefore)
        XCTAssertEqual(pipeline.primary.refinementState, refinementStateBefore)
        XCTAssertEqual(pipeline.secondary.refinementState, refinementStateBefore)

        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    // MARK: - Provenance / lineage

    func testPaintabilityEvaluationPreservesProvenanceAndLineageChain() throws {
        var run = makeRun(runID: "run-prov", artworkID: "artwork-prov")
        var diagnostics = makeCollector(for: run)

        let artworkBefore = run.provenance.artworkIdentity
        let postureBefore = run.provenance.enginePostureIdentity
        let runIdentityBefore = run.runIdentity
        let configBefore = run.configuration.identity

        let pipeline = try runSuccessfulPaintabilityEvaluation(
            reference: "prov-source",
            constructionPassID: "construction-pass-prov",
            authoringPassID: "authoring-pass-prov",
            refinementPassID: "refinement-pass-prov",
            evaluationPassID: "evaluation-pass-prov",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertEqual(run.runIdentity, runIdentityBefore)
        XCTAssertEqual(run.provenance.artworkIdentity, artworkBefore)
        XCTAssertEqual(run.provenance.enginePostureIdentity, postureBefore)
        XCTAssertEqual(run.configuration.identity, configBefore)
        XCTAssertEqual(run.provenance.sourceIdentity, pipeline.sourceIdentity)

        let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construction-pass-prov")
        let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-prov")
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-prov")

        // Construction → Refinement → Strategy → Primary → Secondary → Assembly
        XCTAssertEqual(pipeline.assembly.constructionPassIdentity, constructionPass)
        XCTAssertEqual(pipeline.assembly.refinementPassIdentity, refinementPass)
        XCTAssertEqual(pipeline.assembly.evaluationPassIdentity, evaluationPass)
        XCTAssertTrue(pipeline.assembly.evaluation.preservesRegionModelLineage(of: constructionPass))
        XCTAssertTrue(pipeline.assembly.evaluation.preservesRefinedGeometryLineage(of: refinementPass))
        XCTAssertTrue(pipeline.assembly.evaluation.belongs(to: evaluationPass))

        let expectedContext = pipeline.decisionCollection.context
        XCTAssertEqual(pipeline.assembly.context, expectedContext)
        XCTAssertEqual(pipeline.assembly.evaluation.context, expectedContext)

        let refinementIDs = Set(pipeline.refinedGeometry.orderedDecisions.map(\.identifier))
        for decision in pipeline.assembly.orderedDecisions {
            XCTAssertEqual(decision.context, expectedContext)
            XCTAssertTrue(decision.context.isLinked(to: pipeline.sourceIdentity))
            XCTAssertTrue(decision.context.isOwnedBy(runIdentity: run.runIdentity))
            XCTAssertTrue(decision.context.belongs(to: evaluationPass))
            XCTAssertTrue(decision.context.preservesRefinedGeometryLineage(of: refinementPass))
            XCTAssertTrue(decision.context.preservesRegionModelLineage(of: constructionPass))
            let sourceRefinement = try XCTUnwrap(decision.sourceGeometryRefinementDecisionIdentifier)
            XCTAssertTrue(refinementIDs.contains(sourceRefinement))
        }

        let strategyIDs = Set(pipeline.strategy.strategyDecisions.map(\.identifier))
        for primary in pipeline.primary.primaryDecisions {
            XCTAssertTrue(strategyIDs.contains(primary.sourceStrategyDecisionIdentifier))
            XCTAssertNotNil(primary.decision.sourceGeometryRefinementDecisionIdentifier)
        }

        let primaryIDs = Set(pipeline.primary.primaryDecisions.map(\.identifier))
        for secondary in pipeline.secondary.secondaryDecisions {
            XCTAssertTrue(strategyIDs.contains(secondary.sourceStrategyDecisionIdentifier))
            XCTAssertTrue(primaryIDs.contains(secondary.sourcePrimaryDecisionIdentifier))
            XCTAssertNotNil(secondary.decision.sourceGeometryRefinementDecisionIdentifier)
        }
    }

    // MARK: - Strategy validation

    func testStrategyRejectsNonEvaluationReadyGeometryAndDoesNotEvaluate() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let coherentGeometry = try makeRefinedGeometry(for: run, refinementState: .coherent)
        var collection = makeEvaluationCollection(for: coherentGeometry)
        let diagnosticsBefore = run.diagnostics.count

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: coherentGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-pe-domain"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for non-evaluationReady geometry")
        }

        XCTAssertEqual(error.domain, .paintabilityEvaluation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testStrategyRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let emptyContext = try makeRefinementContext(for: run)
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: emptyContext,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        var collection = makeEvaluationCollection(for: emptyGeometry)

        let result = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: emptyGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-pe-domain"
            ),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Strategy fail-closed rejection for empty geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
    }

    // MARK: - Primary validation

    func testPrimaryProducesEstablishedEvaluationDimensionsWithoutValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")
        let geometryBefore = refinedGeometry

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        let strategyBodiesBefore = Dictionary(
            uniqueKeysWithValues: strategy.strategyDecisions.map { ($0.identifier, $0.decision) }
        )

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryCategories = Set(primary.primaryDecisions.map(\.category))
        XCTAssertTrue(primaryCategories.contains(.regionUsability))
        XCTAssertTrue(primaryCategories.contains(.regionAccessibility))
        XCTAssertTrue(primaryCategories.contains(.regionReadability))
        XCTAssertTrue(primaryCategories.contains(.interactionSuitability))
        XCTAssertTrue(primaryCategories.contains(.geometricPaintability))
        XCTAssertTrue(primaryCategories.contains(.structuralPaintability))

        XCTAssertTrue(
            primary.primaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("primaryPaintabilityEvaluation.")
            }
        )
        XCTAssertFalse(
            primary.primaryDecisions.contains {
                $0.descriptor.hasPrefix("secondaryPaintabilityEvaluation.")
            }
        )

        // Strategy preserved; geometry unchanged; no validationReady product yet.
        for (identifier, bodyBefore) in strategyBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        XCTAssertEqual(refinedGeometry, geometryBefore)
        XCTAssertEqual(primary.refinementConfidence, geometryBefore.refinementConfidence)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testPrimaryFailsClosedOnEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: emptyStrategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Primary fail-closed rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(collection.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    // MARK: - Secondary validation

    func testSecondaryIsComplementaryAndPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let primaryConfidenceBefore = primary.evaluationConfidence
        let collectionCountAfterPrimary = collection.count
        let geometryBefore = refinedGeometry

        let secondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        XCTAssertEqual(collection.count, collectionCountAfterPrimary + secondary.count)
        XCTAssertEqual(secondary.primaryEvaluationConfidence, primaryConfidenceBefore)
        // Secondary confidence is a separate aggregate from Secondary decisions only.
        XCTAssertEqual(
            secondary.evaluationConfidence,
            try GenerationEngine3SecondaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: secondary.secondaryDecisions
            )
        )
        XCTAssertEqual(primary.evaluationConfidence, primaryConfidenceBefore)

        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }

        let secondaryCategories = Set(secondary.secondaryDecisions.map(\.category))
        XCTAssertTrue(secondaryCategories.contains(.regionAccessibility))
        XCTAssertTrue(secondaryCategories.contains(.regionReadability))
        XCTAssertTrue(secondaryCategories.contains(.interactionSuitability))
        XCTAssertTrue(secondaryCategories.contains(.structuralPaintability))
        XCTAssertFalse(secondaryCategories.contains(.regionUsability))
        XCTAssertFalse(secondaryCategories.contains(.geometricPaintability))

        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy {
                $0.descriptor.hasPrefix("secondaryPaintabilityEvaluation.")
            }
        )
        XCTAssertEqual(refinedGeometry, geometryBefore)
        XCTAssertEqual(secondary.refinementConfidence, geometryBefore.refinementConfidence)
        assertLifecycleRemainsAdmitted(run)
    }

    func testSecondaryFailsClosedWithoutNeighbourhoodSupportLeavingPrimaryIntact() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run, includeSecondarySupport: false)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        // Primary may succeed with a reduced kind set when secondary support is absent.
        let primaryPolicy = GenerationEngine3PrimaryPaintabilityEvaluationPolicy(
            kinds: [
                .primaryRegionUsability,
                .primaryRegionReadability,
                .primaryInteractionSuitability,
                .primaryGeometricPaintability,
                .primaryEvaluationOrdering,
                .primaryEvaluationPriority,
                .primaryEvaluationReadiness,
                .primaryEvaluationConfidence,
            ],
            requiresPrimaryRefinedGeometrySupport: false
        )
        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            policy: primaryPolicy,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary with reduced kinds")
        }

        let primaryBodiesBefore = Dictionary(
            uniqueKeysWithValues: primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let countBefore = collection.count

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Secondary rejection without neighbourhood support")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countBefore)
        for (identifier, bodyBefore) in primaryBodiesBefore {
            XCTAssertEqual(collection.decision(for: identifier), bodyBefore)
        }
        assertLifecycleRemainsAdmitted(run)
    }

    // MARK: - Primary / Secondary isolation

    func testPrimarySecondaryIsolationAndAssemblyIsFirstConsolidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }

        // Primary must not emit Secondary descriptors / depend on Secondary.
        XCTAssertEqual(collection.count, strategy.count + primary.count)
        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryPaintabilityEvaluation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("secondaryPaintabilityEvaluation."))
        }

        let secondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryPaintabilityEvaluation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryPaintabilityEvaluation."))
        }

        // Assembly is the first stage that consolidates both lineages into validationReady.
        let assemblyResult = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.evaluationState, .validationReady)
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .primaryPaintabilityEvaluation }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(primary.primaryDecisions.map(\.identifier))
        )
        XCTAssertEqual(
            Set(
                assembly.lineageGroups
                    .first { $0.kind == .secondaryPaintabilityEvaluation }?
                    .decisions.map(\.identifier) ?? []
            ),
            Set(secondary.secondaryDecisions.map(\.identifier))
        )
    }

    // MARK: - Assembly integrity & confidence

    func testAssemblyConsolidatesWithoutCreatingOrRewritingDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(
            pipeline.assembly.kinds,
            [
                .paintabilityEvaluationStrategy,
                .primaryPaintabilityEvaluation,
                .secondaryPaintabilityEvaluation,
            ]
        )

        let expectedOrder =
            pipeline.strategy.decisions.map(\.identifier)
            + pipeline.primary.decisions.map(\.identifier)
            + pipeline.secondary.decisions.map(\.identifier)
        XCTAssertEqual(pipeline.assembly.orderedDecisions.map(\.identifier), expectedOrder)
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        for decision in pipeline.assembly.orderedDecisions {
            let source = try XCTUnwrap(pipeline.decisionCollection.decision(for: decision.identifier))
            XCTAssertEqual(decision, source)
            XCTAssertEqual(decision.category, source.category)
            XCTAssertEqual(decision.confidence, source.confidence)
            XCTAssertEqual(decision.descriptor, source.descriptor)
        }

        for group in pipeline.assembly.lineageGroups {
            XCTAssertEqual(group.decisions, group.decisions.sorted())
            for decision in group.decisions {
                XCTAssertEqual(
                    GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying(decision),
                    group.kind
                )
            }
        }
    }

    func testAggregatePaintabilityConfidenceIsWeakestAndDoesNotFalselyValidate() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)

        let expected = try GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationConfidence(
            from: pipeline.decisionCollection.ordered
        )
        XCTAssertEqual(pipeline.assembly.evaluationConfidence, expected)
        XCTAssertEqual(pipeline.assembly.evaluation.evaluationConfidence, expected)
        XCTAssertEqual(
            pipeline.assembly.evaluationState,
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: expected)
        )

        // Construction / Geometry Refinement confidence remain outside Assembly ownership.
        XCTAssertEqual(
            pipeline.strategy.refinementConfidence,
            pipeline.refinedGeometry.refinementConfidence
        )
        XCTAssertEqual(
            pipeline.primary.evaluationConfidence,
            try GenerationEngine3PrimaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: pipeline.primary.primaryDecisions
            )
        )
        XCTAssertEqual(
            pipeline.secondary.evaluationConfidence,
            try GenerationEngine3SecondaryPaintabilityEvaluationPolicy.evaluationConfidence(
                from: pipeline.secondary.secondaryDecisions
            )
        )

        XCTAssertEqual(
            try GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationConfidence(
                from: [
                    GenerationEngine3PaintabilityEvaluationDecision(
                        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("strong"),
                        category: .confidence,
                        confidence: .strong,
                        context: pipeline.decisionCollection.context,
                        ordinal: 0,
                        descriptor: "paintabilityEvaluationStrategy.evaluationConfidence:strong:token",
                        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                            "refinement.1"
                        )
                    ),
                    GenerationEngine3PaintabilityEvaluationDecision(
                        identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("weak"),
                        category: .confidence,
                        confidence: .weak,
                        context: pipeline.decisionCollection.context,
                        ordinal: 1,
                        descriptor: "primaryPaintabilityEvaluation.primaryEvaluationConfidence:weak:token",
                        sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                            "refinement.2"
                        )
                    ),
                ]
            ),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .strong),
            .validationReady
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .moderate),
            .validationReady
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .weak),
            .coherent
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .ambiguous),
            .incomplete
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationAssemblyPolicy.evaluationState(from: .conflicting),
            .incomplete
        )
    }

    // MARK: - Assembly owns validationReady

    func testOnlyAssemblyAdvancesDomainStateToValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }
        assertLifecycleRemainsAdmitted(run)

        let primaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            return XCTFail("Expected Primary")
        }
        assertLifecycleRemainsAdmitted(run)

        let secondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: primary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(secondary) = secondaryResult else {
            return XCTFail("Expected Secondary")
        }
        assertLifecycleRemainsAdmitted(run)

        // No authoritative PaintabilityEvaluation / validationReady before Assembly.
        let assemblyResult = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: primary,
            secondary: secondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(assembly) = assemblyResult else {
            return XCTFail("Expected Assembly")
        }

        XCTAssertEqual(assembly.evaluationState, .validationReady)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    // MARK: - Diagnostics

    func testPaintabilityEvaluationPipelineRecordsConsistentDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try runSuccessfulPaintabilityEvaluation(
            reference: "diag-pipeline",
            into: &run,
            diagnostics: &diagnostics
        )

        let peDiagnostics = run.diagnostics.filter { $0.domain == .paintabilityEvaluation }
        XCTAssertGreaterThanOrEqual(peDiagnostics.count, 4)

        XCTAssertTrue(peDiagnostics.contains { $0.detail.contains("Paintability Evaluation Strategy complete") })
        XCTAssertTrue(peDiagnostics.contains { $0.detail.contains("Primary Paintability Evaluation complete") })
        XCTAssertTrue(peDiagnostics.contains { $0.detail.contains("Secondary Paintability Evaluation complete") })
        XCTAssertTrue(peDiagnostics.contains { $0.detail.contains("Paintability Evaluation assembled") })
        XCTAssertTrue(peDiagnostics.allSatisfy { $0.severity == .info })
        XCTAssertTrue(peDiagnostics.allSatisfy { $0.category == .contract })
        XCTAssertTrue(peDiagnostics.allSatisfy { $0.runIdentity == run.runIdentity })

        let assemblyDiagnostic = try XCTUnwrap(
            peDiagnostics.first { $0.detail.contains("Paintability Evaluation assembled") }
        )
        XCTAssertEqual(assemblyDiagnostic.metadata.entries["evaluationState"], "validationReady")
    }

    // MARK: - Determinism

    func testDeterministicPaintabilityEvaluationPipeline() throws {
        let configuration = try GenerationEngine3RepeatabilityConfiguration(iterationCount: 5)

        let results = try GenerationEngine3RepeatabilityTestSupport.evaluate(configuration: configuration) {
            var run = self.makeRun(runID: "run-det-pe", configID: "config-det-pe")
            var diagnostics = self.makeCollector(for: run)
            let pipeline = try self.runSuccessfulPaintabilityEvaluation(
                reference: "deterministic-pe",
                constructionPassID: "construction-pass-det-pe",
                authoringPassID: "authoring-pass-det-pe",
                refinementPassID: "refinement-pass-det-pe",
                evaluationPassID: "evaluation-pass-det-pe",
                into: &run,
                diagnostics: &diagnostics
            )
            self.assertLifecycleRemainsAdmitted(run)
            return PaintabilityEvaluationDeterminismSnapshot(
                strategyIdentifiers: pipeline.strategy.strategyDecisions.map(\.identifier),
                primaryIdentifiers: pipeline.primary.primaryDecisions.map(\.identifier),
                secondaryIdentifiers: pipeline.secondary.secondaryDecisions.map(\.identifier),
                assemblyKinds: pipeline.assembly.kinds,
                assemblyIdentifiers: pipeline.assembly.orderedDecisions.map(\.identifier),
                assemblyDescriptors: pipeline.assembly.orderedDecisions.map(\.descriptor),
                assemblyOrdinals: pipeline.assembly.orderedDecisions.map(\.ordinal),
                assemblyCategories: pipeline.assembly.orderedDecisions.map(\.category),
                evaluationConfidence: pipeline.assembly.evaluationConfidence,
                evaluationState: pipeline.assembly.evaluationState,
                refinementConfidence: pipeline.refinedGeometry.refinementConfidence,
                decisionCount: pipeline.decisionCollection.count,
                lifecycleStage: run.lifecycleStage,
                paintabilityPresence: run.canonicalArtwork.facetPresence(for: .paintabilityFindings),
                qualityPresence: run.canonicalArtwork.facetPresence(for: .qualityRecord),
                publicationPresence: run.canonicalArtwork.facetPresence(for: .publicationReadiness),
                labelPlanPresence: run.canonicalArtwork.facetPresence(for: .labelPlan)
            )
        }

        XCTAssertTrue(results.isDeterministic)
    }

    /// Equatable aggregate used only for Paintability Evaluation determinism checks.
    nonisolated private struct PaintabilityEvaluationDeterminismSnapshot: Equatable, Sendable {
        let strategyIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]
        let primaryIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]
        let secondaryIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]
        let assemblyKinds: [GenerationEngine3PaintabilityEvaluationAssemblyLineageKind]
        let assemblyIdentifiers: [GenerationEngine3PaintabilityEvaluationDecisionIdentifier]
        let assemblyDescriptors: [String]
        let assemblyOrdinals: [UInt64]
        let assemblyCategories: [GenerationEngine3PaintabilityEvaluationDecisionCategory]
        let evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence
        let evaluationState: GenerationEngine3PaintabilityEvaluationState
        let refinementConfidence: GenerationEngine3GeometryRefinementConfidence
        let decisionCount: Int
        let lifecycleStage: GenerationEngine3LifecycleStage
        let paintabilityPresence: GenerationEngine3FacetPresence
        let qualityPresence: GenerationEngine3FacetPresence
        let publicationPresence: GenerationEngine3FacetPresence
        let labelPlanPresence: GenerationEngine3FacetPresence
    }

    // MARK: - Fail-closed ownership / eligibility

    func testPrimaryFailsClosedOnPassIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(
            for: refinedGeometry,
            evaluationPassID: "evaluation-pass-a"
        )

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-a"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let countBefore = collection.count
        let result = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-b"),
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Primary rejection for pass mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(collection.count, countBefore)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testSecondaryFailsClosedOnEmptyPrimaryLeavingCollectionUnchanged() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)
        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy fixture")
        }

        let countBefore = collection.count
        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: evaluationPass,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            evaluationConfidence: .ambiguous,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: emptyPrimary,
            strategy: strategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Secondary fail-closed rejection for empty Primary")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(collection.count, countBefore)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnMismatchedEvaluationPassIdentity() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(
            evaluationPassID: "evaluation-pass-a",
            into: &run,
            diagnostics: &diagnostics
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            refinedGeometry: pipeline.refinedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-b"),
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched evaluation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedWhenEvaluationLineagesIncomplete() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-pe-domain")

        // Strategy only — Primary / Secondary lineages missing.
        let strategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &collection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            return XCTFail("Expected Strategy")
        }

        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: strategy.sourceIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            refinementConfidence: strategy.refinementConfidence,
            refinementState: strategy.refinementState,
            evaluationConfidence: .ambiguous,
            primaryDecisions: []
        )
        let emptySecondary = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: strategy.sourceIdentity,
            constructionPassIdentity: strategy.constructionPassIdentity,
            refinementPassIdentity: strategy.refinementPassIdentity,
            evaluationPassIdentity: strategy.evaluationPassIdentity,
            configurationIdentity: strategy.configurationIdentity,
            runIdentity: strategy.runIdentity,
            refinementConfidence: strategy.refinementConfidence,
            refinementState: strategy.refinementState,
            primaryEvaluationConfidence: .ambiguous,
            evaluationConfidence: .ambiguous,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: strategy,
            primary: emptyPrimary,
            secondary: emptySecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection when lineages are incomplete")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    func testAssemblyFailsClosedOnSourceGeometryMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)
        let mismatchedGeometry = try makeRefinedGeometry(
            for: run,
            constructionPassID: "construction-pass-mismatched",
            refinementPassID: "refinement-pass-mismatched"
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: pipeline.strategy,
            primary: pipeline.primary,
            secondary: pipeline.secondary,
            refinedGeometry: mismatchedGeometry,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                "evaluation-pass-pe-domain"
            ),
            into: &run,
            decisionCollection: pipeline.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for source geometry mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
    }

    func testAssemblyFailsClosedOnDescriptorMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        _ = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        var collection = makeEvaluationCollection(for: refinedGeometry)
        try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("unclassified"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "notAPaintabilityEvaluationSubsystem.usability:token",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )

        let emptyStrategy = GenerationEngine3PaintabilityEvaluationStrategy(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            strategyDecisions: []
        )
        let emptyPrimary = GenerationEngine3PrimaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            evaluationConfidence: .ambiguous,
            primaryDecisions: []
        )
        let emptySecondary = GenerationEngine3SecondaryPaintabilityEvaluation(
            sourceIdentity: refinedGeometry.context.sourceIdentity,
            constructionPassIdentity: refinedGeometry.context.constructionPassIdentity,
            refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            configurationIdentity: run.configuration.identity,
            runIdentity: run.runIdentity,
            refinementConfidence: refinedGeometry.refinementConfidence,
            refinementState: refinedGeometry.refinementState,
            primaryEvaluationConfidence: .ambiguous,
            evaluationConfidence: .ambiguous,
            secondaryDecisions: []
        )

        let result = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: emptyStrategy,
            primary: emptyPrimary,
            secondary: emptySecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: collection.context.evaluationPassIdentity,
            into: &run,
            decisionCollection: collection,
            diagnostics: &diagnostics
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected Assembly rejection for mismatched descriptor lineage")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertNil(result.assembly)
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    // MARK: - Downstream boundary

    func testValidationReadyExposesOnlyPaintabilityEvaluationAuthoritativeOutputs() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)

        XCTAssertEqual(pipeline.assembly.evaluationState, .validationReady)
        XCTAssertFalse(pipeline.assembly.evaluation.isEmpty)
        XCTAssertEqual(
            pipeline.assembly.evaluationConfidence,
            pipeline.assembly.evaluation.evaluationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )

        // validationReady means Paintability Evaluation completed for Quality Validation —
        // not quality validated, annotated, or published.
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        assertLifecycleRemainsAdmitted(run)

        let encoded = try JSONEncoder().encode(pipeline.assembly)
        let json = String(decoding: encoded, as: UTF8.self)
        XCTAssertFalse(json.contains("QualityValidation"))
        XCTAssertFalse(json.contains("qualityValidation"))
        XCTAssertFalse(json.contains("AnnotationPlanning"))
        XCTAssertFalse(json.contains("PublicationReadiness"))

        XCTAssertEqual(GenerationEngine3PaintabilityEvaluation.owningDomain, .paintabilityEvaluation)
        XCTAssertEqual(pipeline.assembly.sourceIdentity, pipeline.sourceIdentity)
        XCTAssertEqual(
            pipeline.assembly.refinementPassIdentity,
            pipeline.refinedGeometry.context.refinementPassIdentity
        )
        XCTAssertFalse(run.diagnostics.filter { $0.domain == .paintabilityEvaluation }.isEmpty)
    }

    // MARK: - Regression coverage E3.32 – E3.36

    func testRegressionE332PaintabilityEvaluationFramework() throws {
        let context = try GenerationEngine3PaintabilityEvaluationDecisionContext(
            coreIdentity: GenerationEngine3CoreArtworkIdentity(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-e332"),
                runIdentity: GenerationEngine3RunIdentity("run-e332"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-e332"),
                sourceIdentity: GenerationEngine3SourceIdentity("source-e332")
            ),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-e332"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-e332"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e332"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-e332")
        )
        var collection = GenerationEngine3PaintabilityEvaluationDecisionCollection(context: context)
        let decision = try collection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("framework.regionUsability"),
            category: .regionUsability,
            confidence: .moderate,
            descriptor: "primaryPaintabilityEvaluation.primaryRegionUsability:framework",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )

        let evaluation = try GenerationEngine3PaintabilityEvaluation(
            context: context,
            decisions: collection,
            evaluationConfidence: .moderate,
            evaluationState: .validationReady
        )

        XCTAssertEqual(decision.category, .regionUsability)
        XCTAssertEqual(decision.confidence, .moderate)
        XCTAssertEqual(decision.context, context)
        XCTAssertEqual(collection.count, 1)
        XCTAssertEqual(collection.ordered.first?.identifier, decision.identifier)
        XCTAssertEqual(evaluation.decisionCount, 1)
        XCTAssertTrue(
            evaluation.preservesRefinedGeometryLineage(
                of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-e332")
            )
        )
    }

    func testRegressionE333PaintabilityEvaluationStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(
            reference: "e333",
            constructionPassID: "construction-pass-e333",
            refinementPassID: "refinement-pass-e333",
            evaluationPassID: "evaluation-pass-e333",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.strategy.isEmpty)
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("paintabilityEvaluationStrategy.")
            }
        )
        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                $0.decision.sourceGeometryRefinementDecisionIdentifier != nil
            }
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyKind.allCases,
            [
                .evaluationSequencing,
                .evaluationPriority,
                .evaluationOrder,
                .paintabilityEvaluationReadiness,
                .evaluationConfidence,
            ]
        )
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    func testRegressionE334PrimaryPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(
            reference: "e334",
            constructionPassID: "construction-pass-e334",
            refinementPassID: "refinement-pass-e334",
            evaluationPassID: "evaluation-pass-e334",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.primary.isEmpty)
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("primaryPaintabilityEvaluation.")
            }
        )
        XCTAssertFalse(pipeline.strategy.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .paintabilityFindings), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
    }

    func testRegressionE335SecondaryPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(
            reference: "e335",
            constructionPassID: "construction-pass-e335",
            refinementPassID: "refinement-pass-e335",
            evaluationPassID: "evaluation-pass-e335",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertFalse(pipeline.secondary.isEmpty)
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                $0.decision.descriptor.hasPrefix("secondaryPaintabilityEvaluation.")
            }
        )
        XCTAssertEqual(
            pipeline.secondary.primaryEvaluationConfidence,
            pipeline.primary.evaluationConfidence
        )
        XCTAssertFalse(pipeline.primary.isEmpty)
        assertLifecycleRemainsAdmitted(run)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .qualityRecord), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
    }

    func testRegressionE336PaintabilityEvaluationAssembly() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(
            reference: "e336",
            constructionPassID: "construction-pass-e336",
            refinementPassID: "refinement-pass-e336",
            evaluationPassID: "evaluation-pass-e336",
            into: &run,
            diagnostics: &diagnostics
        )

        XCTAssertTrue(
            GenerationEngine3PaintabilityEvaluationAssemblyResult.assembled(pipeline.assembly).isAssembled
        )
        XCTAssertEqual(pipeline.assembly.groupCount, 3)
        XCTAssertEqual(
            pipeline.assembly.kinds,
            GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.paintabilityEvaluationDomainLineages
        )
        XCTAssertFalse(pipeline.assembly.evaluation.isEmpty)
        XCTAssertEqual(pipeline.assembly.evaluationState, .validationReady)
        XCTAssertEqual(
            pipeline.assembly.evaluationConfidence,
            pipeline.assembly.evaluation.evaluationConfidence
        )
        XCTAssertEqual(
            Set(pipeline.assembly.orderedDecisions.map(\.identifier)),
            Set(pipeline.decisionCollection.ordered.map(\.identifier))
        )
        assertLifecycleRemainsAdmitted(run)
        assertPostEvaluationFacetsAbsent(on: run)
    }

    // MARK: - Domain bindings

    func testPaintabilityEvaluationDomainDecisionBindings() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let pipeline = try runSuccessfulPaintabilityEvaluation(into: &run, diagnostics: &diagnostics)

        XCTAssertTrue(
            pipeline.strategy.strategyDecisions.allSatisfy {
                GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying($0.decision)
                    == .paintabilityEvaluationStrategy
            }
        )
        XCTAssertTrue(
            pipeline.primary.primaryDecisions.allSatisfy {
                GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying($0.decision)
                    == .primaryPaintabilityEvaluation
            }
        )
        XCTAssertTrue(
            pipeline.secondary.secondaryDecisions.allSatisfy {
                GenerationEngine3PaintabilityEvaluationAssemblyLineageKind.classifying($0.decision)
                    == .secondaryPaintabilityEvaluation
            }
        )
    }
}
