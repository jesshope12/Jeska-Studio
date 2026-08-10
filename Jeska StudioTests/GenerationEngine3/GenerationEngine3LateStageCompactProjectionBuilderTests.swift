//
//  GenerationEngine3LateStageCompactProjectionBuilderTests.swift
//  Jeska StudioTests
//
//  E3.59 R5-T Phase 2 — deterministic compact authority projection builders.
//  No Strategy integration or runtime composition.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3LateStageCompactProjectionBuilderTests: XCTestCase {
    private let artwork = GenerationEngine3ArtworkIdentity("artwork-r5t2")
    private let run = GenerationEngine3RunIdentity("run-r5t2")
    private let source = GenerationEngine3SourceIdentity("source-r5t2")
    private let configuration = GenerationEngine3ConfigurationIdentity("config-r5t2")
    private let authoringPass = GenerationEngine3ArtworkAuthoringPassIdentity("author-r5t2")
    private let constructionPass = GenerationEngine3RegionConstructionPassIdentity("construct-r5t2")
    private let refinementPass = GenerationEngine3GeometryRefinementPassIdentity("refine-r5t2")
    private let evaluationPass = GenerationEngine3PaintabilityEvaluationPassIdentity("evaluate-r5t2")
    private let validationPass = GenerationEngine3QualityValidationPassIdentity("validate-r5t2")
    private let planningPass = GenerationEngine3AnnotationAndLabelPlanningPassIdentity("plan-r5t2")

    private var identity: GenerationEngine3LateStageCompactIdentityBinding {
        GenerationEngine3LateStageCompactIdentityBinding(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration
        )
    }

    private var geometryContext: GenerationEngine3GeometryRefinementDecisionContext {
        GenerationEngine3GeometryRefinementDecisionContext(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass
        )
    }

    private var peContext: GenerationEngine3PaintabilityEvaluationDecisionContext {
        GenerationEngine3PaintabilityEvaluationDecisionContext(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass
        )
    }

    private var qvContext: GenerationEngine3QualityValidationDecisionContext {
        GenerationEngine3QualityValidationDecisionContext(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration,
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass,
            validationPassIdentity: validationPass
        )
    }

    private var planningContext: GenerationEngine3AnnotationAndLabelPlanningDecisionContext {
        GenerationEngine3AnnotationAndLabelPlanningDecisionContext(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration,
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass,
            validationPassIdentity: validationPass,
            planningPassIdentity: planningPass
        )
    }

    private func expectation(
        domain: GenerationEngine3LateStageCompactSourceDomain,
        identity: GenerationEngine3LateStageCompactIdentityBinding? = nil,
        authoringPass: GenerationEngine3ArtworkAuthoringPassIdentity? = nil,
        evaluationPass: GenerationEngine3PaintabilityEvaluationPassIdentity? = nil,
        validationPass: GenerationEngine3QualityValidationPassIdentity? = nil,
        planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity? = nil
    ) -> GenerationEngine3LateStageCompactProjectionExpectation {
        let lineage: GenerationEngine3LateStageCompactPassLineage
        switch domain {
        case .paintabilityEvaluation:
            lineage = GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass ?? self.authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass ?? self.evaluationPass
            )
        case .qualityValidation:
            lineage = GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass ?? self.authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass ?? self.evaluationPass,
                validationPassIdentity: validationPass ?? self.validationPass
            )
        case .labelPlanning:
            lineage = GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass ?? self.authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass ?? self.evaluationPass,
                validationPassIdentity: validationPass ?? self.validationPass,
                planningPassIdentity: planningPass ?? self.planningPass
            )
        }
        return GenerationEngine3LateStageCompactProjectionExpectation(
            sourceDomain: domain,
            identity: identity ?? self.identity,
            passLineage: lineage
        )
    }

    private func makeGeometry(
        identifiers: [String] = ["rg-1", "rg-2"]
    ) throws -> GenerationEngine3RefinedGeometry {
        let decisions = identifiers.enumerated().map { index, identifier in
            GenerationEngine3GeometryRefinementDecision(
                identifier: GenerationEngine3GeometryRefinementDecisionIdentifier(identifier),
                category: index == 0 ? .geometryForm : .boundaryQuality,
                confidence: .strong,
                context: geometryContext,
                ordinal: UInt64(index),
                descriptor: "geometry-\(identifier)"
            )
        }
        return try GenerationEngine3RefinedGeometry(
            context: geometryContext,
            decisions: GenerationEngine3GeometryRefinementDecisionCollection(
                context: geometryContext,
                decisions: decisions
            ),
            refinementConfidence: .strong,
            refinementState: .evaluationReady
        )
    }

    private func makePE(
        state: GenerationEngine3PaintabilityEvaluationState = .validationReady,
        confidence: GenerationEngine3PaintabilityEvaluationConfidence = .strong,
        includeFindings: Bool = true,
        includeGeometrySources: Bool = true,
        secondGeometryID: String = "rg-2"
    ) throws -> GenerationEngine3PaintabilityEvaluation {
        var decisions: [GenerationEngine3PaintabilityEvaluationDecision] = [
            GenerationEngine3PaintabilityEvaluationDecision(
                identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-orchestration"),
                category: .evaluationPriority,
                confidence: confidence,
                context: peContext,
                ordinal: 0,
                descriptor: "upstream-orchestration"
            )
        ]
        if includeFindings {
            decisions += [
                GenerationEngine3PaintabilityEvaluationDecision(
                    identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-finding-1"),
                    category: .regionUsability,
                    confidence: confidence,
                    context: peContext,
                    ordinal: 1,
                    descriptor: "region-usability",
                    sourceGeometryRefinementDecisionIdentifier: includeGeometrySources
                        ? GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")
                        : nil
                ),
                GenerationEngine3PaintabilityEvaluationDecision(
                    identifier: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-finding-2"),
                    category: .regionReadability,
                    confidence: confidence,
                    context: peContext,
                    ordinal: 2,
                    descriptor: "region-readability",
                    sourceGeometryRefinementDecisionIdentifier: includeGeometrySources
                        ? GenerationEngine3GeometryRefinementDecisionIdentifier(secondGeometryID)
                        : nil
                )
            ]
        }
        return try GenerationEngine3PaintabilityEvaluation(
            context: peContext,
            decisions: GenerationEngine3PaintabilityEvaluationDecisionCollection(
                context: peContext,
                decisions: decisions
            ),
            evaluationConfidence: confidence,
            evaluationState: state
        )
    }

    private func makeQV(
        state: GenerationEngine3QualityValidationState = .validationReady,
        confidence: GenerationEngine3QualityValidationConfidence = .strong,
        includeFindings: Bool = true,
        sourcePEID: String = "pe-finding-1"
    ) throws -> GenerationEngine3QualityValidation {
        var decisions: [GenerationEngine3QualityValidationDecision] = [
            GenerationEngine3QualityValidationDecision(
                identifier: GenerationEngine3QualityValidationDecisionIdentifier("qv-orchestration"),
                category: .validationReadiness,
                confidence: confidence,
                context: qvContext,
                ordinal: 0,
                descriptor: "upstream-orchestration"
            )
        ]
        if includeFindings {
            decisions += [
                GenerationEngine3QualityValidationDecision(
                    identifier: GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-1"),
                    category: .overallCoherence,
                    confidence: confidence,
                    context: qvContext,
                    ordinal: 1,
                    descriptor: "overall-coherence",
                    sourcePaintabilityEvaluationDecisionIdentifier:
                        GenerationEngine3PaintabilityEvaluationDecisionIdentifier(sourcePEID)
                ),
                GenerationEngine3QualityValidationDecision(
                    identifier: GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-2"),
                    category: .generationIntegrity,
                    confidence: confidence,
                    context: qvContext,
                    ordinal: 2,
                    descriptor: "generation-integrity",
                    sourcePaintabilityEvaluationDecisionIdentifier:
                        GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-finding-2")
                )
            ]
        }
        return try GenerationEngine3QualityValidation(
            context: qvContext,
            decisions: GenerationEngine3QualityValidationDecisionCollection(
                context: qvContext,
                decisions: decisions
            ),
            validationConfidence: confidence,
            validationState: state
        )
    }

    private func makePlanning(
        state: GenerationEngine3AnnotationAndLabelPlanningState = .planningReady,
        confidence: GenerationEngine3AnnotationAndLabelPlanningConfidence = .strong,
        includeAnnotation: Bool = true,
        includeLabel: Bool = true,
        sourceQV: Bool = true,
        emptyDescriptor: Bool = false,
        orchestrationCategory:
            GenerationEngine3AnnotationAndLabelPlanningDecisionCategory =
                .annotationOrdering
    ) throws -> GenerationEngine3AnnotationAndLabelPlanning {
        let qv1 = sourceQV
            ? GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-1")
            : nil
        let qv2 = sourceQV
            ? GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-2")
            : nil
        var decisions: [GenerationEngine3AnnotationAndLabelPlanningDecision] = [
            GenerationEngine3AnnotationAndLabelPlanningDecision(
                identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-orchestration"),
                category: orchestrationCategory,
                confidence: confidence,
                context: planningContext,
                ordinal: 0,
                descriptor: "upstream-orchestration",
                sourceQualityValidationDecisionIdentifier: qv1
            )
        ]
        if includeAnnotation {
            decisions.append(
                GenerationEngine3AnnotationAndLabelPlanningDecision(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-annotation"),
                    category: .annotationEligibility,
                    confidence: confidence,
                    context: planningContext,
                    ordinal: 1,
                    descriptor: emptyDescriptor ? " " : "annotation-eligibility",
                    sourceQualityValidationDecisionIdentifier: qv1
                )
            )
        }
        if includeLabel {
            decisions += [
                GenerationEngine3AnnotationAndLabelPlanningDecision(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-association"),
                    category: .labelAssociation,
                    confidence: confidence,
                    context: planningContext,
                    ordinal: 2,
                    descriptor: "label-association",
                    labelAssociation:
                        GenerationEngine3AnnotationAndLabelPlanningLabelAssociation(
                            regionIdentityDescriptor: "region-1",
                            labelIdentityDescriptor: "label-1"
                        ),
                    sourceQualityValidationDecisionIdentifier: qv2
                ),
                GenerationEngine3AnnotationAndLabelPlanningDecision(
                    identifier: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("planning-placement"),
                    category: .labelPlacement,
                    confidence: confidence,
                    context: planningContext,
                    ordinal: 3,
                    descriptor: "label-placement",
                    labelPlacement:
                        GenerationEngine3AnnotationAndLabelPlanningLabelPlacement(
                            status: .planned,
                            positionDescriptor: "region-interior",
                            confidence: confidence
                        ),
                    sourceQualityValidationDecisionIdentifier: qv2
                )
            ]
        }
        return try GenerationEngine3AnnotationAndLabelPlanning(
            context: planningContext,
            decisions: GenerationEngine3AnnotationAndLabelPlanningDecisionCollection(
                context: planningContext,
                decisions: decisions
            ),
            planningConfidence: confidence,
            planningState: state
        )
    }

    // MARK: - Successful projection

    func testSuccessfulPEProjectionUsesFindingFirstAnchor() throws {
        let compact = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            makePE(),
            refinedGeometry: makeGeometry(),
            expecting: expectation(domain: .paintabilityEvaluation)
        )
        XCTAssertTrue(compact.hasClassifiablePaintabilityContent)
        XCTAssertEqual(compact.strategy.lineageAnchor.ordinal, 1)
        XCTAssertEqual(compact.strategy.lineageAnchor.descriptor, "region-usability")
        XCTAssertEqual(compact.integrityDecisionIdentifierSet.count, 2)
        XCTAssertEqual(compact.geometrySourceIntegrity.count, 2)
    }

    func testPEProjectionDeterministicallyDeduplicatesSharedGeometryIntegrityReferences() throws {
        let compact = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            makePE(secondGeometryID: "rg-1"),
            refinedGeometry: makeGeometry(),
            expecting: expectation(domain: .paintabilityEvaluation)
        )
        XCTAssertEqual(
            compact.geometrySourceIntegrity.orderedGeometryRefinementDecisionIdentifiers,
            [GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")]
        )
        XCTAssertEqual(compact.integrityDecisionIdentifierSet.count, 2)
    }

    func testSuccessfulQVProjectionExcludesOrchestrationIDs() throws {
        let compact = try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
            makeQV(),
            paintabilityEvaluation: makePE(),
            expecting: expectation(domain: .qualityValidation)
        )
        XCTAssertEqual(compact.strategy.lineageAnchor.ordinal, 1)
        XCTAssertEqual(
            compact.integrityDecisionIdentifierSet.orderedDecisionIdentifiers,
            [
                GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-1"),
                GenerationEngine3QualityValidationDecisionIdentifier("qv-finding-2")
            ]
        )
        XCTAssertFalse(
            compact.integrityDecisionIdentifierSet.contains(
                GenerationEngine3QualityValidationDecisionIdentifier("qv-orchestration")
            )
        )
    }

    func testSuccessfulAnnotationProjectionDerivesApprovedEvidence() throws {
        let compact =
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        XCTAssertTrue(compact.evidence.hasAnnotationEvidence)
        XCTAssertTrue(compact.evidence.hasLabelAssociationPresence)
        XCTAssertTrue(compact.evidence.hasLabelPlacementPresence)
        XCTAssertTrue(compact.evidence.hasLabelEvidence)
        XCTAssertTrue(compact.evidence.hasLabelAssociationOrPlacement)
        XCTAssertTrue(compact.evidence.planningLineageOK)
        XCTAssertTrue(compact.evidence.allDescriptorsNonEmpty)
        XCTAssertTrue(compact.evidence.structurePresent)
        XCTAssertEqual(compact.strategy.lineageAnchor.ordinal, 1)
        XCTAssertEqual(compact.integrityDecisionIdentifierSet.count, 3)
    }

    // MARK: - Determinism / immutability / cardinality

    func testAllProjectionsAreDeterministicAcrossFiveRuns() throws {
        let geometry = try makeGeometry()
        let pe = try makePE()
        let qv = try makeQV()
        let planning = try makePlanning()
        let firstPE = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            pe,
            refinedGeometry: geometry,
            expecting: expectation(domain: .paintabilityEvaluation)
        )
        let firstQV = try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
            qv,
            paintabilityEvaluation: pe,
            expecting: expectation(domain: .qualityValidation)
        )
        let firstPlanning =
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                planning,
                qualityValidation: qv,
                expecting: expectation(domain: .labelPlanning)
            )
        for _ in 0..<5 {
            XCTAssertEqual(
                try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                    pe,
                    refinedGeometry: geometry,
                    expecting: expectation(domain: .paintabilityEvaluation)
                ),
                firstPE
            )
            XCTAssertEqual(
                try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                    qv,
                    paintabilityEvaluation: pe,
                    expecting: expectation(domain: .qualityValidation)
                ),
                firstQV
            )
            XCTAssertEqual(
                try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                    planning,
                    qualityValidation: qv,
                    expecting: expectation(domain: .labelPlanning)
                ),
                firstPlanning
            )
        }
    }

    func testProjectionDoesNotMutateAuthoritativeProducts() throws {
        let geometry = try makeGeometry()
        let pe = try makePE()
        let qv = try makeQV()
        let planning = try makePlanning()
        let beforeGeometry = geometry
        let beforePE = pe
        let beforeQV = qv
        let beforePlanning = planning
        _ = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            pe,
            refinedGeometry: geometry,
            expecting: expectation(domain: .paintabilityEvaluation)
        )
        _ = try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
            qv,
            paintabilityEvaluation: pe,
            expecting: expectation(domain: .qualityValidation)
        )
        _ = try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
            planning,
            qualityValidation: qv,
            expecting: expectation(domain: .labelPlanning)
        )
        XCTAssertEqual(geometry, beforeGeometry)
        XCTAssertEqual(pe, beforePE)
        XCTAssertEqual(qv, beforeQV)
        XCTAssertEqual(planning, beforePlanning)
    }

    func testStrategySubsetsContainNoDecisionCollectionOrGroups() throws {
        let compact = try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
            makeQV(),
            paintabilityEvaluation: makePE(),
            expecting: expectation(domain: .qualityValidation)
        )
        let labels = Set(Mirror(reflecting: compact.strategy).children.compactMap(\.label))
        XCTAssertFalse(labels.contains("decisions"))
        XCTAssertFalse(labels.contains("orderedDecisions"))
        XCTAssertFalse(labels.contains("groups"))
        XCTAssertEqual(compact.integrityDecisionIdentifierSet.count, 2)
    }

    // MARK: - Common fail-closed admission

    func testWrongSourceDomainRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(),
                paintabilityEvaluation: makePE(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testIdentityMismatchRejects() throws {
        let wrongIdentity = GenerationEngine3LateStageCompactIdentityBinding(
            artworkIdentity: GenerationEngine3ArtworkIdentity("wrong"),
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(),
                refinedGeometry: makeGeometry(),
                expecting: expectation(
                    domain: .paintabilityEvaluation,
                    identity: wrongIdentity
                )
            )
        )
    }

    func testRunIdentityMismatchRejects() throws {
        let wrongIdentity = GenerationEngine3LateStageCompactIdentityBinding(
            artworkIdentity: artwork,
            runIdentity: GenerationEngine3RunIdentity("wrong-run"),
            sourceIdentity: source,
            configurationIdentity: configuration
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(),
                refinedGeometry: makeGeometry(),
                expecting: expectation(
                    domain: .paintabilityEvaluation,
                    identity: wrongIdentity
                )
            )
        )
    }

    func testConfigurationIdentityMismatchRejects() throws {
        let wrongIdentity = GenerationEngine3LateStageCompactIdentityBinding(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: GenerationEngine3ConfigurationIdentity("wrong-config")
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(),
                refinedGeometry: makeGeometry(),
                expecting: expectation(
                    domain: .paintabilityEvaluation,
                    identity: wrongIdentity
                )
            )
        )
    }

    func testPassMismatchRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(),
                paintabilityEvaluation: makePE(),
                expecting: expectation(
                    domain: .qualityValidation,
                    validationPass: GenerationEngine3QualityValidationPassIdentity("wrong")
                )
            )
        )
    }

    func testDuplicateOrAmbiguousSourceIdentifierRejects() {
        let duplicate = GenerationEngine3QualityValidationDecisionIdentifier("duplicate")
        XCTAssertThrowsError(
            try GenerationEngine3LateStageCompactProjectionValidation
                .validateUniqueIdentifiers(
                    [duplicate, duplicate],
                    domain: .qualityValidation
                )
        )
    }

    // MARK: - PE fail-closed behavior

    func testPEEmptyAuthorityRejects() throws {
        let empty = GenerationEngine3PaintabilityEvaluation(
            context: peContext,
            evaluationConfidence: .strong,
            evaluationState: .validationReady
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                empty,
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testPEWithoutFindingAnchorRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(includeFindings: false),
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testPEInsufficientStateOrConfidenceRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(state: .coherent),
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(confidence: .weak),
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testPEGeometryIntegrityRequiredButMissingRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(includeGeometrySources: false),
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testPEGeometrySourceNotInRetainedGeometryRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
                makePE(secondGeometryID: "missing-rg"),
                refinedGeometry: makeGeometry(),
                expecting: expectation(domain: .paintabilityEvaluation)
            )
        )
    }

    func testPEGeometrySourceIDsPreserveFindingOrder() throws {
        let compact = try GenerationEngine3PaintabilityEvaluationCompactProjectionBuilder.project(
            makePE(),
            refinedGeometry: makeGeometry(),
            expecting: expectation(domain: .paintabilityEvaluation)
        )
        XCTAssertEqual(
            compact.geometrySourceIntegrity
                .orderedGeometryRefinementDecisionIdentifiers,
            [
                GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1"),
                GenerationEngine3GeometryRefinementDecisionIdentifier("rg-2")
            ]
        )
    }

    // MARK: - QV fail-closed behavior

    func testQVWithoutFindingAnchorRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(includeFindings: false),
                paintabilityEvaluation: makePE(),
                expecting: expectation(domain: .qualityValidation)
            )
        )
    }

    func testQVUnresolvedPESourceReferenceRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(sourcePEID: "missing-pe"),
                paintabilityEvaluation: makePE(),
                expecting: expectation(domain: .qualityValidation)
            )
        )
    }

    func testQVInsufficientStateAndConfidenceReject() throws {
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(state: .coherent),
                paintabilityEvaluation: makePE(),
                expecting: expectation(domain: .qualityValidation)
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactProjectionBuilder.project(
                makeQV(confidence: .weak),
                paintabilityEvaluation: makePE(),
                expecting: expectation(domain: .qualityValidation)
            )
        )
    }

    // MARK: - Annotation fail-closed behavior

    func testAnnotationInvalidPlanningLineageRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(sourceQV: false),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
    }

    func testAnnotationEmptyDescriptorRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(emptyDescriptor: true),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
    }

    func testAnnotationMissingRequiredFindingEvidenceRejects() throws {
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(
                    includeAnnotation: false,
                    orchestrationCategory: .confidence
                ),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(includeLabel: false),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
    }

    func testAnnotationInsufficientStateAndConfidenceReject() throws {
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(state: .coherent),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
        XCTAssertThrowsError(
            try GenerationEngine3AnnotationAndLabelPlanningCompactProjectionBuilder.project(
                makePlanning(confidence: .weak),
                qualityValidation: makeQV(),
                expecting: expectation(domain: .labelPlanning)
            )
        )
    }
}
