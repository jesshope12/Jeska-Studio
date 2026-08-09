//
//  GenerationEngine3PrimaryAnnotationAndLabelPlanningTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Primary Annotation & Label Planning.
//  No Secondary, Assembly, planningReady publication, Publication, or rendering.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3PrimaryAnnotationAndLabelPlanningTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedBundle {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let qualityValidation: GenerationEngine3QualityValidation
        let strategy: GenerationEngine3AnnotationAndLabelPlanningStrategy
        var decisionCollection: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection
        let planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity
    }

    private func makeRun(
        runID: String = "run-primary-annotation-label-planning",
        artworkID: String = "artwork-primary-annotation-label-planning",
        configID: String = "config-primary-annotation-label-planning"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-primary-annotation-label-planning"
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
        reference: String = "fixture-primary-annotation-label-planning-1"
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
                detail: "Test fixture admission failed for Primary Annotation & Label Planning."
            )
        }
    }

    private func prepareStrategyBundle(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-primary-annotation-label-planning-1",
        constructionPassID: String = "construction-pass-primary-annotation-label-planning-1",
        refinementPassID: String = "refinement-pass-primary-annotation-label-planning-1",
        evaluationPassID: String = "evaluation-pass-primary-annotation-label-planning-1",
        validationPassID: String = "validation-pass-primary-annotation-label-planning-1",
        planningPassID: String = "planning-pass-primary-annotation-label-planning-1",
        reference: String = "fixture-primary-annotation-label-planning-1",
        includePaletteRealisation: Bool = true,
        includeRegionReadability: Bool = true,
        includeRegionIdentity: Bool = true,
        validationConfidence: GenerationEngine3QualityValidationConfidence = .strong,
        validationState: GenerationEngine3QualityValidationState = .validationReady,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady
    ) throws -> AdmittedBundle {
        if run.lifecycleStage == .sourced {
            try admit(&run, diagnostics: &diagnostics, reference: reference)
        }

        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "artwork-planning-pass-primary-annotation-label-planning-1"
            ),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID)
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

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        if includeRegionIdentity {
            try constructionCollection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.regionIdentity.0"),
                category: .regionIdentity,
                confidence: .strong,
                descriptor: "construction.regionIdentity:region-a",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.preservation.0"
                )
            )
        }
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.boundaryParticipation.0"),
            category: .boundaryParticipation,
            confidence: .moderate,
            descriptor: "construction.boundaryParticipation:edge-a-b",
            sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                "authoring.detail.0"
            )
        )
        if includePaletteRealisation {
            try constructionCollection.record(
                identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.paletteRealisation.0"),
                category: .paletteRealisation,
                confidence: .moderate,
                descriptor: "construction.paletteRealisation:palette-a",
                sourceAuthoringDecisionIdentifier: GenerationEngine3AuthoringDecisionIdentifier(
                    "authoring.preservation.0"
                )
            )
        }
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )

        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity(refinementPassID)
        )
        var refinementCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.geometryForm.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "primaryGeometryRefinement.geometryForm:mass-a",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                includeRegionIdentity ? "construction.regionIdentity.0" : "construction.boundaryParticipation.0"
            )
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.boundaryQuality.0"),
            category: .boundaryQuality,
            confidence: .moderate,
            descriptor: "primaryGeometryRefinement.boundaryQuality:edge-a-b",
            sourceRegionConstructionDecisionIdentifier: GenerationEngine3RegionConstructionDecisionIdentifier(
                "construction.boundaryParticipation.0"
            )
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: refinementCollection,
            refinementConfidence: .strong,
            refinementState: refinementState
        )

        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(evaluationPassID)
        )
        var evaluationCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionUsability.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "primaryPaintabilityEvaluation.regionUsability:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.geometryForm.0"
            )
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionAccessibility.0"),
            category: .regionAccessibility,
            confidence: .moderate,
            descriptor: "primaryPaintabilityEvaluation.regionAccessibility:region-a",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.boundaryQuality.0"
            )
        )
        if includeRegionReadability {
            try evaluationCollection.record(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.regionReadability.0"),
                category: .regionReadability,
                confidence: .moderate,
                descriptor: "primaryPaintabilityEvaluation.regionReadability:region-a",
                sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "refinement.geometryForm.0"
                )
            )
        }
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: evaluationState
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            validationPassIdentity: validationPass
        )
        var validationCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: validationContext
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.overallCoherence.0"),
            category: .overallCoherence,
            confidence: .strong,
            descriptor: "primaryQualityValidation.overallCoherence:artwork",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.regionCompleteness.0"),
            category: .regionCompleteness,
            confidence: .moderate,
            descriptor: "primaryQualityValidation.regionCompleteness:regions",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionAccessibility.0"
            )
        )
        try validationCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("validation.paintabilityResultIntegrity.0"),
            category: .paintabilityResultIntegrity,
            confidence: .moderate,
            descriptor: "secondaryQualityValidation.paintabilityResultIntegrity:page",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation.regionUsability.0"
            )
        )
        let qualityValidation = try GenerationEngine3QualityValidation(
            context: validationContext,
            decisions: validationCollection,
            validationConfidence: validationConfidence,
            validationState: validationState
        )

        let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity(planningPassID)
        var decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
                validationContext: validationContext,
                planningPassIdentity: planningPass
            )
        )

        let strategyResult = try GenerationEngine3AnnotationAndLabelPlanningStrategist.strategise(
            qualityValidation: qualityValidation,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            planningPassIdentity: planningPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .labelPlanning,
                kind: .contractUnmet,
                detail: "Test fixture Annotation & Label Planning Strategy failed for Primary planning."
            )
        }

        return AdmittedBundle(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            qualityValidation: qualityValidation,
            strategy: strategy,
            decisionCollection: decisionCollection,
            planningPass: planningPass
        )
    }

    private func evaluatePrimary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        bundle: inout AdmittedBundle,
        policy: GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy = .default,
        planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil
    ) throws -> GenerationEngine3PrimaryAnnotationAndLabelPlanningResult {
        try GenerationEngine3PrimaryAnnotationAndLabelPlanner.evaluate(
            strategy: bundle.strategy,
            qualityValidation: bundle.qualityValidation,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            refinedGeometry: bundle.refinedGeometry,
            regionModel: bundle.regionModel,
            artworkRepresentation: bundle.artworkRepresentation,
            policy: policy,
            planningPassIdentity: planningPass ?? bundle.planningPass,
            into: &run,
            decisionCollection: &bundle.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    // MARK: - Decision creation

    func testPrimaryAnnotationAndLabelPlanningDecisionCreation() throws {
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1")
        )
        let sourceValidation = GenerationEngine3QualityValidationDecisionIdentifier(
            "validation.overallCoherence.0"
        )
        let sourceStrategy = GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
            "annotationAndLabelPlanningStrategy.annotationPlanningReadiness.0"
        )
        let framework = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                "primaryAnnotationAndLabelPlanning.primaryLabelAssociation.region-a.satisfied.0"
            ),
            category: .labelAssociation,
            confidence: .moderate,
            context: planningContext,
            ordinal: 0,
            descriptor: "primaryAnnotationAndLabelPlanning.primaryLabelAssociation:region-a.satisfied:token",
            labelAssociation: GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                regionIdentityDescriptor: "region-a",
                labelIdentityDescriptor: "1",
                colourIdentityDescriptor: "palette-a"
            ),
            sourceQualityValidationDecisionIdentifier: sourceValidation
        )

        let primary = try GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision(
            kind: .primaryLabelAssociation,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy
        )

        XCTAssertEqual(primary.kind, .primaryLabelAssociation)
        XCTAssertEqual(primary.decision, framework)
        XCTAssertEqual(primary.confidence, .moderate)
        XCTAssertEqual(primary.sourceQualityValidationDecisionIdentifier, sourceValidation)
        XCTAssertEqual(primary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(primary.labelAssociation?.regionIdentityDescriptor, "region-a")
        XCTAssertEqual(primary.labelAssociation?.labelIdentityDescriptor, "1")
        XCTAssertEqual(
            GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision.owningDomain,
            .labelPlanning
        )
    }

    func testPrimaryAnnotationAndLabelPlanningDecisionRejectsMismatchedCategory() {
        let planningContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1"),
            planningPassIdentity: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-1")
        )
        let decision = GenerationEngine3AnnotationAndLabelPlanningDecision(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("decision-wrong-category"),
            category: .labelPlacement,
            confidence: .strong,
            context: planningContext,
            ordinal: 0,
            descriptor: "not-label-association",
            sourceQualityValidationDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "validation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3PrimaryAnnotationAndLabelPlanningDecision(
                kind: .primaryLabelAssociation,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(
                    "strategy-1"
                )
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .labelPlanning)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testPrimaryAnnotationAndLabelPlanningKindCatalogue() {
        let expected: [GenerationEngine3PrimaryAnnotationAndLabelPlanningKind] = [
            .primaryAnnotationEligibility,
            .primaryAnnotationAssociation,
            .primaryAnnotationOrdering,
            .primaryAnnotationPriority,
            .primaryLabelEligibility,
            .primaryLabelAssociation,
            .primaryLabelPlacement,
            .primaryLabelReadability,
            .primaryLabelOrdering,
            .primaryLabelPriority,
            .primaryPlanningOrdering,
            .primaryPlanningPriority,
            .primaryPlanningReadiness,
            .primaryPlanningConfidence,
        ]
        XCTAssertEqual(GenerationEngine3PrimaryAnnotationAndLabelPlanningKind.allCases, expected)
    }

    // MARK: - Successful evaluation

    func testPrimaryAnnotationAndLabelPlannerEvaluatesAnnotationAndLabelPlanningKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let strategyBefore = bundle.strategy
        let qualityBefore = bundle.qualityValidation
        let paintabilityBefore = bundle.paintabilityEvaluation
        let geometryBefore = bundle.refinedGeometry
        let regionBefore = bundle.regionModel
        let representationBefore = bundle.artworkRepresentation
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let strategyCountBefore = bundle.strategy.count
        let collectionCountBefore = bundle.decisionCollection.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        XCTAssertFalse(primary.isEmpty)
        XCTAssertEqual(primary.planningPassIdentity, bundle.planningPass)
        XCTAssertEqual(primary.validationState, .validationReady)
        XCTAssertEqual(primary.planningState, .coherent)
        XCTAssertNotEqual(primary.planningState, .planningReady)

        XCTAssertTrue(primary.kinds.contains(.primaryAnnotationEligibility))
        XCTAssertTrue(primary.kinds.contains(.primaryAnnotationAssociation))
        XCTAssertTrue(primary.kinds.contains(.primaryAnnotationOrdering))
        XCTAssertTrue(primary.kinds.contains(.primaryAnnotationPriority))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelEligibility))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelAssociation))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelPlacement))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelReadability))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelOrdering))
        XCTAssertTrue(primary.kinds.contains(.primaryLabelPriority))
        XCTAssertTrue(primary.kinds.contains(.primaryPlanningOrdering))
        XCTAssertTrue(primary.kinds.contains(.primaryPlanningPriority))
        XCTAssertTrue(primary.kinds.contains(.primaryPlanningReadiness))
        XCTAssertTrue(primary.kinds.contains(.primaryPlanningConfidence))

        for decision in primary.primaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("primaryAnnotationAndLabelPlanning."))
            XCTAssertNotNil(decision.sourceQualityValidationDecisionIdentifier)
            XCTAssertTrue(
                bundle.strategy.strategyDecisions.map(\.identifier)
                    .contains(decision.sourceStrategyDecisionIdentifier)
            )
        }

        XCTAssertEqual(bundle.decisionCollection.count, collectionCountBefore + primary.count)
        XCTAssertEqual(bundle.strategy.count, strategyCountBefore)
        XCTAssertEqual(bundle.strategy, strategyBefore)
        XCTAssertEqual(bundle.qualityValidation, qualityBefore)
        XCTAssertEqual(bundle.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(bundle.refinedGeometry, geometryBefore)
        XCTAssertEqual(bundle.regionModel, regionBefore)
        XCTAssertEqual(bundle.artworkRepresentation, representationBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)
    }

    func testPrimaryLabelAssociationIsPresentAndDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        let associations = primary.primaryDecisions
            .filter { $0.kind == .primaryLabelAssociation }
            .compactMap(\.labelAssociation)

        XCTAssertFalse(associations.isEmpty)
        XCTAssertEqual(associations.map(\.regionIdentityDescriptor), ["region-a"])
        XCTAssertEqual(associations.map(\.labelIdentityDescriptor), ["1"])
        XCTAssertEqual(associations.map(\.colourIdentityDescriptor), ["palette-a"])
    }

    func testPrimaryLabelPlacementIsPresentWithPlannedOrCandidateStatus() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        let placements = primary.primaryDecisions
            .filter { $0.kind == .primaryLabelPlacement }

        XCTAssertFalse(placements.isEmpty)
        for decision in placements {
            let placement = try XCTUnwrap(decision.labelPlacement)
            XCTAssertTrue(placement.status == .planned || placement.status == .candidate)
            XCTAssertTrue(placement.positionDescriptor.hasPrefix("region-interior:"))
            XCTAssertEqual(placement.orientationDescriptor, "upright")
            XCTAssertEqual(placement.rationaleDescriptor, "primary-direct-region-placement")
            XCTAssertFalse(placement.positionDescriptor.contains("render"))
            XCTAssertFalse(placement.positionDescriptor.contains("font"))
            XCTAssertFalse(decision.descriptor.contains("rendered"))
        }
    }

    func testPrimaryAnnotationAndLabelPlannerRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(
            kinds: [.primaryLabelAssociation, .primaryPlanningConfidence]
        )

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        XCTAssertFalse(primary.kinds.contains(where: {
            $0 != .primaryLabelAssociation && $0 != .primaryPlanningConfidence
        }))
    }

    func testPrimaryPreservesStrategyDecisionsInCollection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let strategyIDs = Set(bundle.strategy.strategyDecisions.map(\.identifier))

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case .evaluated = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        let collectionIDs = Set(bundle.decisionCollection.ordered.map(\.identifier))
        XCTAssertTrue(strategyIDs.isSubset(of: collectionIDs))
    }

    func testPrimaryConfidenceIsWeakestAndDoesNotUpgradeUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            validationConfidence: .moderate
        )
        let validationConfidenceBefore = bundle.qualityValidation.validationConfidence

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        let expected = try GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(
            from: primary.primaryDecisions
        )
        XCTAssertEqual(primary.planningConfidence, expected)
        XCTAssertEqual(bundle.qualityValidation.validationConfidence, validationConfidenceBefore)
        XCTAssertEqual(
            GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy.planningConfidence(from: .moderate),
            .moderate
        )
        XCTAssertNotEqual(primary.planningConfidence, .strong)
    }

    // MARK: - Fail-closed

    func testPrimaryRejectsWhenStrategyEmpty() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let emptyStrategy = GenerationEngine3AnnotationAndLabelPlanningStrategy(
            sourceIdentity: bundle.strategy.sourceIdentity,
            authoringPassIdentity: bundle.strategy.authoringPassIdentity,
            constructionPassIdentity: bundle.strategy.constructionPassIdentity,
            refinementPassIdentity: bundle.strategy.refinementPassIdentity,
            evaluationPassIdentity: bundle.strategy.evaluationPassIdentity,
            validationPassIdentity: bundle.strategy.validationPassIdentity,
            planningPassIdentity: bundle.strategy.planningPassIdentity,
            configurationIdentity: bundle.strategy.configurationIdentity,
            runIdentity: bundle.strategy.runIdentity,
            validationConfidence: bundle.strategy.validationConfidence,
            validationState: bundle.strategy.validationState,
            strategyDecisions: []
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: bundle.qualityValidation,
            strategy: emptyStrategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsNonValidationReadyQualityValidation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let nonReadyQV = try GenerationEngine3QualityValidation(
            context: bundle.qualityValidation.context,
            decisions: bundle.qualityValidation.decisions,
            validationConfidence: .strong,
            validationState: .coherent
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: nonReadyQV,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Quality Validation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let nonReadyPE = try GenerationEngine3PaintabilityEvaluation(
            context: bundle.paintabilityEvaluation.context,
            decisions: bundle.paintabilityEvaluation.decisions,
            evaluationConfidence: .strong,
            evaluationState: .coherent
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: nonReadyPE,
            qualityValidation: bundle.qualityValidation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let nonReadyGeometry = try GenerationEngine3RefinedGeometry(
            context: bundle.refinedGeometry.context,
            decisions: bundle.refinedGeometry.decisions,
            refinementConfidence: .strong,
            refinementState: .coherent
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: nonReadyGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: bundle.qualityValidation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-evaluation-ready Refined Geometry")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let emptyRegion = GenerationEngine3RegionModel(
            context: bundle.regionModel.context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        bundle = AdmittedBundle(
            artworkRepresentation: bundle.artworkRepresentation,
            regionModel: emptyRegion,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: bundle.qualityValidation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: bundle.artworkRepresentation.context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        bundle = AdmittedBundle(
            artworkRepresentation: emptyRepresentation,
            regionModel: bundle.regionModel,
            refinedGeometry: bundle.refinedGeometry,
            paintabilityEvaluation: bundle.paintabilityEvaluation,
            qualityValidation: bundle.qualityValidation,
            strategy: bundle.strategy,
            decisionCollection: bundle.decisionCollection,
            planningPass: bundle.planningPass
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMissingRegionIdentityWhenLabelKindsEnabled() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            includeRegionIdentity: false
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection when regionIdentity evidence is absent")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(error.detail.contains("regionIdentity"))
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsMismatchedPlanningPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            planningPassID: "planning-pass-a"
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-b")
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched planning pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let mismatchedContext = GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: bundle.decisionCollection.context.artworkIdentity,
            runIdentity: bundle.decisionCollection.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched"),
            configurationIdentity: bundle.decisionCollection.context.configurationIdentity,
            authoringPassIdentity: bundle.decisionCollection.context.authoringPassIdentity,
            constructionPassIdentity: bundle.decisionCollection.context.constructionPassIdentity,
            refinementPassIdentity: bundle.decisionCollection.context.refinementPassIdentity,
            evaluationPassIdentity: bundle.decisionCollection.context.evaluationPassIdentity,
            validationPassIdentity: bundle.decisionCollection.context.validationPassIdentity,
            planningPassIdentity: bundle.planningPass
        )
        bundle.decisionCollection = GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
            context: mismatchedContext
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsEmptyPolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(kinds: [])
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty policy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    func testPrimaryRejectsDuplicatePolicyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let policy = GenerationEngine3PrimaryAnnotationAndLabelPlanningPolicy(
            kinds: [.primaryLabelAssociation, .primaryLabelAssociation]
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            policy: policy
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for duplicate policy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertEqual(bundle.decisionCollection, durableBefore)
    }

    // MARK: - Working collection / diagnostics / determinism

    func testPrimaryWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let preexisting = try bundle.decisionCollection.record(
            identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("preexisting.decision"),
            category: .planningReadiness,
            confidence: .moderate,
            descriptor: "preexisting.seed",
            sourceQualityValidationDecisionIdentifier: bundle.qualityValidation.orderedDecisions.first?.identifier
        )
        let durableBefore = bundle.decisionCollection

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle,
            planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-pass-wrong")
        )

        guard case .rejected = result else {
            return XCTFail("Expected fail-closed rejection leaving durable collection unchanged")
        }

        XCTAssertEqual(bundle.decisionCollection, durableBefore)
        XCTAssertTrue(
            bundle.decisionCollection.ordered.contains { $0.identifier == preexisting.identifier }
        )
    }

    func testPrimaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)
        let diagnosticsBefore = run.diagnostics.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .labelPlanning)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["primaryAnnotationAndLabelPlanningDecisionCount"],
            String(primary.count)
        )
        XCTAssertEqual(last.metadata.entries["planningState"], primary.planningState.rawValue)
        XCTAssertNotEqual(last.metadata.entries["planningState"], "planningReady")
        XCTAssertEqual(
            last.metadata.entries["planningConfidence"],
            primary.planningConfidence.rawValue
        )
    }

    func testPrimaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(
            into: &run,
            diagnostics: &diagnostics,
            includeRegionIdentity: false
        )
        let diagnosticsBefore = run.diagnostics.count

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection diagnostics")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .labelPlanning)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    func testPrimaryAnnotationAndLabelPlanningIsRepeatableAcrossFiveExecutions() throws {
        var primaries: [GenerationEngine3PrimaryAnnotationAndLabelPlanning] = []

        for index in 0..<5 {
            var run = makeRun(runID: "run-primary-annotation-label-planning-\(index)")
            var diagnostics = makeCollector(for: run)
            var bundle = try prepareStrategyBundle(
                into: &run,
                diagnostics: &diagnostics,
                authoringPassID: "authoring-pass-repeat",
                constructionPassID: "construction-pass-repeat",
                refinementPassID: "refinement-pass-repeat",
                evaluationPassID: "evaluation-pass-repeat",
                validationPassID: "validation-pass-repeat",
                planningPassID: "planning-pass-repeat",
                reference: "fixture-primary-annotation-label-planning-repeat"
            )

            let result = try evaluatePrimary(
                run: &run,
                diagnostics: &diagnostics,
                bundle: &bundle
            )

            guard case let .evaluated(primary) = result else {
                return XCTFail("Expected successful Primary Annotation & Label Planning on iteration \(index)")
            }
            primaries.append(primary)
        }

        let first = try XCTUnwrap(primaries.first)
        for primary in primaries.dropFirst() {
            XCTAssertEqual(primary.count, first.count)
            XCTAssertEqual(primary.kinds, first.kinds)
            XCTAssertEqual(
                primary.primaryDecisions.map(\.identifier),
                first.primaryDecisions.map(\.identifier)
            )
            XCTAssertEqual(
                primary.primaryDecisions.map(\.descriptor),
                first.primaryDecisions.map(\.descriptor)
            )
            XCTAssertEqual(
                primary.primaryDecisions.map(\.labelAssociation),
                first.primaryDecisions.map(\.labelAssociation)
            )
            XCTAssertEqual(
                primary.primaryDecisions.map(\.labelPlacement),
                first.primaryDecisions.map(\.labelPlacement)
            )
            XCTAssertEqual(primary.planningConfidence, first.planningConfidence)
            XCTAssertEqual(primary.planningState, first.planningState)
            XCTAssertEqual(
                primary.primaryDecisions.map(\.sourceStrategyDecisionIdentifier),
                first.primaryDecisions.map(\.sourceStrategyDecisionIdentifier)
            )
            XCTAssertEqual(
                primary.primaryDecisions.map(\.sourceQualityValidationDecisionIdentifier),
                first.primaryDecisions.map(\.sourceQualityValidationDecisionIdentifier)
            )
        }
    }

    // MARK: - Boundaries

    func testPrimaryDoesNotProducePlanningReadyOrLabelCollision() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case let .evaluated(primary) = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        XCTAssertNotEqual(primary.planningState, .planningReady)
        XCTAssertEqual(
            GenerationEngine3PrimaryAnnotationAndLabelPlanning.owningDomain,
            .labelPlanning
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3PrimaryAnnotationAndLabelPlanning.self),
            ObjectIdentifier(GenerationEngine3AnnotationAndLabelPlanning.self)
        )
        XCTAssertEqual(bundle.decisionCollection.decisions(in: .labelCollision).count, 0)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .labelPlan), .absent)

        for decision in primary.primaryDecisions where decision.kind == .primaryPlanningReadiness {
            XCTAssertFalse(decision.descriptor.contains("planningReady"))
            XCTAssertFalse(decision.descriptor.contains("publicationReady"))
        }
    }

    func testPrimaryDoesNotMutateUpstreamAuthoritiesOrStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var bundle = try prepareStrategyBundle(into: &run, diagnostics: &diagnostics)

        let strategyBefore = bundle.strategy
        let qualityBefore = bundle.qualityValidation
        let paintabilityBefore = bundle.paintabilityEvaluation
        let geometryBefore = bundle.refinedGeometry
        let regionBefore = bundle.regionModel
        let representationBefore = bundle.artworkRepresentation
        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage

        let result = try evaluatePrimary(
            run: &run,
            diagnostics: &diagnostics,
            bundle: &bundle
        )

        guard case .evaluated = result else {
            return XCTFail("Expected successful Primary Annotation & Label Planning")
        }

        XCTAssertEqual(bundle.strategy, strategyBefore)
        XCTAssertEqual(bundle.qualityValidation, qualityBefore)
        XCTAssertEqual(bundle.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(bundle.refinedGeometry, geometryBefore)
        XCTAssertEqual(bundle.regionModel, regionBefore)
        XCTAssertEqual(bundle.artworkRepresentation, representationBefore)
        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
    }
}
