//
//  GenerationEngine3QualityValidationStrategyTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Quality Validation Strategy.
//  No Primary Quality Validation, Secondary Quality Validation,
//  Quality Validation Assembly, Annotation, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3QualityValidationStrategyTests: XCTestCase {

    // MARK: - Fixtures

    private struct AdmittedChain {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let validationCollection: GenerationEngine3QualityValidationDecisionCollection
        let validationPass: GenerationEngine3QualityValidationPassIdentity
    }

    private func makeRun(
        runID: String = "run-quality-validation-strategy",
        artworkID: String = "artwork-quality-validation-strategy",
        configID: String = "config-quality-validation-strategy"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-quality-validation-strategy"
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
        reference: String = "fixture-quality-validation-strategy-1"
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
                detail: "Test fixture admission failed for Quality Validation Strategy."
            )
        }
    }

    private func makeAdmittedChain(
        for run: GenerationEngine3Run,
        authoringPassID: String = "authoring-pass-quality-validation-strategy-1",
        constructionPassID: String = "construction-pass-quality-validation-strategy-1",
        refinementPassID: String = "refinement-pass-quality-validation-strategy-1",
        evaluationPassID: String = "evaluation-pass-quality-validation-strategy-1",
        validationPassID: String = "validation-pass-quality-validation-strategy-1",
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        constructionState: GenerationEngine3RegionConstructionState = .refinementReady,
        authoringState: GenerationEngine3AuthoringState = .constructionReady,
        includeGroupedPaintabilityDecisions: Bool = true
    ) throws -> AdmittedChain {
        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)

        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity(
                "planning-pass-quality-validation-strategy-1"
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
            authoringState: authoringState
        )

        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity(constructionPassID)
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
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: constructionState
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
                "construction.regionIdentity.0"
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
        if includeGroupedPaintabilityDecisions {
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
            try evaluationCollection.record(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.structuralPaintability.0"),
                category: .structuralPaintability,
                confidence: .moderate,
                descriptor: "secondaryPaintabilityEvaluation.structuralPaintability:page",
                sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "refinement.geometryForm.0"
                )
            )
        } else {
            try evaluationCollection.record(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.flat.0"),
                category: .regionUsability,
                confidence: .strong,
                descriptor: "flat.regionUsability:token-0",
                sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                    "refinement.geometryForm.0"
                )
            )
        }
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: evaluationContext,
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
            validationPassIdentity: validationPass
        )
        let validationCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: validationContext
        )

        return AdmittedChain(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            validationCollection: validationCollection,
            validationPass: validationPass
        )
    }

    private func strategise(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        chain: AdmittedChain,
        policy: GenerationEngine3QualityValidationStrategyPolicy = .default,
        validationPass: GenerationEngine3QualityValidationPassIdentity? = nil,
        decisionCollection: inout GenerationEngine3QualityValidationDecisionCollection
    ) throws -> GenerationEngine3QualityValidationStrategyResult {
        try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            policy: policy,
            validationPassIdentity: validationPass ?? chain.validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func compactAuthority(
        for chain: AdmittedChain
    ) throws -> GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority {
        try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            expecting: GenerationEngine3LateStageCompactProjectionExpectation(
                sourceDomain: .paintabilityEvaluation,
                identity: GenerationEngine3LateStageCompactIdentityBinding(
                    artworkIdentity: chain.paintabilityEvaluation.context.artworkIdentity,
                    runIdentity: chain.paintabilityEvaluation.context.runIdentity,
                    sourceIdentity: chain.paintabilityEvaluation.context.sourceIdentity,
                    configurationIdentity: chain.paintabilityEvaluation.context.configurationIdentity
                ),
                passLineage: GenerationEngine3LateStageCompactPassLineage(
                    authoringPassIdentity: chain.artworkRepresentation.context.authoringPassIdentity,
                    constructionPassIdentity: chain.regionModel.context.constructionPassIdentity,
                    refinementPassIdentity: chain.refinedGeometry.context.refinementPassIdentity,
                    evaluationPassIdentity: chain.paintabilityEvaluation.context.evaluationPassIdentity
                )
            )
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Strategy Decision creation

    func testQualityValidationStrategyDecisionCreation() throws {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1")
        )
        let sourceEvaluation = GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
            "evaluation.regionUsability.0"
        )
        let framework = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "qualityValidationStrategy.validationPriority.regionUsability.0"
            ),
            category: .validationReadiness,
            confidence: .moderate,
            context: validationContext,
            ordinal: 0,
            descriptor: "qualityValidationStrategy.validationPriority:regionUsability:evaluation.regionUsability.0",
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )

        let strategyDecision = try GenerationEngine3QualityValidationStrategyDecision(
            kind: .validationPriority,
            decision: framework
        )

        XCTAssertEqual(strategyDecision.kind, .validationPriority)
        XCTAssertEqual(strategyDecision.decision, framework)
        XCTAssertEqual(strategyDecision.confidence, .moderate)
        XCTAssertEqual(strategyDecision.context, validationContext)
        XCTAssertEqual(strategyDecision.sourcePaintabilityEvaluationDecisionIdentifier, sourceEvaluation)
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.owningDomain,
            .qualityValidation
        )
    }

    func testQualityValidationStrategyDecisionRejectsMismatchedCategory() {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1")
        )
        let decision = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-wrong-category"),
            category: .overallCoherence,
            confidence: .strong,
            context: validationContext,
            ordinal: 0,
            descriptor: "not-strategy",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationStrategyDecision(
                kind: .validationPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.domain, .qualityValidation)
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testQualityValidationStrategyDecisionRequiresPaintabilityLineage() {
        let validationContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: GenerationEngine3ArtworkIdentity("artwork-1"),
            runIdentity: GenerationEngine3RunIdentity("run-1"),
            sourceIdentity: GenerationEngine3SourceIdentity("source-1"),
            configurationIdentity: GenerationEngine3ConfigurationIdentity("config-1"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-1"),
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-1"),
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-1"),
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-1"),
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-1")
        )
        let decision = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("decision-no-lineage"),
            category: .validationReadiness,
            confidence: .strong,
            context: validationContext,
            ordinal: 0,
            descriptor: "qualityValidationStrategy.validationPriority:token"
        )

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationStrategyDecision(
                kind: .validationPriority,
                decision: decision
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
        }
    }

    func testQualityValidationStrategyKindCatalogue() {
        let expected: [GenerationEngine3QualityValidationStrategyKind] = [
            .validationSequencing,
            .validationPriority,
            .validationOrder,
            .qualityValidationReadiness,
            .validationConfidence,
        ]
        XCTAssertEqual(GenerationEngine3QualityValidationStrategyKind.allCases, expected)
    }

    func testQualityValidationStrategyKindCategoryMapping() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.category(for: .validationSequencing),
            .validationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.category(for: .validationPriority),
            .validationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.category(for: .validationOrder),
            .validationReadiness
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.category(for: .qualityValidationReadiness),
            .confidence
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyDecision.category(for: .validationConfidence),
            .confidence
        )
    }

    // MARK: - Valid admission

    func testQualityValidationCompactAuthorityProducesExactlyFiveDeterministicAnchorProposals() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let sourceBefore = chain.paintabilityEvaluation
        let compact = try compactAuthority(for: chain)
        let proposals = try (0..<5).map { _ in
            try GenerationEngine3QualityValidationStrategyPolicy.default.proposals(
                from: compact
            )
        }
        let first = try XCTUnwrap(proposals.first)
        XCTAssertEqual(first.count, 5)
        XCTAssertEqual(first.map(\.kind), GenerationEngine3QualityValidationStrategyKind.allCases)
        XCTAssertTrue(proposals.dropFirst().allSatisfy { $0 == first })
        guard case let .paintabilityEvaluation(_, anchorIdentifier) =
            compact.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected PE finding-first anchor")
        }
        XCTAssertEqual(
            Set(first.map(\.sourcePaintabilityEvaluationDecisionIdentifier)),
            Set([anchorIdentifier])
        )
        XCTAssertEqual(chain.paintabilityEvaluation, sourceBefore)
    }

    func testQualityValidationStrategistRejectsMissingCompactAuthorityWithoutFallback() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisions = chain.validationCollection
        let result = try GenerationEngine3QualityValidationStrategist.strategise(
            compactAuthority: nil,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            validationPassIdentity: chain.validationPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected missing compact authority rejection")
        }
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(error.detail.contains("fallback is prohibited"))
        XCTAssertTrue(decisions.isEmpty)
    }

    func testQualityValidationStrategistRejectsInvalidCompactIntegrityReference() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let valid = try compactAuthority(for: chain)
        guard case let .paintabilityEvaluation(_, anchorIdentifier) =
            valid.strategy.lineageAnchor.identityKey
        else {
            return XCTFail("Expected PE finding-first anchor")
        }
        let invalid = try GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority(
            strategy: valid.strategy,
            hasClassifiablePaintabilityContent: true,
            geometrySourceIntegrity: valid.geometrySourceIntegrity,
            integrityDecisionIdentifierSet:
                GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet(
                    orderedDecisionIdentifiers: [
                        anchorIdentifier,
                        GenerationEngine3PaintabilityEvaluationDecisionIdentifier("unresolved-pe"),
                    ]
                )
        )
        var decisions = chain.validationCollection
        let result = try GenerationEngine3QualityValidationStrategist.strategise(
            compactAuthority: invalid,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            refinedGeometry: chain.refinedGeometry,
            regionModel: chain.regionModel,
            artworkRepresentation: chain.artworkRepresentation,
            validationPassIdentity: chain.validationPass,
            into: &run,
            decisionCollection: &decisions,
            diagnostics: &diagnostics
        )
        guard case let .rejected(error) = result else {
            return XCTFail("Expected invalid compact integrity rejection")
        }
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisions.isEmpty)
    }

    func testQualityValidationStrategistTransformsPaintabilityEvaluationIntoDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection

        let facetsBefore = run.canonicalArtwork.facets
        let lifecycleBefore = run.lifecycleStage
        let paintabilityBefore = chain.paintabilityEvaluation
        let geometryBefore = chain.refinedGeometry
        let regionBefore = chain.regionModel
        let representationBefore = chain.artworkRepresentation

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(strategy.count, decisionCollection.count)
        XCTAssertEqual(strategy.sourceIdentity, chain.paintabilityEvaluation.context.sourceIdentity)
        XCTAssertEqual(strategy.runIdentity, run.runIdentity)
        XCTAssertEqual(strategy.authoringPassIdentity, chain.artworkRepresentation.context.authoringPassIdentity)
        XCTAssertEqual(strategy.constructionPassIdentity, chain.regionModel.context.constructionPassIdentity)
        XCTAssertEqual(strategy.refinementPassIdentity, chain.refinedGeometry.context.refinementPassIdentity)
        XCTAssertEqual(strategy.evaluationPassIdentity, chain.paintabilityEvaluation.context.evaluationPassIdentity)
        XCTAssertEqual(strategy.validationPassIdentity, chain.validationPass)
        XCTAssertEqual(strategy.evaluationConfidence, chain.paintabilityEvaluation.evaluationConfidence)
        XCTAssertEqual(strategy.evaluationState, .validationReady)

        for decision in strategy.strategyDecisions {
            XCTAssertTrue(
                decision.category == .validationReadiness || decision.category == .confidence
            )
            XCTAssertNotNil(decision.sourcePaintabilityEvaluationDecisionIdentifier)
            XCTAssertTrue(decision.descriptor.hasPrefix("qualityValidationStrategy."))
        }

        XCTAssertEqual(run.canonicalArtwork.facets, facetsBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(chain.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(chain.refinedGeometry, geometryBefore)
        XCTAssertEqual(chain.regionModel, regionBefore)
        XCTAssertEqual(chain.artworkRepresentation, representationBefore)
        XCTAssertEqual(decisionCollection.decisions(in: .overallCoherence).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .geometryConsistency).count, 0)
        XCTAssertEqual(decisionCollection.decisions(in: .paintabilityResultIntegrity).count, 0)
    }

    func testQualityValidationStrategistRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection
        let policy = GenerationEngine3QualityValidationStrategyPolicy(
            kinds: [.validationSequencing, .validationConfidence]
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        XCTAssertFalse(strategy.kinds.contains(where: {
            $0 != .validationSequencing && $0 != .validationConfidence
        }))
        XCTAssertEqual(
            Set(strategy.kinds),
            Set(strategy.kinds).intersection([.validationSequencing, .validationConfidence])
        )
    }

    func testQualityValidationStrategistProducesSequencingPriorityOrderReadinessAndConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        XCTAssertTrue(strategy.kinds.contains(.validationSequencing))
        XCTAssertTrue(strategy.kinds.contains(.validationPriority))
        XCTAssertTrue(strategy.kinds.contains(.validationOrder))
        XCTAssertTrue(strategy.kinds.contains(.qualityValidationReadiness))
        XCTAssertTrue(strategy.kinds.contains(.validationConfidence))

        XCTAssertEqual(
            strategy.kinds.filter { $0 == .validationSequencing }.count,
            1
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .validationOrder }.count,
            1
        )
        XCTAssertEqual(
            strategy.kinds.filter { $0 == .validationPriority }.count,
            1
        )
        XCTAssertEqual(strategy.kinds.filter { $0 == .qualityValidationReadiness }.count, 1)
        XCTAssertEqual(strategy.kinds.filter { $0 == .validationConfidence }.count, 1)
        XCTAssertEqual(strategy.count, 5)
    }

    // MARK: - Fail-closed eligibility

    func testQualityValidationStrategistRejectsEmptyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        var chain = try makeAdmittedChain(for: run)

        let emptyEvaluation = GenerationEngine3PaintabilityEvaluation(
            context: chain.paintabilityEvaluation.context,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        chain = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: emptyEvaluation,
            validationCollection: chain.validationCollection,
            validationPass: chain.validationPass
        )
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for empty Paintability Evaluation")
        }

        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, evaluationState: .coherent)
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for non-validation-ready Paintability Evaluation")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsNonAuthoritativeEvaluationConfidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, evaluationConfidence: .weak)
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for weak Paintability Evaluation Confidence")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsEmptyRefinedGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyGeometry = GenerationEngine3RefinedGeometry(
            context: chain.refinedGeometry.context,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: emptyGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            validationCollection: chain.validationCollection,
            validationPass: chain.validationPass
        )
        var decisionCollection = mutated.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Refined Geometry")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRegion = GenerationEngine3RegionModel(
            context: chain.regionModel.context,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: emptyRegion,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            validationCollection: chain.validationCollection,
            validationPass: chain.validationPass
        )
        var decisionCollection = mutated.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        let emptyRepresentation = GenerationEngine3ArtworkRepresentation(
            context: chain.artworkRepresentation.context,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        let mutated = AdmittedChain(
            artworkRepresentation: emptyRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            validationCollection: chain.validationCollection,
            validationPass: chain.validationPass
        )
        var decisionCollection = mutated.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsMissingProvenance() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Intentionally do not admit — missing Source Identity on the Generation Run.

        let fabricatedSource = GenerationEngine3SourceIdentity("fabricated-source-without-admission")
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: fabricatedSource,
            configurationIdentity: run.configuration.identity,
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-missing"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-missing")
        )
        var authoringCollection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.missing.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:missing"
        )
        let representation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-missing")
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.missing.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:missing"
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-missing")
        )
        var refinementCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.missing.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "refinement.geometryForm:missing"
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: refinementCollection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-missing")
        )
        var evaluationCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.missing.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluation.regionUsability:missing",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.missing.0"
            )
        )
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-missing")
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: evaluationContext,
                authoringPassIdentity: authoringContext.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )
        let chain = AdmittedChain(
            artworkRepresentation: representation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            validationCollection: decisionCollection,
            validationPass: validationPass
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing provenance / unadmitted run")
        }

        XCTAssertEqual(error.kind, .missingRequiredFacet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsMissingLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(
            for: run,
            evaluationPassID: "evaluation-pass-lineage-a"
        )
        // Collection preserves a different evaluation pass — lineage mismatch.
        let mismatchedContext = GenerationEngine3QualityValidationDecisionContext(
            evaluationContext: GenerationEngine3PaintabilityEvaluationDecisionContext(
                refinementContext: chain.refinedGeometry.context,
                evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity(
                    "evaluation-pass-lineage-b"
                )
            ),
            authoringPassIdentity: chain.artworkRepresentation.context.authoringPassIdentity,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
        )
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: mismatchedContext
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            validationCollection: decisionCollection,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for missing Paintability Evaluation lineage")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsConfigurationMismatch() throws {
        var run = makeRun(configID: "config-quality-validation-strategy-a")
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)

        let sourceIdentity = try XCTUnwrap(run.provenance.sourceIdentity)
        let authoringContext = GenerationEngine3AuthoringDecisionContext(
            artworkIdentity: run.provenance.artworkIdentity,
            runIdentity: run.runIdentity,
            sourceIdentity: sourceIdentity,
            configurationIdentity: GenerationEngine3ConfigurationIdentity(
                "config-quality-validation-strategy-b"
            ),
            planningPassIdentity: GenerationEngine3ArtworkPlanningPassIdentity("planning-pass-config"),
            authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-config")
        )
        var authoringCollection = GenerationEngine3AuthoringDecisionCollection(context: authoringContext)
        try authoringCollection.record(
            identifier: GenerationEngine3AuthoringDecisionIdentifier("authoring.config.0"),
            category: .preservation,
            confidence: .strong,
            descriptor: "authoring.preservation:config"
        )
        let representation = try GenerationEngine3ArtworkRepresentation(
            context: authoringContext,
            decisions: authoringCollection,
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )
        let constructionContext = GenerationEngine3RegionConstructionDecisionContext(
            authoringContext: authoringContext,
            constructionPassIdentity: GenerationEngine3RegionConstructionPassIdentity("construction-pass-config")
        )
        var constructionCollection = GenerationEngine3RegionConstructionDecisionCollection(
            context: constructionContext
        )
        try constructionCollection.record(
            identifier: GenerationEngine3RegionConstructionDecisionIdentifier("construction.config.0"),
            category: .regionIdentity,
            confidence: .strong,
            descriptor: "construction.regionIdentity:config"
        )
        let regionModel = try GenerationEngine3RegionModel(
            context: constructionContext,
            decisions: constructionCollection,
            constructionConfidence: .strong,
            constructionState: .refinementReady
        )
        let refinementContext = GenerationEngine3GeometryRefinementDecisionContext(
            constructionContext: constructionContext,
            refinementPassIdentity: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-config")
        )
        var refinementCollection = GenerationEngine3GeometryRefinementDecisionCollection(
            context: refinementContext
        )
        try refinementCollection.record(
            identifier: GenerationEngine3GeometryRefinementDecisionIdentifier("refinement.config.0"),
            category: .geometryForm,
            confidence: .strong,
            descriptor: "refinement.geometryForm:config"
        )
        let refinedGeometry = try GenerationEngine3RefinedGeometry(
            context: refinementContext,
            decisions: refinementCollection,
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
        let evaluationContext = GenerationEngine3PaintabilityEvaluationDecisionContext(
            refinementContext: refinementContext,
            evaluationPassIdentity: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-config")
        )
        var evaluationCollection = GenerationEngine3PaintabilityEvaluationDecisionCollection(
            context: evaluationContext
        )
        try evaluationCollection.record(
            identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("evaluation.config.0"),
            category: .regionUsability,
            confidence: .strong,
            descriptor: "evaluation.regionUsability:config",
            sourceGeometryRefinementDecisionIdentifier: GenerationEngine3GeometryRefinementDecisionIdentifier(
                "refinement.config.0"
            )
        )
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        let validationPass = GenerationEngine3QualityValidationPassIdentity("validation-pass-config")
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: evaluationContext,
                authoringPassIdentity: authoringContext.authoringPassIdentity,
                validationPassIdentity: validationPass
            )
        )
        let chain = AdmittedChain(
            artworkRepresentation: representation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            validationCollection: decisionCollection,
            validationPass: validationPass
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for configuration mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)

        let mismatchedContext = GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: chain.paintabilityEvaluation.context.artworkIdentity,
            runIdentity: chain.paintabilityEvaluation.context.runIdentity,
            sourceIdentity: GenerationEngine3SourceIdentity("source-mismatched-identity"),
            configurationIdentity: chain.paintabilityEvaluation.context.configurationIdentity,
            authoringPassIdentity: chain.artworkRepresentation.context.authoringPassIdentity,
            constructionPassIdentity: chain.regionModel.context.constructionPassIdentity,
            refinementPassIdentity: chain.refinedGeometry.context.refinementPassIdentity,
            evaluationPassIdentity: chain.paintabilityEvaluation.context.evaluationPassIdentity,
            validationPassIdentity: GenerationEngine3QualityValidationPassIdentity(
                "validation-pass-source-mismatch"
            )
        )
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: mismatchedContext
        )
        let mutated = AdmittedChain(
            artworkRepresentation: chain.artworkRepresentation,
            regionModel: chain.regionModel,
            refinedGeometry: chain.refinedGeometry,
            paintabilityEvaluation: chain.paintabilityEvaluation,
            validationCollection: decisionCollection,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-source-mismatch")
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: mutated,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsMismatchedValidationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(
            for: run,
            validationPassID: "validation-pass-a"
        )
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-b"),
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for mismatched validation pass")
        }

        XCTAssertEqual(error.kind, .ownershipViolation)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsDuplicateStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection
        let policy = GenerationEngine3QualityValidationStrategyPolicy(
            kinds: [.validationSequencing, .validationSequencing]
        )

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for duplicate strategy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    func testQualityValidationStrategistRejectsEmptyStrategyKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection
        let policy = GenerationEngine3QualityValidationStrategyPolicy(kinds: [])

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            policy: policy,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected rejection for empty strategy kinds")
        }

        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
    }

    // MARK: - Lineage preservation

    func testQualityValidationDecisionsPreserveCompletedGenerationLineage() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(
            for: run,
            authoringPassID: "authoring-pass-lineage",
            constructionPassID: "construction-pass-lineage",
            refinementPassID: "refinement-pass-lineage",
            evaluationPassID: "evaluation-pass-lineage",
            validationPassID: "validation-pass-lineage"
        )
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        let evaluationIDs = Set(chain.paintabilityEvaluation.orderedDecisions.map(\.identifier))
        for item in strategy.strategyDecisions {
            XCTAssertTrue(
                item.context.preservesArtworkRepresentationLineage(
                    of: GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesRegionModelLineage(
                    of: GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesRefinedGeometryLineage(
                    of: GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.preservesPaintabilityEvaluationLineage(
                    of: GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage")
                )
            )
            XCTAssertTrue(
                item.context.belongs(
                    to: GenerationEngine3QualityValidationPassIdentity("validation-pass-lineage")
                )
            )
            let sourceEvaluationID = try XCTUnwrap(item.sourcePaintabilityEvaluationDecisionIdentifier)
            XCTAssertTrue(evaluationIDs.contains(sourceEvaluationID))
        }

        XCTAssertEqual(strategy.authoringPassIdentity, GenerationEngine3ArtworkAuthoringPassIdentity("authoring-pass-lineage"))
        XCTAssertEqual(strategy.constructionPassIdentity, GenerationEngine3RegionConstructionPassIdentity("construction-pass-lineage"))
        XCTAssertEqual(strategy.refinementPassIdentity, GenerationEngine3GeometryRefinementPassIdentity("refinement-pass-lineage"))
        XCTAssertEqual(strategy.evaluationPassIdentity, GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-pass-lineage"))
    }

    // MARK: - Deterministic ordering / working collection

    func testQualityValidationStrategyDecisionOrderingIsDeterministic() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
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

        XCTAssertEqual(
            strategy.kinds,
            GenerationEngine3QualityValidationStrategyKind.allCases
        )
    }

    func testQualityValidationStrategyWorkingCollectionIsolationOnRejection() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection

        let preexisting = try decisionCollection.record(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier("preexisting.decision"),
            category: .validationReadiness,
            confidence: .moderate,
            descriptor: "preexisting.seed",
            sourcePaintabilityEvaluationDecisionIdentifier: chain.paintabilityEvaluation.orderedDecisions.first?.identifier
        )
        let durableBefore = decisionCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-wrong"),
            decisionCollection: &decisionCollection
        )

        guard case .rejected = result else {
            return XCTFail("Expected fail-closed rejection leaving durable collection unchanged")
        }

        XCTAssertEqual(decisionCollection, durableBefore)
        XCTAssertEqual(decisionCollection.count, 1)
        XCTAssertEqual(decisionCollection.ordered.first, preexisting)
    }

    // MARK: - Diagnostics

    func testQualityValidationStrategistRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection
        let diagnosticsBefore = run.diagnostics.count

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .qualityValidation)
        XCTAssertEqual(last.severity, .info)
        XCTAssertEqual(
            last.metadata.entries["qualityValidationStrategyDecisionCount"],
            String(strategy.count)
        )
        XCTAssertEqual(
            last.metadata.entries["kinds"],
            strategy.kinds.map(\.rawValue).joined(separator: ",")
        )
        XCTAssertEqual(
            last.metadata.entries["evaluationConfidence"],
            chain.paintabilityEvaluation.evaluationConfidence.rawValue
        )
        XCTAssertEqual(
            last.metadata.entries["evaluationState"],
            chain.paintabilityEvaluation.evaluationState.rawValue
        )
    }

    func testQualityValidationStrategistRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run, evaluationState: .incomplete)
        var decisionCollection = chain.validationCollection
        let diagnosticsBefore = run.diagnostics.count

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .rejected(error) = result else {
            return XCTFail("Expected fail-closed rejection for incomplete Paintability Evaluation")
        }

        XCTAssertEqual(error.domain, .qualityValidation)
        XCTAssertEqual(error.kind, .contractUnmet)
        XCTAssertTrue(decisionCollection.isEmpty)
        XCTAssertEqual(run.diagnostics.count, diagnosticsBefore + 1)
        let last = try XCTUnwrap(run.diagnostics.last)
        XCTAssertEqual(last.domain, .qualityValidation)
        XCTAssertEqual(last.severity, .error)
        XCTAssertEqual(last.metadata.entries["failureKind"], error.kind.rawValue)
    }

    // MARK: - Repeatability / confidence / readiness

    func testQualityValidationStrategyIsRepeatable() throws {
        var runA = makeRun(runID: "run-quality-validation-strategy-a")
        var diagnosticsA = makeCollector(for: runA)
        try admit(&runA, diagnostics: &diagnosticsA, reference: "fixture-quality-validation-strategy-repeat")
        let chainA = try makeAdmittedChain(
            for: runA,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            evaluationPassID: "evaluation-pass-repeat",
            validationPassID: "validation-pass-repeat"
        )
        var decisionsA = chainA.validationCollection

        let resultA = try strategise(
            run: &runA,
            diagnostics: &diagnosticsA,
            chain: chainA,
            decisionCollection: &decisionsA
        )

        var runB = makeRun(runID: "run-quality-validation-strategy-b")
        var diagnosticsB = makeCollector(for: runB)
        try admit(&runB, diagnostics: &diagnosticsB, reference: "fixture-quality-validation-strategy-repeat")
        let chainB = try makeAdmittedChain(
            for: runB,
            authoringPassID: "authoring-pass-repeat",
            constructionPassID: "construction-pass-repeat",
            refinementPassID: "refinement-pass-repeat",
            evaluationPassID: "evaluation-pass-repeat",
            validationPassID: "validation-pass-repeat"
        )
        var decisionsB = chainB.validationCollection

        let resultB = try strategise(
            run: &runB,
            diagnostics: &diagnosticsB,
            chain: chainB,
            decisionCollection: &decisionsB
        )

        guard
            case let .strategised(strategyA) = resultA,
            case let .strategised(strategyB) = resultB
        else {
            return XCTFail("Expected both Quality Validation Strategy passes to succeed")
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

    func testValidationConfidenceMappingDoesNotUpgrade() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.validationConfidence(from: .strong),
            .strong
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.validationConfidence(from: .moderate),
            .moderate
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.validationConfidence(from: .weak),
            .weak
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.validationConfidence(from: .ambiguous),
            .ambiguous
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.validationConfidence(from: .conflicting),
            .conflicting
        )
    }

    func testReadinessTokenMapping() {
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .strong,
                evaluationState: .validationReady
            ),
            "readyForValidation"
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .moderate,
                evaluationState: .validationReady
            ),
            "readyForValidation"
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .weak,
                evaluationState: .validationReady
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .ambiguous,
                evaluationState: .validationReady
            ),
            "incomplete"
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .strong,
                evaluationState: .coherent
            ),
            "coherent"
        )
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategyPolicy.readinessToken(
                for: .strong,
                evaluationState: .incomplete
            ),
            "incomplete"
        )
    }

    // MARK: - Non-mutation / state / ownership boundary

    func testQualityValidationStrategyDoesNotMutateUpstreamOrAdvanceValidationReady() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection
        let paintabilityBefore = chain.paintabilityEvaluation
        let geometryBefore = chain.refinedGeometry
        let regionBefore = chain.regionModel
        let representationBefore = chain.artworkRepresentation
        let lifecycleBefore = run.lifecycleStage
        let paintabilityConfidenceBefore = chain.paintabilityEvaluation.evaluationConfidence
        let refinementConfidenceBefore = chain.refinedGeometry.refinementConfidence

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case let .strategised(strategy) = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        XCTAssertEqual(GenerationEngine3QualityValidationStrategy.owningDomain, .qualityValidation)
        XCTAssertFalse(strategy.isEmpty)
        XCTAssertEqual(chain.paintabilityEvaluation, paintabilityBefore)
        XCTAssertEqual(chain.refinedGeometry, geometryBefore)
        XCTAssertEqual(chain.regionModel, regionBefore)
        XCTAssertEqual(chain.artworkRepresentation, representationBefore)
        XCTAssertEqual(chain.paintabilityEvaluation.evaluationConfidence, paintabilityConfidenceBefore)
        XCTAssertEqual(chain.refinedGeometry.refinementConfidence, refinementConfidenceBefore)
        XCTAssertEqual(run.lifecycleStage, lifecycleBefore)
        XCTAssertEqual(run.lifecycleStage, .admitted)
        XCTAssertEqual(run.canonicalArtwork.facetPresence(for: .publicationReadiness), .absent)

        // Strategy may emit a readiness *token*; it must not produce a validation-ready product.
        let readiness = strategy.strategyDecisions.first { $0.kind == .qualityValidationReadiness }
        XCTAssertNotNil(readiness)
        XCTAssertTrue(readiness?.descriptor.contains("readyForValidation") == true)
        XCTAssertFalse(readiness?.descriptor.contains("publicationReady") == true)
        XCTAssertFalse(readiness?.descriptor.contains(":validationReady:") == true)

        // Strategy output is orchestration, not an assembled Quality Validation product.
        XCTAssertEqual(
            GenerationEngine3QualityValidationStrategy.owningDomain,
            .qualityValidation
        )
        XCTAssertNotEqual(
            ObjectIdentifier(GenerationEngine3QualityValidationStrategy.self),
            ObjectIdentifier(GenerationEngine3QualityValidation.self)
        )
    }

    func testStrategyDoesNotProduceQualityCriteriaDecisions() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        try admit(&run, diagnostics: &diagnostics)
        let chain = try makeAdmittedChain(for: run)
        var decisionCollection = chain.validationCollection

        let result = try strategise(
            run: &run,
            diagnostics: &diagnostics,
            chain: chain,
            decisionCollection: &decisionCollection
        )

        guard case .strategised = result else {
            return XCTFail("Expected successful Quality Validation Strategy")
        }

        let qualityCriteria: [GenerationEngine3QualityValidationDecisionCategory] = [
            .overallCoherence,
            .structuralConsistency,
            .regionCompleteness,
            .geometryConsistency,
            .paintabilityResultIntegrity,
            .artworkCompleteness,
            .internalConsistency,
            .generationIntegrity,
            .colourPaletteConsistency,
        ]
        for category in qualityCriteria {
            XCTAssertEqual(decisionCollection.decisions(in: category).count, 0)
        }
    }
}
