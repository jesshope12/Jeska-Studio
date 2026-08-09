//
//  GenerationEngine3SecondaryQualityValidationTests.swift
//  Jeska StudioTests
//
//  Unit tests for Generation Engine 3 Secondary Quality Validation.
//  No Quality Validation Assembly, Annotation, Publication, or generation behaviour.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3SecondaryQualityValidationTests: XCTestCase {

    // MARK: - Fixtures

    private struct PreparedPrimary {
        let artworkRepresentation: GenerationEngine3ArtworkRepresentation
        let regionModel: GenerationEngine3RegionModel
        let refinedGeometry: GenerationEngine3RefinedGeometry
        let paintabilityEvaluation: GenerationEngine3PaintabilityEvaluation
        let strategy: GenerationEngine3QualityValidationStrategy
        let primary: GenerationEngine3PrimaryQualityValidation
        var decisionCollection: GenerationEngine3QualityValidationDecisionCollection
        let validationPass: GenerationEngine3QualityValidationPassIdentity
    }

    private func makeRun(
        runID: String = "run-secondary-quality-validation",
        artworkID: String = "artwork-secondary-quality-validation",
        configID: String = "config-secondary-quality-validation"
    ) -> GenerationEngine3Run {
        GenerationEngine3Run(
            runIdentity: GenerationEngine3RunIdentity(runID),
            configuration: GenerationEngine3RunConfiguration(
                identity: GenerationEngine3ConfigurationIdentity(configID)
            ),
            provenance: GenerationEngine3Provenance(
                artworkIdentity: GenerationEngine3ArtworkIdentity(artworkID),
                enginePostureIdentity: GenerationEngine3EnginePostureIdentity(
                    "posture-secondary-quality-validation"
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
        reference: String = "fixture-secondary-quality-validation-1"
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
                detail: "Test fixture admission failed for Secondary Quality Validation."
            )
        }
    }

    private func preparePrimary(
        into run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        authoringPassID: String = "authoring-pass-secondary-quality-validation-1",
        constructionPassID: String = "construction-pass-secondary-quality-validation-1",
        refinementPassID: String = "refinement-pass-secondary-quality-validation-1",
        evaluationPassID: String = "evaluation-pass-secondary-quality-validation-1",
        validationPassID: String = "validation-pass-secondary-quality-validation-1",
        reference: String = "fixture-secondary-quality-validation-1",
        includePaletteRealisation: Bool = true,
        evaluationState: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        evaluationConfidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        refinementState: GenerationEngine3GeometryRefinementState = .evaluationReady,
        primaryPolicy: GenerationEngine3PrimaryQualityValidationPolicy = .default
    ) throws -> PreparedPrimary {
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
                "planning-pass-secondary-quality-validation-1"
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
        let paintabilityEvaluation = try GenerationEngine3PaintabilityEvaluation(
            context: evaluationContext,
            decisions: evaluationCollection,
            evaluationConfidence: evaluationConfidence,
            evaluationState: evaluationState
        )

        let validationPass = GenerationEngine3QualityValidationPassIdentity(validationPassID)
        var decisionCollection = GenerationEngine3QualityValidationDecisionCollection(
            context: GenerationEngine3QualityValidationDecisionContext(
                evaluationContext: evaluationContext,
                authoringPassIdentity: GenerationEngine3ArtworkAuthoringPassIdentity(authoringPassID),
                validationPassIdentity: validationPass
            )
        )

        let strategyResult = try GenerationEngine3QualityValidationStrategist.strategise(
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .strategised(strategy) = strategyResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Test fixture Quality Validation Strategy failed for Secondary Quality Validation."
            )
        }

        let primaryResult = try GenerationEngine3PrimaryQualityValidator.evaluate(
            strategy: strategy,
            paintabilityEvaluation: paintabilityEvaluation,
            refinedGeometry: refinedGeometry,
            regionModel: regionModel,
            artworkRepresentation: artworkRepresentation,
            policy: primaryPolicy,
            validationPassIdentity: validationPass,
            into: &run,
            decisionCollection: &decisionCollection,
            diagnostics: &diagnostics
        )
        guard case let .evaluated(primary) = primaryResult else {
            throw GenerationEngine3ContractError(
                domain: .qualityValidation,
                kind: .contractUnmet,
                detail: "Test fixture Primary Quality Validation failed for Secondary Quality Validation."
            )
        }

        return PreparedPrimary(
            artworkRepresentation: artworkRepresentation,
            regionModel: regionModel,
            refinedGeometry: refinedGeometry,
            paintabilityEvaluation: paintabilityEvaluation,
            strategy: strategy,
            primary: primary,
            decisionCollection: decisionCollection,
            validationPass: validationPass
        )
    }

    private func evaluateSecondary(
        run: inout GenerationEngine3Run,
        diagnostics: inout GenerationEngine3DiagnosticCollector,
        prepared: inout PreparedPrimary,
        policy: GenerationEngine3SecondaryQualityValidationPolicy = .default,
        validationPass: GenerationEngine3QualityValidationPassIdentity? = nil
    ) throws -> GenerationEngine3SecondaryQualityValidationResult {
        try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            policy: policy,
            validationPassIdentity: validationPass ?? prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )
    }

    private func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
        let data = try JSONEncoder().encode(value)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Decision creation

    func testSecondaryQualityValidationDecisionCreation() throws {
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
        let sourceStrategy = GenerationEngine3QualityValidationDecisionIdentifier(
            "qualityValidationStrategy.qualityValidationReadiness.readyForValidation.0"
        )
        let sourcePrimary = GenerationEngine3QualityValidationDecisionIdentifier(
            "primaryQualityValidation.primaryOverallCoherence.satisfied.0"
        )
        let framework = GenerationEngine3QualityValidationDecision(
            identifier: GenerationEngine3QualityValidationDecisionIdentifier(
                "secondaryQualityValidation.secondaryCrossRepresentationConsistency.satisfied.0"
            ),
            category: .overallCoherence,
            confidence: .moderate,
            context: validationContext,
            ordinal: 0,
            descriptor: "secondaryQualityValidation.secondaryCrossRepresentationConsistency:satisfied:token",
            sourcePaintabilityEvaluationDecisionIdentifier: sourceEvaluation
        )

        let secondary = try GenerationEngine3SecondaryQualityValidationDecision(
            kind: .secondaryCrossRepresentationConsistency,
            decision: framework,
            sourceStrategyDecisionIdentifier: sourceStrategy,
            sourcePrimaryDecisionIdentifier: sourcePrimary
        )

        XCTAssertEqual(secondary.kind, .secondaryCrossRepresentationConsistency)
        XCTAssertEqual(secondary.decision, framework)
        XCTAssertEqual(secondary.confidence, .moderate)
        XCTAssertEqual(secondary.sourcePaintabilityEvaluationDecisionIdentifier, sourceEvaluation)
        XCTAssertEqual(secondary.sourceStrategyDecisionIdentifier, sourceStrategy)
        XCTAssertEqual(secondary.sourcePrimaryDecisionIdentifier, sourcePrimary)
        XCTAssertEqual(
            GenerationEngine3SecondaryQualityValidationDecision.owningDomain,
            .qualityValidation
        )
    }

    func testSecondaryQualityValidationDecisionRejectsMismatchedCategory() {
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
            category: .regionCompleteness,
            confidence: .strong,
            context: validationContext,
            ordinal: 0,
            descriptor: "not-overall-coherence",
            sourcePaintabilityEvaluationDecisionIdentifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(
                "evaluation-1"
            )
        )

        XCTAssertThrowsError(
            try GenerationEngine3SecondaryQualityValidationDecision(
                kind: .secondaryCrossRepresentationConsistency,
                decision: decision,
                sourceStrategyDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier("strategy-1"),
                sourcePrimaryDecisionIdentifier: GenerationEngine3QualityValidationDecisionIdentifier("primary-1")
            )
        )
    }

    func testSecondaryQualityValidationKindCatalogue() {
        let kinds = GenerationEngine3SecondaryQualityValidationKind.allCases
        XCTAssertEqual(kinds.count, 13)
        XCTAssertTrue(kinds.contains(.secondaryCrossRepresentationConsistency))
        XCTAssertTrue(kinds.contains(.secondaryRegionGeometryRelationship))
        XCTAssertTrue(kinds.contains(.secondaryGeometryPaintabilityRelationship))
        XCTAssertTrue(kinds.contains(.secondaryArtworkRegionRelationship))
        XCTAssertTrue(kinds.contains(.secondaryArtworkGeometryRelationship))
        XCTAssertTrue(kinds.contains(.secondaryPaintabilityPrimaryRelationship))
        XCTAssertTrue(kinds.contains(.secondaryCrossStageLineageIntegrity))
        XCTAssertTrue(kinds.contains(.secondaryCrossStageIdentityIntegrity))
        XCTAssertTrue(kinds.contains(.secondaryColourPaletteRelationship))
        XCTAssertTrue(kinds.contains(.secondaryValidationOrdering))
        XCTAssertTrue(kinds.contains(.secondaryValidationPriority))
        XCTAssertTrue(kinds.contains(.secondaryValidationReadiness))
        XCTAssertTrue(kinds.contains(.secondaryValidationConfidence))
    }

    // MARK: - Successful complementary evaluation

    func testSecondaryQualityValidatorEvaluatesComplementaryRelationships() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primaryBefore = prepared.primary
        let primaryDecisionsBefore = prepared.primary.primaryDecisions
        let primaryConfidenceBefore = prepared.primary.validationConfidence
        let collectionBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected successful Secondary Quality Validation")
        }

        XCTAssertFalse(secondary.isEmpty)
        XCTAssertEqual(secondary.validationPassIdentity, prepared.validationPass)
        XCTAssertEqual(secondary.primaryValidationConfidence, primaryConfidenceBefore)
        XCTAssertNotEqual(secondary.validationState, .validationReady)
        XCTAssertTrue(
            secondary.kinds.contains(.secondaryCrossRepresentationConsistency)
        )
        XCTAssertTrue(secondary.kinds.contains(.secondaryRegionGeometryRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryGeometryPaintabilityRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryArtworkRegionRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryArtworkGeometryRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryPaintabilityPrimaryRelationship))
        XCTAssertTrue(secondary.kinds.contains(.secondaryCrossStageLineageIntegrity))
        XCTAssertTrue(secondary.kinds.contains(.secondaryCrossStageIdentityIntegrity))
        XCTAssertTrue(secondary.kinds.contains(.secondaryColourPaletteRelationship))

        for decision in secondary.secondaryDecisions {
            XCTAssertTrue(decision.descriptor.hasPrefix("secondaryQualityValidation."))
            XCTAssertFalse(decision.descriptor.hasPrefix("primaryQualityValidation."))
            XCTAssertNotNil(decision.sourcePaintabilityEvaluationDecisionIdentifier)
            XCTAssertTrue(
                primaryDecisionsBefore.map(\.identifier).contains(decision.sourcePrimaryDecisionIdentifier)
                    || prepared.primary.primaryDecisions.map(\.identifier).contains(decision.sourcePrimaryDecisionIdentifier)
            )
        }

        // Primary preservation
        XCTAssertEqual(prepared.primary, primaryBefore)
        XCTAssertEqual(prepared.primary.primaryDecisions, primaryDecisionsBefore)
        XCTAssertEqual(prepared.primary.validationConfidence, primaryConfidenceBefore)
        for decision in primaryDecisionsBefore {
            XCTAssertEqual(prepared.decisionCollection.decision(for: decision.identifier), decision.decision)
        }

        // Append-only collection growth
        XCTAssertGreaterThan(prepared.decisionCollection.count, collectionBefore.count)
        XCTAssertTrue(
            Set(collectionBefore.ordered.map(\.identifier))
                .isSubset(of: Set(prepared.decisionCollection.ordered.map(\.identifier)))
        )
    }

    func testSecondaryQualityValidatorRespectsConfiguredKinds() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let policy = GenerationEngine3SecondaryQualityValidationPolicy(
            kinds: [
                .secondaryRegionGeometryRelationship,
                .secondaryValidationReadiness,
            ],
            requiresPaletteRealisationForColourPalette: false
        )
        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: policy
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation with configured kinds")
        }

        XCTAssertEqual(
            Set(secondary.kinds),
            Set([.secondaryRegionGeometryRelationship, .secondaryValidationReadiness])
        )
        XCTAssertFalse(secondary.kinds.contains(.secondaryColourPaletteRelationship))
    }

    // MARK: - Primary preservation

    func testSecondaryPreservesPrimaryByteIdentically() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primarySnapshot = prepared.primary
        let primaryBodies = Dictionary(
            uniqueKeysWithValues: prepared.primary.primaryDecisions.map { ($0.identifier, $0.decision) }
        )
        let peBefore = prepared.paintabilityEvaluation
        let geometryBefore = prepared.refinedGeometry
        let regionBefore = prepared.regionModel
        let artworkBefore = prepared.artworkRepresentation
        let strategyBefore = prepared.strategy

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        XCTAssertTrue(result.isEvaluated)

        XCTAssertEqual(prepared.primary, primarySnapshot)
        XCTAssertEqual(prepared.primary.primaryDecisions, primarySnapshot.primaryDecisions)
        XCTAssertEqual(prepared.primary.validationConfidence, primarySnapshot.validationConfidence)
        XCTAssertEqual(prepared.primary.validationState, primarySnapshot.validationState)
        for (identifier, body) in primaryBodies {
            XCTAssertEqual(prepared.decisionCollection.decision(for: identifier), body)
        }
        XCTAssertEqual(prepared.paintabilityEvaluation, peBefore)
        XCTAssertEqual(prepared.refinedGeometry, geometryBefore)
        XCTAssertEqual(prepared.regionModel, regionBefore)
        XCTAssertEqual(prepared.artworkRepresentation, artworkBefore)
        XCTAssertEqual(prepared.strategy, strategyBefore)
    }

    // MARK: - Confidence

    func testSecondaryConfidenceIsConservativeAndDoesNotMutateUpstream() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let primaryConfidence = prepared.primary.validationConfidence
        let peConfidence = prepared.paintabilityEvaluation.evaluationConfidence
        let geometryConfidence = prepared.refinedGeometry.refinementConfidence

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation")
        }

        XCTAssertEqual(secondary.primaryValidationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.primary.validationConfidence, primaryConfidence)
        XCTAssertEqual(prepared.paintabilityEvaluation.evaluationConfidence, peConfidence)
        XCTAssertEqual(prepared.refinedGeometry.refinementConfidence, geometryConfidence)

        for decision in secondary.secondaryDecisions {
            switch decision.confidence {
            case .strong, .moderate, .weak:
                break
            case .ambiguous, .conflicting:
                XCTFail("Unexpected non-conservative secondary confidence \(decision.confidence)")
            }
        }
    }

    // MARK: - Determinism

    func testSecondaryQualityValidationIsRepeatableAcrossFiveIterations() throws {
        var referenceSecondary: GenerationEngine3SecondaryQualityValidation?
        var referenceDescriptors: [String] = []

        for iteration in 0..<5 {
            var run = makeRun(runID: "run-secondary-quality-validation-repeat-\(iteration)")
            var diagnostics = makeCollector(for: run)
            var prepared = try preparePrimary(
                into: &run,
                diagnostics: &diagnostics,
                reference: "fixture-secondary-quality-validation-repeat-\(iteration)"
            )

            // Use identical authority content by rebuilding from the same structural fixture IDs
            // after admission — compare Secondary relative structure across independent runs.
            let result = try evaluateSecondary(
                run: &run,
                diagnostics: &diagnostics,
                prepared: &prepared
            )
            guard case let .evaluated(secondary) = result else {
                return XCTFail("Iteration \(iteration) failed Secondary evaluation")
            }

            let descriptors = secondary.secondaryDecisions.map(\.descriptor)
            if let referenceSecondary {
                XCTAssertEqual(secondary.count, referenceSecondary.count)
                XCTAssertEqual(secondary.kinds, referenceSecondary.kinds)
                XCTAssertEqual(secondary.validationConfidence, referenceSecondary.validationConfidence)
                XCTAssertEqual(secondary.validationState, referenceSecondary.validationState)
                XCTAssertEqual(descriptors, referenceDescriptors)
                XCTAssertEqual(try roundTrip(secondary.kinds), secondary.kinds)
            } else {
                referenceSecondary = secondary
                referenceDescriptors = descriptors
            }
        }
    }

    func testSecondaryQualityValidationIdenticalInputsProduceIdenticalOutputs() throws {
        var runA = makeRun(runID: "run-secondary-quality-validation-a")
        var diagnosticsA = makeCollector(for: runA)
        var preparedA = try preparePrimary(
            into: &runA,
            diagnostics: &diagnosticsA,
            reference: "fixture-secondary-quality-validation-identical"
        )
        let resultA = try evaluateSecondary(
            run: &runA,
            diagnostics: &diagnosticsA,
            prepared: &preparedA
        )

        var runB = makeRun(runID: "run-secondary-quality-validation-a")
        var diagnosticsB = makeCollector(for: runB)
        var preparedB = try preparePrimary(
            into: &runB,
            diagnostics: &diagnosticsB,
            reference: "fixture-secondary-quality-validation-identical"
        )
        let resultB = try evaluateSecondary(
            run: &runB,
            diagnostics: &diagnosticsB,
            prepared: &preparedB
        )

        guard case let .evaluated(secondaryA) = resultA,
              case let .evaluated(secondaryB) = resultB
        else {
            return XCTFail("Expected both Secondary evaluations to succeed")
        }

        XCTAssertEqual(secondaryA.kinds, secondaryB.kinds)
        XCTAssertEqual(
            secondaryA.secondaryDecisions.map(\.descriptor),
            secondaryB.secondaryDecisions.map(\.descriptor)
        )
        XCTAssertEqual(
            secondaryA.secondaryDecisions.map(\.category),
            secondaryB.secondaryDecisions.map(\.category)
        )
        XCTAssertEqual(secondaryA.validationConfidence, secondaryB.validationConfidence)
        XCTAssertEqual(secondaryA.validationState, secondaryB.validationState)
    }

    // MARK: - Fail-closed

    func testSecondaryRejectsEmptyPrimary() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyPrimary = GenerationEngine3PrimaryQualityValidation(
            sourceIdentity: prepared.primary.sourceIdentity,
            authoringPassIdentity: prepared.primary.authoringPassIdentity,
            constructionPassIdentity: prepared.primary.constructionPassIdentity,
            refinementPassIdentity: prepared.primary.refinementPassIdentity,
            evaluationPassIdentity: prepared.primary.evaluationPassIdentity,
            validationPassIdentity: prepared.primary.validationPassIdentity,
            configurationIdentity: prepared.primary.configurationIdentity,
            runIdentity: prepared.primary.runIdentity,
            evaluationConfidence: prepared.primary.evaluationConfidence,
            evaluationState: prepared.primary.evaluationState,
            validationConfidence: .moderate,
            validationState: .coherent,
            primaryDecisions: []
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: emptyPrimary,
            strategy: prepared.strategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Primary")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyStrategy() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyStrategy = GenerationEngine3QualityValidationStrategy(
            sourceIdentity: prepared.strategy.sourceIdentity,
            authoringPassIdentity: prepared.strategy.authoringPassIdentity,
            constructionPassIdentity: prepared.strategy.constructionPassIdentity,
            refinementPassIdentity: prepared.strategy.refinementPassIdentity,
            evaluationPassIdentity: prepared.strategy.evaluationPassIdentity,
            validationPassIdentity: prepared.strategy.validationPassIdentity,
            configurationIdentity: prepared.strategy.configurationIdentity,
            runIdentity: prepared.strategy.runIdentity,
            evaluationConfidence: prepared.strategy.evaluationConfidence,
            evaluationState: prepared.strategy.evaluationState,
            strategyDecisions: []
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: emptyStrategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Strategy")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsNonValidationReadyPaintabilityEvaluation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Build authorities with non-validationReady PE — Primary prepare would fail;
        // instead prepare successfully then swap PE state via a fresh PE with coherent state.
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let coherentPE = try GenerationEngine3PaintabilityEvaluation(
            context: prepared.paintabilityEvaluation.context,
            decisions: prepared.paintabilityEvaluation.decisions,
            evaluationConfidence: prepared.paintabilityEvaluation.evaluationConfidence,
            evaluationState: .coherent
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: coherentPE,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-validationReady Paintability Evaluation")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsNonEvaluationReadyGeometry() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let incompleteGeometry = try GenerationEngine3RefinedGeometry(
            context: prepared.refinedGeometry.context,
            decisions: prepared.refinedGeometry.decisions,
            refinementConfidence: prepared.refinedGeometry.refinementConfidence,
            refinementState: .coherent
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: incompleteGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for non-evaluationReady geometry")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyRegionModel() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyRegion = try GenerationEngine3RegionModel(
            context: prepared.regionModel.context,
            decisions: GenerationEngine3RegionConstructionDecisionCollection(
                context: prepared.regionModel.context
            ),
            constructionConfidence: .strong,
            constructionState: .refinementReady
        ) // empty collection — fail-closed

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: emptyRegion,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Region Model")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsEmptyArtworkRepresentation() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let emptyArtwork = try GenerationEngine3ArtworkRepresentation(
            context: prepared.artworkRepresentation.context,
            decisions: GenerationEngine3AuthoringDecisionCollection(
                context: prepared.artworkRepresentation.context
            ),
            authoringConfidence: .strong,
            authoringState: .constructionReady
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: prepared.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: emptyArtwork,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for empty Artwork Representation")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMismatchedValidationPass() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-mismatch")
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for mismatched validation pass")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsSourceIdentityMismatch() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let durableBefore = prepared.decisionCollection

        var foreignRun = makeRun(
            runID: "run-secondary-quality-validation-foreign",
            artworkID: "artwork-secondary-quality-validation-foreign",
            configID: "config-secondary-quality-validation-foreign"
        )
        var foreignDiagnostics = makeCollector(for: foreignRun)
        let foreign = try preparePrimary(
            into: &foreignRun,
            diagnostics: &foreignDiagnostics,
            reference: "fixture-secondary-quality-validation-foreign"
        )

        let result = try GenerationEngine3SecondaryQualityValidator.evaluate(
            primary: prepared.primary,
            strategy: prepared.strategy,
            paintabilityEvaluation: foreign.paintabilityEvaluation,
            refinedGeometry: prepared.refinedGeometry,
            regionModel: prepared.regionModel,
            artworkRepresentation: prepared.artworkRepresentation,
            validationPassIdentity: prepared.validationPass,
            into: &run,
            decisionCollection: &prepared.decisionCollection,
            diagnostics: &diagnostics
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection for source identity mismatch")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testSecondaryRejectsMissingPaletteWhenColourKindEnabled() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        // Primary without colour kind so it can succeed without palette; Secondary default requires palette.
        let primaryPolicy = GenerationEngine3PrimaryQualityValidationPolicy(
            kinds: GenerationEngine3PrimaryQualityValidationKind.allCases.filter {
                $0 != .primaryColourPaletteConsistency
            },
            requiresPaletteRealisationForColourPalette: false
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            includePaletteRealisation: false,
            primaryPolicy: primaryPolicy
        )
        let durableBefore = prepared.decisionCollection

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )

        guard case .rejected = result else {
            return XCTFail("Expected rejection when colour kind enabled without palette evidence")
        }
        XCTAssertEqual(prepared.decisionCollection, durableBefore)
    }

    func testColourPaletteKindCanBeDisabledWithoutPaletteEvidence() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        let primaryPolicy = GenerationEngine3PrimaryQualityValidationPolicy(
            kinds: GenerationEngine3PrimaryQualityValidationKind.allCases.filter {
                $0 != .primaryColourPaletteConsistency
            },
            requiresPaletteRealisationForColourPalette: false
        )
        var prepared = try preparePrimary(
            into: &run,
            diagnostics: &diagnostics,
            includePaletteRealisation: false,
            primaryPolicy: primaryPolicy
        )

        let secondaryPolicy = GenerationEngine3SecondaryQualityValidationPolicy(
            kinds: GenerationEngine3SecondaryQualityValidationKind.allCases.filter {
                $0 != .secondaryColourPaletteRelationship
            },
            requiresPaletteRealisationForColourPalette: false
        )
        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            policy: secondaryPolicy
        )
        XCTAssertTrue(result.isEvaluated)
    }

    // MARK: - Diagnostics

    func testSecondaryRecordsSuccessDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        XCTAssertTrue(result.isEvaluated)
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(
            run.diagnostics.contains { $0.detail.contains("Secondary Quality Validation complete") }
        )
    }

    func testSecondaryRecordsRejectionDiagnostics() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)
        let before = run.diagnostics.count

        _ = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared,
            validationPass: GenerationEngine3QualityValidationPassIdentity("validation-pass-mismatch")
        )
        XCTAssertGreaterThan(run.diagnostics.count, before)
        XCTAssertTrue(run.diagnostics.contains { $0.severity == .error })
    }

    // MARK: - Boundary

    func testSecondaryDoesNotProduceFinalValidationReadyOrDownstreamBehaviour() throws {
        var run = makeRun()
        var diagnostics = makeCollector(for: run)
        var prepared = try preparePrimary(into: &run, diagnostics: &diagnostics)

        let result = try evaluateSecondary(
            run: &run,
            diagnostics: &diagnostics,
            prepared: &prepared
        )
        guard case let .evaluated(secondary) = result else {
            return XCTFail("Expected Secondary evaluation")
        }

        XCTAssertNotEqual(secondary.validationState, .validationReady)
        XCTAssertNotEqual(prepared.primary.validationState, .validationReady)
        XCTAssertFalse(secondary.secondaryDecisions.isEmpty)
        XCTAssertTrue(
            secondary.secondaryDecisions.allSatisfy {
                !$0.descriptor.contains("annotation") && !$0.descriptor.contains("publication")
            }
        )
        XCTAssertTrue(
            secondary.relationshipKindsOnlyAreComplementary()
        )
    }
}

// MARK: - Test helpers

private extension GenerationEngine3SecondaryQualityValidation {
    func relationshipKindsOnlyAreComplementary() -> Bool {
        let primaryLikePrefixes = [
            "primaryOverallCoherence",
            "primaryStructuralConsistency",
            "primaryRegionCompleteness",
        ]
        return secondaryDecisions.allSatisfy { decision in
            !primaryLikePrefixes.contains(where: { decision.kind.rawValue == $0 })
                && decision.kind.rawValue.hasPrefix("secondary")
        }
    }
}
