//
//  GenerationEngine3LateStageDecisionCardinalityInvestigationTests.swift
//  Jeska StudioTests
//
//  E3.59 R5-T Phase 4 — validation / measurement only.
//
//  Measures late-stage decision / proposal cardinality across
//  PE → QV → Annotation → Publication without redesigning domains,
//  changing policies, or implementing R5 Runtime Composition.
//
//  Removable after investigation. Not a production composer.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3LateStageDecisionCardinalityInvestigationTests: XCTestCase {

    // MARK: - Report

    private struct StageCounts: CustomStringConvertible {
        let strategy: Int
        let primary: Int
        let secondary: Int
        let assembly: Int
        let upstreamOrdered: Int
        let productGroups: Int
        let productFlat: Bool
        let strategyByKind: [(String, Int)]
        let primaryByKind: [(String, Int)]
        let secondaryByKind: [(String, Int)]
        let elapsedMs: Double

        var description: String {
            var lines: [String] = []
            lines.append("  upstream.orderedDecisions = \(upstreamOrdered)")
            lines.append("  Strategy = \(strategy)")
            lines.append("  Primary  = \(primary)")
            lines.append("  Secondary= \(secondary)")
            lines.append("  Assembly = \(assembly)")
            lines.append("  product.groups = \(productGroups) (flat=\(productFlat))")
            lines.append("  elapsedMs = \(String(format: "%.1f", elapsedMs))")
            lines.append("  Strategy by kind:")
            for (k, v) in strategyByKind { lines.append("    \(k): \(v)") }
            lines.append("  Primary by kind:")
            for (k, v) in primaryByKind { lines.append("    \(k): \(v)") }
            lines.append("  Secondary by kind:")
            for (k, v) in secondaryByKind { lines.append("    \(k): \(v)") }
            return lines.joined(separator: "\n")
        }
    }

    // MARK: - Fixtures

    private func makeRun() -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity("run-r5p-cardinality"),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity("config-r5p-cardinality")
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-r5p-cardinality"),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity("posture-r5p-cardinality")
            )
        )
    }

    private func admit(
        _ run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector
    ) throws -> GenerationEngine3SourceIdentity {
        let result = try GenerationEngine3SourceAdmission.admit(
            descriptor: GenerationEngine3SourceDescriptor(
                sourceReference: "r5p-cardinality-source",
                sourceKind: .rasterImage
            ),
            into: &run,
            diagnostics: &diagnostics
        )
        guard case let .admitted(record) = result else {
            throw GenerationEngine3ContractError(
                domain: .paintabilityEvaluation,
                kind: .contractUnmet,
                detail: "R5-P expected admission success."
            )
        }
        return record.sourceIdentity
    }

    /// Same small Refined Geometry shape as PE Domain Validation (5 decisions, grouped).
    private func makeRefinedGeometry(for run: GenerationEngine3Run) throws -> GenerationEngine3RefinedGeometry {
        let constructionContext = try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-r5p"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-r5p")
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-r5p")
        )
        var collection = GenerationEngine3GeometryRefinementDecisionCollection(context: refinementContext)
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
        return try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: collection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
    }

    /// Companion authorities required by QV / Annotation / Publication, aligned to PE geometry lineage.
    private func makeCompanionAuthorities(
        for run: GenerationEngine3Run
    ) throws -> (
        artworkRepresentation: GenerationEngine3ArtworkRepresentation,
        regionModel: GenerationEngine3RegionModel,
        authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity
    ) {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        let authoringPassIdentity = GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-r5p")
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-r5p"),
            authoringPassIdentity: authoringPassIdentity
        )
        var authoringCollection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.preservation.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:mass-a"
        )
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.detail.0"),
            category: .detail,
            confidence: .moderate,
            descriptor: "authoring.detail:essential-a"
        )
        let artworkRepresentation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let constructionContext = try GenerationEngine3RegionConstructionDecisionContext(
            coreIdentity: run.coreArtworkIdentity,
            configurationIdentity: run.configuration.identity,
            authoringPassIdentity: authoringPassIdentity,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-r5p")
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.regionIdentity.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:region-a",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.preservation.0"
            )
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.boundaryParticipation.0"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "construction.boundaryParticipation:edge-a-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.paletteRealisation.0"),
            category: .paletteRealisation,
            confidence: .moderate,
            descriptor: "construction.paletteRealisation:palette-a",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.preservation.0"
            )
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        return (artworkRepresentation, regionModel, authoringPassIdentity)
    }

    private func histogram<K: Hashable>(_ values: [K]) -> [(String, Int)] {
        var map: [K: Int] = [:]
        for value in values { map[value, default: 0] += 1 }
        return map
            .map { ("\($0.key)", $0.value) }
            .sorted { $0.0 < $1.0 }
    }

    // MARK: - Investigation

    func testR5P_LateStageDecisionCardinalityMeasurement() throws {
        let pipelineStart = Date()
        var run = makeRun()
        var diagnostics = GenerationEngine3DiagnosticCollector(runIdentity: run.runIdentity)
        let admittedSourceIdentity = try admit(&run, diagnostics: &diagnostics)

        let refinedGeometry = try makeRefinedGeometry(for: run)
        let companions = try makeCompanionAuthorities(for: run)

        var report: [String] = []
        report.append("=== E3.59 R5-T Phase 4 Final Cardinality Validation ===")
        report.append("Geometry: ordered=\(refinedGeometry.orderedDecisions.count) groups=\(refinedGeometry.groups.count) flat=\(refinedGeometry.groups.isEmpty)")

        // ----- PE -----
        let peStart = Date()
        var peCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: GenerationEngine3PaintabilityEvaluationDecisionContext(
                refinementContext: refinedGeometry.context,
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-r5p")
            )
        )
        let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-r5p")

        let peStrategyResult = try GenerationEngine3PaintabilityEvaluationStrategist.strategise(
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &peCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(peStrategy) = peStrategyResult else {
            return XCTFail("PE Strategy failed")
        }
        let pePrimaryResult = try GenerationEngine3PrimaryPaintabilityEvaluator.evaluate(
            strategy: peStrategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &peCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(pePrimary) = pePrimaryResult else {
            return XCTFail("PE Primary failed")
        }
        let peSecondaryResult = try GenerationEngine3SecondaryPaintabilityEvaluator.evaluate(
            primary: pePrimary,
            strategy: peStrategy,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: &peCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(peSecondary) = peSecondaryResult else {
            return XCTFail("PE Secondary failed")
        }
        let peAssemblyResult = try GenerationEngine3PaintabilityEvaluationAssembler.assemble(
            strategy: peStrategy,
            primary: pePrimary,
            secondary: peSecondary,
            refinedGeometry: refinedGeometry,
            evaluationPassIdentity: evaluationPass,
            into: &run,
            decisionCollection: peCollection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(peAssembly) = peAssemblyResult else {
            return XCTFail("PE Assembly failed")
        }
        let peCounts = StageCounts(
            strategy: peStrategy.count,
            primary: pePrimary.count,
            secondary: peSecondary.count,
            assembly: peAssembly.decisionCount,
            upstreamOrdered: refinedGeometry.orderedDecisions.count,
            productGroups: peAssembly.evaluation.groups.count,
            productFlat: peAssembly.evaluation.groups.isEmpty,
            strategyByKind: histogram(peStrategy.strategyDecisions.map(\.kind)),
            primaryByKind: histogram(pePrimary.primaryDecisions.map(\.kind)),
            secondaryByKind: histogram(peSecondary.secondaryDecisions.map(\.kind)),
            elapsedMs: Date().timeIntervalSince(peStart) * 1000
        )
        report.append("PE:\n\(peCounts)")
        XCTAssertEqual(
            peAssembly.decisionCount,
            peStrategy.count + pePrimary.count + peSecondary.count
        )

        let paintabilityEvaluation = peAssembly.evaluation
        let paintabilityBeforeLateStages = paintabilityEvaluation

        // ----- QV -----
        let qvStart = Date()
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-r5p")
        var qvCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: paintabilityEvaluation.context,
                authoringPassIdentity: companions.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )
        let qvCompact = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                sourceDomain: .paintabilityEvaluation,
                identity: GenerationEngine3LateStageCompactIdentityBinding(
                    artworkIdentity: paintabilityEvaluation.context.artworkIdentity,
                    runIdentity: paintabilityEvaluation.context.runIdentity,
                    sourceIdentity: paintabilityEvaluation.context.sourceIdentity,
                    configurationIdentity: paintabilityEvaluation.context.configurationIdentity
                ),
                passLineage: GenerationEngine3LateStageCompactPassLineage(
                    authoringPassIdentity: companions.authoringPassIdentity,
                    constructionPassIdentity: companions.regionModel.context.constructionPassIdentity,
                    refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
                    evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity
                )
            )
        )
        let peOrchestrationIDs = Set(
            paintabilityEvaluation.orderedDecisions
                .filter { $0.category == .evaluationPriority || $0.category == .confidence }
                .map(\.identifier)
        )
        XCTAssertTrue(
            peOrchestrationIDs.isDisjoint(
                with: Set(qvCompact.integrityDecisionIdentifierSet.orderedDecisionIdentifiers)
            )
        )
        let qvStrategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            compactAuthority: qvCompact,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &qvCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(qvStrategy) = qvStrategyResult else {
            return XCTFail("QV Strategy failed")
        }
        for _ in 1..<5 {
            var repeatedCollection = GenerationEngine3QualityValidationDecisionCollection(
                context: qvCollection.context
            )
            let repeatedResult = try GenerationEngine3QualityValidationStrategist.strategise(
                compactAuthority: qvCompact,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: companions.regionModel,
                artworkRepresentation: companions.artworkRepresentation,
                validationPassIdentity: validationPass,
                into: &run,
                decisionCollection: &repeatedCollection,
                diagnostics: &diagnostics
            )
            guard case let .strategised(repeatedStrategy) = repeatedResult else {
                return XCTFail("Repeated QV Strategy failed")
            }
            XCTAssertEqual(repeatedStrategy.strategyDecisions, qvStrategy.strategyDecisions)
            XCTAssertEqual(repeatedStrategy.count, qvStrategy.count)
        }
        let qvPrimaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: qvStrategy,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &qvCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(qvPrimary) = qvPrimaryResult else {
            return XCTFail("QV Primary failed")
        }
        let qvSecondaryResult = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: qvPrimary,
            strategy: qvStrategy,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &qvCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(qvSecondary) = qvSecondaryResult else {
            return XCTFail("QV Secondary failed")
        }
        let qvAssemblyResult = try GenerationEngine3QualityValidationAssembler.assemble(
            strategy: qvStrategy,
            primary: qvPrimary,
            secondary: qvSecondary,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: qvCollection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(qvAssembly) = qvAssemblyResult else {
            return XCTFail("QV Assembly failed")
        }
        let qvCounts = StageCounts(
            strategy: qvStrategy.count,
            primary: qvPrimary.count,
            secondary: qvSecondary.count,
            assembly: qvAssembly.decisionCount,
            upstreamOrdered: paintabilityEvaluation.orderedDecisions.count,
            productGroups: qvAssembly.validation.groups.count,
            productFlat: qvAssembly.validation.groups.isEmpty,
            strategyByKind: histogram(qvStrategy.strategyDecisions.map(\.kind)),
            primaryByKind: histogram(qvPrimary.primaryDecisions.map(\.kind)),
            secondaryByKind: histogram(qvSecondary.secondaryDecisions.map(\.kind)),
            elapsedMs: Date().timeIntervalSince(qvStart) * 1000
        )
        report.append("QV:\n\(qvCounts)")
        XCTAssertEqual(
            qvAssembly.decisionCount,
            qvStrategy.count + qvPrimary.count + qvSecondary.count
        )

        report.append("QV compact Strategy check: expected 5, actual \(qvStrategy.count)")
        report.append(
            "QV compact authority: boundary=1 anchors=1 integrity=\(qvCompact.integrityDecisionIdentifierSet.count) geometryIntegrity=\(qvCompact.geometrySourceIntegrity.count)"
        )
        XCTAssertLessThanOrEqual(qvStrategy.count, 5)
        XCTAssertEqual(qvStrategy.count, 5)
        XCTAssertEqual(qvStrategy.strategyDecisions.map(\.ordinal), Array(0..<UInt64(5)))
        XCTAssertTrue(
            qvStrategy.strategyDecisions.allSatisfy {
                $0.context.artworkIdentity == run.provenance.artworkIdentity
                    && $0.context.runIdentity == run.runIdentity
                    && $0.context.sourceIdentity == admittedSourceIdentity
                    && $0.context.configurationIdentity == run.configuration.identity
                    && $0.context.evaluationPassIdentity
                        == paintabilityEvaluation.context.evaluationPassIdentity
                    && $0.context.validationPassIdentity == validationPass
            }
        )
        guard case let .paintabilityEvaluation(_, qvAnchorID) =
            qvCompact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("QV compact authority anchor has wrong domain")
        }
        XCTAssertTrue(qvCompact.integrityDecisionIdentifierSet.contains(qvAnchorID))

        let qualityValidation = qvAssembly.validation
        let qualityValidationBeforeAnnotation = qualityValidation

        // ----- Annotation -----
        let annStart = Date()
        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-r5p-ann")
        var annCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: qualityValidation.context,
                planningPassIdentity: planningPass
            )
        )
        let annotationCompact =
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                qualityValidation,
                paintabilityEvaluation: paintabilityEvaluation,
                expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                    sourceDomain: .qualityValidation,
                    identity: GenerationEngine3LateStageCompactIdentityBinding(
                        artworkIdentity: qualityValidation.context.artworkIdentity,
                        runIdentity: qualityValidation.context.runIdentity,
                        sourceIdentity: qualityValidation.context.sourceIdentity,
                        configurationIdentity: qualityValidation.context.configurationIdentity
                    ),
                    passLineage: GenerationEngine3LateStageCompactPassLineage(
                        authoringPassIdentity: companions.authoringPassIdentity,
                        constructionPassIdentity: companions.regionModel.context.constructionPassIdentity,
                        refinementPassIdentity: refinedGeometry.context.refinementPassIdentity,
                        evaluationPassIdentity: paintabilityEvaluation.context.evaluationPassIdentity,
                        validationPassIdentity: qualityValidation.context.validationPassIdentity
                    )
                )
            )
        let qvOrchestrationIDs = Set(
            qualityValidation.orderedDecisions
                .filter { $0.category == .validationReadiness || $0.category == .confidence }
                .map(\.identifier)
        )
        XCTAssertTrue(
            qvOrchestrationIDs.isDisjoint(
                with: Set(annotationCompact.integrityDecisionIdentifierSet.orderedDecisionIdentifiers)
            )
        )
        let annStrategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            compactAuthority: annotationCompact,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &annCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(annStrategy) = annStrategyResult else {
            return XCTFail("Annotation Strategy failed")
        }
        for _ in 1..<5 {
            var repeatedCollection =
                GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
                    context: annCollection.context
                )
            let repeatedResult =
                try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
                    compactAuthority: annotationCompact,
                    qualityValidation: qualityValidation,
                    paintabilityEvaluation: paintabilityEvaluation,
                    refinedGeometry: refinedGeometry,
                    regionModel: companions.regionModel,
                    artworkRepresentation: companions.artworkRepresentation,
                    planningPassIdentity: planningPass,
                    into: &run,
                    decisionCollection: &repeatedCollection,
                    diagnostics: &diagnostics
                )
            guard case let .strategised(repeatedStrategy) = repeatedResult else {
                return XCTFail("Repeated Annotation Strategy failed")
            }
            XCTAssertEqual(repeatedStrategy.strategyDecisions, annStrategy.strategyDecisions)
            XCTAssertEqual(repeatedStrategy.count, annStrategy.count)
        }
        let annPrimaryResult = try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: annStrategy,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &annCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(annPrimary) = annPrimaryResult else {
            return XCTFail("Annotation Primary failed")
        }
        let annSecondaryResult = try GenerationEngine3SecondaryAnnotationAndLabelPlanner.evaluate(
            primary: annPrimary,
            strategy: annStrategy,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &annCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(annSecondary) = annSecondaryResult else {
            return XCTFail("Annotation Secondary failed")
        }
        let annAssemblyResult = try GenerationEngine3AnnotationAndLabelPlanningAssembler.assemble(
            strategy: annStrategy,
            primary: annPrimary,
            secondary: annSecondary,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: annCollection,
            diagnostics: &diagnostics
        )
        guard case let .assembled(annAssembly) = annAssemblyResult else {
            return XCTFail("Annotation Assembly failed")
        }
        let annCounts = StageCounts(
            strategy: annStrategy.count,
            primary: annPrimary.count,
            secondary: annSecondary.count,
            assembly: annAssembly.decisionCount,
            upstreamOrdered: qualityValidation.orderedDecisions.count,
            productGroups: annAssembly.planning.groups.count,
            productFlat: annAssembly.planning.groups.isEmpty,
            strategyByKind: histogram(annStrategy.strategyDecisions.map(\.kind)),
            primaryByKind: histogram(annPrimary.primaryDecisions.map(\.kind)),
            secondaryByKind: histogram(annSecondary.secondaryDecisions.map(\.kind)),
            elapsedMs: Date().timeIntervalSince(annStart) * 1000
        )
        report.append("Annotation:\n\(annCounts)")
        XCTAssertEqual(
            annAssembly.decisionCount,
            annStrategy.count + annPrimary.count + annSecondary.count
        )

        report.append("Annotation compact Strategy check: expected 5, actual \(annStrategy.count)")
        report.append(
            "Annotation compact authority: boundary=1 anchors=1 integrity=\(annotationCompact.integrityDecisionIdentifierSet.count)"
        )
        XCTAssertLessThanOrEqual(annStrategy.count, 5)
        XCTAssertEqual(annStrategy.count, 5)
        XCTAssertEqual(annStrategy.strategyDecisions.map(\.ordinal), Array(0..<UInt64(5)))
        XCTAssertTrue(
            annStrategy.strategyDecisions.allSatisfy {
                $0.context.artworkIdentity == run.provenance.artworkIdentity
                    && $0.context.runIdentity == run.runIdentity
                    && $0.context.sourceIdentity == admittedSourceIdentity
                    && $0.context.configurationIdentity == run.configuration.identity
                    && $0.context.validationPassIdentity
                        == qualityValidation.context.validationPassIdentity
                    && $0.context.planningPassIdentity == planningPass
            }
        )
        guard case let .qualityValidation(_, annotationAnchorID) =
            annotationCompact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Annotation compact authority anchor has wrong domain")
        }
        XCTAssertTrue(
            annotationCompact.integrityDecisionIdentifierSet.contains(annotationAnchorID)
        )

        let planning = annAssembly.planning
        let planningBeforePublication = planning

        // ----- Publication -----
        // Cardinality via policy.proposals (no collection recording). Full Publication
        // recording at this scale is dominated by O(n²) collection append/sort and is
        // what made the abandoned R5 run take ~42 minutes — out of scope for R5-P.
        let pubStart = Date()
        let publicationCompact =
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                planning,
                qualityValidation: qualityValidation,
                expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                    sourceDomain: .labelPlanning,
                    identity: GenerationEngine3LateStageCompactIdentityBinding(
                        artworkIdentity: planning.context.artworkIdentity,
                        runIdentity: planning.context.runIdentity,
                        sourceIdentity: planning.context.sourceIdentity,
                        configurationIdentity: planning.context.configurationIdentity
                    ),
                    passLineage: GenerationEngine3LateStageCompactPassLineage(
                        authoringPassIdentity: planning.context.authoringPassIdentity,
                        constructionPassIdentity: planning.context.constructionPassIdentity,
                        refinementPassIdentity: planning.context.refinementPassIdentity,
                        evaluationPassIdentity: planning.context.evaluationPassIdentity,
                        validationPassIdentity: planning.context.validationPassIdentity,
                        planningPassIdentity: planning.context.planningPassIdentity
                    )
                )
            )
        let planningOrchestrationIDs = Set(
            planning.orderedDecisions
                .filter { $0.category == .planningReadiness || $0.category == .confidence }
                .map(\.identifier)
        )
        XCTAssertTrue(
            planningOrchestrationIDs.isDisjoint(
                with: Set(
                    publicationCompact.integrityDecisionIdentifierSet.orderedDecisionIdentifiers
                )
            )
        )
        let publicationPass =
            GenerationEngine3PublicationPassIdentity("publication-pass-r5t-phase4")
        var publicationCollection = GenerationEngine3PublicationDecisionCollection(
            context: GenerationEngine3PublicationDecisionContext(
                planningContext: planning.context,
                publicationPassIdentity: publicationPass
            )
        )
        let publicationStrategyResult = try GenerationEngine3PublicationStrategist.strategise(
            compactAuthority: publicationCompact,
            annotationAndLabelPlanning: planning,
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: companions.regionModel,
            artworkRepresentation: companions.artworkRepresentation,
            publicationPassIdentity: publicationPass,
            into: &run,
            decisionCollection: &publicationCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(publicationStrategy) = publicationStrategyResult else {
            return XCTFail("Publication Strategy failed")
        }
        for _ in 1..<5 {
            var repeatedCollection = GenerationEngine3PublicationDecisionCollection(
                context: publicationCollection.context
            )
            let repeatedResult = try GenerationEngine3PublicationStrategist.strategise(
                compactAuthority: publicationCompact,
                annotationAndLabelPlanning: planning,
                qualityValidation: qualityValidation,
                paintabilityEvaluation: paintabilityEvaluation,
                refinedGeometry: refinedGeometry,
                regionModel: companions.regionModel,
                artworkRepresentation: companions.artworkRepresentation,
                publicationPassIdentity: publicationPass,
                into: &run,
                decisionCollection: &repeatedCollection,
                diagnostics: &diagnostics
            )
            guard case let .strategised(repeatedStrategy) = repeatedResult else {
                return XCTFail("Repeated Publication Strategy failed")
            }
            XCTAssertEqual(
                repeatedStrategy.strategyDecisions,
                publicationStrategy.strategyDecisions
            )
            XCTAssertEqual(repeatedStrategy.count, publicationStrategy.count)
        }
        let publicationStrategyDecisions = publicationStrategy.strategyDecisions
        let pubStrategyByKind = histogram(publicationStrategyDecisions.map(\.kind))
        report.append(
            "Publication Strategy (measured) = \(publicationStrategyDecisions.count)"
        )
        report.append("  Publication Strategy by kind:")
        for (k, v) in pubStrategyByKind { report.append("    \(k): \(v)") }
        report.append(
            "Publication compact Strategy check: expected 5, actual \(publicationStrategyDecisions.count)"
        )
        report.append(
            "Publication compact authority: boundary=1 anchors=1 integrity=\(publicationCompact.integrityDecisionIdentifierSet.count)"
        )
        XCTAssertLessThanOrEqual(publicationStrategyDecisions.count, 5)
        XCTAssertEqual(publicationStrategyDecisions.count, 5)
        XCTAssertEqual(publicationStrategyDecisions.map(\.ordinal), Array(0..<UInt64(5)))
        XCTAssertTrue(
            publicationStrategyDecisions.allSatisfy {
                $0.context.artworkIdentity == run.provenance.artworkIdentity
                    && $0.context.runIdentity == run.runIdentity
                    && $0.context.sourceIdentity == admittedSourceIdentity
                    && $0.context.configurationIdentity == run.configuration.identity
                    && $0.context.planningPassIdentity == planning.context.planningPassIdentity
                    && $0.context.publicationPassIdentity == publicationPass
            }
        )
        guard case let .labelPlanning(_, publicationAnchorID) =
            publicationCompact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Publication compact authority anchor has wrong domain")
        }
        XCTAssertTrue(
            publicationCompact.integrityDecisionIdentifierSet.contains(publicationAnchorID)
        )

        // Project Primary/Secondary/Assembly using the measured QV and Annotation shape:
        // Primary ≈ dims + orchestration mirroring Strategy sequencing/priority/order/ready/conf
        // Secondary ≈ relationships + same orchestration (+ pairs when R>1)
        // With R=1, Annotation Secondary pairs collapse to singleton fallbacks.
        let pubStrategyCount = publicationStrategyDecisions.count
        let N_plan = planning.orderedDecisions.count
        let pubSeqLike = publicationStrategyDecisions.filter {
            $0.kind == .publicationSequencing || $0.kind == .publicationOrder
        }.count
        let pubPri = publicationStrategyDecisions.filter { $0.kind == .publicationPriority }.count
        let pubReady = publicationStrategyDecisions.filter { $0.kind == .publicationReadiness }.count
        let pubConf = publicationStrategyDecisions.filter { $0.kind == .publicationConfidence }.count
        // 6 dimension kinds (1 each) + orchestration
        let projectedPubPrimary = 6 + pubSeqLike + pubPri + pubReady + pubConf
        // Secondary: 5 singleton relationship kinds + 2 pair kinds (C(k,2) over ~3 primary
        // component kinds ≈ 3 pairs each when Primary dims recorded) + orchestration.
        // Pair sources are Primary decisions of selected kinds — after Primary runs those
        // are the 6 dims (eligibility/completeness/structure/rep/component/projection).
        // Pair kinds use 3-of-those subsets → C(3,2)=3 pairs per pair-kind → 6 pair decisions,
        // plus 5 singleton relationships + orchestration.
        let projectedPubSecondary = 5 + 6 + pubSeqLike + pubPri + pubReady + pubConf
        let projectedPubAssembly = pubStrategyCount + projectedPubPrimary + projectedPubSecondary
        report.append("Publication Primary projected = \(projectedPubPrimary)")
        report.append("Publication Secondary projected = \(projectedPubSecondary)")
        report.append("Publication Assembly projected = \(projectedPubAssembly)")
        report.append(
            "Publication Strategy elapsedMs=\(String(format: "%.1f", Date().timeIntervalSince(pubStart) * 1000))"
        )
        report.append(
            "NOTE: Publication Primary/Secondary/Assembly above are derived from validated policy shape; Strategy is measured."
        )

        // Growth ratios
        report.append("=== Growth ratios (Assembly_n / Assembly_{n-1}) ===")
        report.append(
            "QV/PE = \(String(format: "%.2f", Double(qvCounts.assembly) / Double(peCounts.assembly)))"
        )
        report.append(
            "Annotation/QV = \(String(format: "%.2f", Double(annCounts.assembly) / Double(qvCounts.assembly)))"
        )
        report.append(
            "Publication(projected)/Annotation = \(String(format: "%.2f", Double(projectedPubAssembly) / Double(annCounts.assembly)))"
        )
        report.append(
            "Publication(projected)/PE = \(String(format: "%.2f", Double(projectedPubAssembly) / Double(peCounts.assembly)))"
        )
        report.append("N_plan for Publication Strategy = \(N_plan)")
        report.append("Fixture dimensions: geometry decisions=5, groups=5")
        report.append("Source decision count (PE Assembly) = \(peAssembly.decisionCount)")
        report.append(
            "Compact authorities = 3; integrity references = \(qvCompact.integrityDecisionIdentifierSet.count),\(annotationCompact.integrityDecisionIdentifierSet.count),\(publicationCompact.integrityDecisionIdentifierSet.count); anchors = 1,1,1"
        )
        report.append(
            "Full measured-through-Publication-Strategy runtimeMs=\(String(format: "%.1f", Date().timeIntervalSince(pipelineStart) * 1000))"
        )

        // Also record Annotation Primary proposals via policy for cross-check (already recorded).
        _ = pubStrategyCount

        let text = report.joined(separator: "\n")
        print(text)

        let attachment = XCTAttachment(string: text)
        attachment.name = "E3.59-R5P-Cardinality-Report"
        attachment.lifetime = .keepAlways
        add(attachment)

        let outURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("e359-r5p-cardinality-report.txt")
        try text.write(to: outURL, atomically: true, encoding: .utf8)

        // PE remains unchanged; Phase 3 asserts only compact Strategy cardinality.
        XCTAssertEqual(peCounts.assembly, 105, text)
        XCTAssertGreaterThan(peCounts.assembly, qvStrategy.count, text)
        XCTAssertGreaterThan(qvCounts.assembly, annStrategy.count, text)
        XCTAssertGreaterThan(annCounts.assembly, publicationStrategyDecisions.count, text)
        XCTAssertEqual(qvStrategy.count, 5, text)
        XCTAssertEqual(annStrategy.count, 5, text)
        XCTAssertEqual(publicationStrategyDecisions.count, 5, text)
        XCTAssertTrue(peCounts.productFlat && qvCounts.productFlat && annCounts.productFlat, text)
        XCTAssertEqual(paintabilityEvaluation, paintabilityBeforeLateStages, text)
        XCTAssertEqual(qualityValidation, qualityValidationBeforeAnnotation, text)
        XCTAssertEqual(planning, planningBeforePublication, text)
    }
}
