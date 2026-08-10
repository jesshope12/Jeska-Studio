//
//  GenerationEngine3LateStageCompactAuthorityPhase1Tests.swift
//  Jeska StudioTests
//
//  E3.59 R5-T Phase 1 — immutable late-stage compact authority types.
//  Types-only coverage. Does not adapt Strategy, project Assemblies, or
//  compose late-stage runtime.
//

import XCTest
@testable import Jeska_Studio

final class GenerationEngine3LateStageCompactAuthorityPhase1Tests: XCTestCase {

    // MARK: - Fixtures

    private var artwork: GenerationEngine3ArtworkIdentity {
        GenerationEngine3ArtworkIdentity("artwork-r5t")
    }
    private var run: GenerationEngine3RunIdentity {
        GenerationEngine3RunIdentity("run-r5t")
    }
    private var source: GenerationEngine3SourceIdentity {
        GenerationEngine3SourceIdentity("source-r5t")
    }
    private var configuration: GenerationEngine3ConfigurationIdentity {
        GenerationEngine3ConfigurationIdentity("config-r5t")
    }

    private var authoringPass: GenerationEngine3ArtworkAuthoringPassIdentity {
        GenerationEngine3ArtworkAuthoringPassIdentity("authoring-r5t")
    }
    private var constructionPass: GenerationEngine3RegionConstructionPassIdentity {
        GenerationEngine3RegionConstructionPassIdentity("construction-r5t")
    }
    private var refinementPass: GenerationEngine3GeometryRefinementPassIdentity {
        GenerationEngine3GeometryRefinementPassIdentity("refinement-r5t")
    }
    private var evaluationPass: GenerationEngine3PaintabilityEvaluationPassIdentity {
        GenerationEngine3PaintabilityEvaluationPassIdentity("evaluation-r5t")
    }
    private var validationPass: GenerationEngine3QualityValidationPassIdentity {
        GenerationEngine3QualityValidationPassIdentity("validation-r5t")
    }
    private var planningPass: GenerationEngine3AnnotationAndLabelPlanningPassIdentity {
        GenerationEngine3AnnotationAndLabelPlanningPassIdentity("planning-r5t")
    }

    private var identityBinding: GenerationEngine3LateStageCompactIdentityBinding {
        GenerationEngine3LateStageCompactIdentityBinding(
            artworkIdentity: artwork,
            runIdentity: run,
            sourceIdentity: source,
            configurationIdentity: configuration
        )
    }

    private func peReference(
        decisionID: String = "pe-finding-1",
        ordinal: UInt64 = 3,
        descriptor: String = "regionUsability.finding",
        upstreamGeometryID: String? = "rg-1"
    ) throws -> GenerationEngine3LateStageSourceDecisionReference {
        try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .paintabilityEvaluation(
                pass: evaluationPass,
                decision: GenerationEngine3PaintabilityEvaluationDecisionIdentifier(decisionID)
            ),
            ordinal: ordinal,
            descriptor: descriptor,
            upstreamSourceDecisionIdentifier: upstreamGeometryID.map {
                .geometryRefinement(GenerationEngine3GeometryRefinementDecisionIdentifier($0))
            }
        )
    }

    private func qvReference(
        decisionID: String = "qv-finding-1",
        ordinal: UInt64 = 1,
        descriptor: String = "overallCoherence.finding"
    ) throws -> GenerationEngine3LateStageSourceDecisionReference {
        try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .qualityValidation(
                pass: validationPass,
                decision: GenerationEngine3QualityValidationDecisionIdentifier(decisionID)
            ),
            ordinal: ordinal,
            descriptor: descriptor
        )
    }

    private func planningReference(
        decisionID: String = "plan-finding-1",
        ordinal: UInt64 = 2,
        descriptor: String = "annotationEligibility.finding",
        upstreamQVID: String? = "qv-finding-1"
    ) throws -> GenerationEngine3LateStageSourceDecisionReference {
        try GenerationEngine3LateStageSourceDecisionReference(
            identityKey: .labelPlanning(
                pass: planningPass,
                decision: GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier(decisionID)
            ),
            ordinal: ordinal,
            descriptor: descriptor,
            upstreamSourceDecisionIdentifier: upstreamQVID.map {
                .qualityValidation(GenerationEngine3QualityValidationDecisionIdentifier($0))
            }
        )
    }

    // MARK: - Source reference

    func testSourceDecisionReferenceValidConstructionAndIdentityFields() throws {
        let reference = try peReference()
        XCTAssertEqual(reference.sourceDomain, .paintabilityEvaluation)
        XCTAssertEqual(reference.ordinal, 3)
        XCTAssertEqual(reference.descriptor, "regionUsability.finding")
        XCTAssertEqual(
            GenerationEngine3LateStageCompactSourceDomain(domain: .paintabilityEvaluation),
            .paintabilityEvaluation
        )
        XCTAssertNil(GenerationEngine3LateStageCompactSourceDomain(domain: .publication))
    }

    func testSourceDecisionReferenceRejectsEmptyDescriptor() {
        XCTAssertThrowsError(
            try GenerationEngine3LateStageSourceDecisionReference(
                identityKey: .paintabilityEvaluation(
                    pass: evaluationPass,
                    decision: GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-1")
                ),
                ordinal: 0,
                descriptor: "   "
            )
        ) { error in
            let contract = error as? GenerationEngine3ContractError
            XCTAssertEqual(contract?.kind, .contractUnmet)
            XCTAssertEqual(contract?.domain, .paintabilityEvaluation)
        }
    }

    func testSourceDecisionReferenceUniquenessSemantics() throws {
        let a = try peReference(decisionID: "pe-1", ordinal: 1, descriptor: "a")
        let b = try peReference(decisionID: "pe-1", ordinal: 99, descriptor: "b")
        let c = try peReference(decisionID: "pe-2", ordinal: 1, descriptor: "a")
        XCTAssertTrue(a.identifiesSameSource(as: b))
        XCTAssertFalse(a.identifiesSameSource(as: c))
        XCTAssertNotEqual(a, b)
    }

    func testLineageAnchorRepresentation() throws {
        let reference = try qvReference()
        let anchor = GenerationEngine3LateStageLineageAnchor(reference: reference)
        XCTAssertEqual(anchor.sourceDomain, .qualityValidation)
        XCTAssertEqual(anchor.ordinal, reference.ordinal)
        XCTAssertEqual(anchor.descriptor, reference.descriptor)
        XCTAssertEqual(anchor.identityKey, reference.identityKey)
    }

    // MARK: - Integrity / PE→RG

    func testIntegrityIdentifierSetDeterministicOrderAndUniqueness() throws {
        let a = GenerationEngine3QualityValidationDecisionIdentifier("qv-a")
        let b = GenerationEngine3QualityValidationDecisionIdentifier("qv-b")
        let set = try GenerationEngine3QualityValidationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: [a, b]
        )
        XCTAssertEqual(set.orderedDecisionIdentifiers, [a, b])
        XCTAssertTrue(set.contains(a))
        XCTAssertEqual(set.count, 2)

        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationCompactIntegrityIdentifierSet(
                orderedDecisionIdentifiers: [a, b, a]
            )
        )
    }

    func testGeometrySourceIntegrityRepresentation() throws {
        let g1 = GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")
        let g2 = GenerationEngine3GeometryRefinementDecisionIdentifier("rg-2")
        let integrity = try GenerationEngine3LateStageGeometrySourceIntegrity(
            orderedGeometryRefinementDecisionIdentifiers: [g1, g2]
        )
        XCTAssertEqual(integrity.orderedGeometryRefinementDecisionIdentifiers, [g1, g2])
        XCTAssertTrue(integrity.nonEmpty)
        XCTAssertTrue(integrity.contains(g1))
    }

    func testIntegritySetReturnedArrayCannotMutateStoredState() throws {
        let a = GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-a")
        let set = try GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: [a]
        )
        var copy = set.orderedDecisionIdentifiers
        copy.append(GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-b"))
        XCTAssertEqual(set.count, 1)
        XCTAssertEqual(set.orderedDecisionIdentifiers.count, 1)
    }

    // MARK: - Annotation → Publication evidence

    func testAnnotationPublicationEvidenceValidAndRejectsInconsistentAssociationOrPlacement() throws {
        let evidence = try GenerationEngine3AnnotationPublicationCompactEvidence(
            hasAnnotationEvidence: true,
            hasLabelAssociationPresence: true,
            hasLabelPlacementPresence: false,
            hasLabelEvidence: true,
            hasLabelAssociationOrPlacement: true,
            planningLineageOK: true,
            allDescriptorsNonEmpty: true,
            structurePresent: true
        )
        XCTAssertTrue(evidence.hasAnnotationEvidence)
        XCTAssertTrue(evidence.hasLabelAssociationOrPlacement)

        XCTAssertThrowsError(
            try GenerationEngine3AnnotationPublicationCompactEvidence(
                hasAnnotationEvidence: true,
                hasLabelAssociationPresence: false,
                hasLabelPlacementPresence: false,
                hasLabelEvidence: false,
                hasLabelAssociationOrPlacement: true,
                planningLineageOK: true,
                allDescriptorsNonEmpty: true,
                structurePresent: true
            )
        )
    }

    // MARK: - Strategy compact

    func testPaintabilityEvaluationStrategyCompactAuthorityValidConstruction() throws {
        let anchor = GenerationEngine3LateStageLineageAnchor(reference: try peReference())
        let lineage = GenerationEngine3LateStageCompactPassLineage(
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass
        )
        let compact = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: evaluationPass,
            identity: identityBinding,
            passLineage: lineage,
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: anchor
        )
        XCTAssertEqual(
            GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority.sourceDomain,
            .paintabilityEvaluation
        )
        XCTAssertEqual(compact.identity.runIdentity, run)
        XCTAssertEqual(compact.lineageAnchor.descriptor, "regionUsability.finding")
        XCTAssertTrue(compact.nonEmpty)
    }

    func testStrategyCompactRejectsWrongDomainAnchor() throws {
        let qvAnchor = GenerationEngine3LateStageLineageAnchor(reference: try qvReference())
        let lineage = GenerationEngine3LateStageCompactPassLineage(
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass
        )
        XCTAssertThrowsError(
            try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
                sourcePassIdentity: evaluationPass,
                identity: identityBinding,
                passLineage: lineage,
                confidence: .moderate,
                state: .validationReady,
                nonEmpty: true,
                lineageAnchor: qvAnchor
            )
        )
    }

    func testQualityValidationAndPlanningStrategyCompactAuthorities() throws {
        let qvLineage = GenerationEngine3LateStageCompactPassLineage(
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass,
            validationPassIdentity: validationPass
        )
        let qv = try GenerationEngine3QualityValidationStrategyCompactAuthority(
            sourcePassIdentity: validationPass,
            identity: identityBinding,
            passLineage: qvLineage,
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try qvReference())
        )

        let planningLineage = GenerationEngine3LateStageCompactPassLineage(
            authoringPassIdentity: authoringPass,
            constructionPassIdentity: constructionPass,
            refinementPassIdentity: refinementPass,
            evaluationPassIdentity: evaluationPass,
            validationPassIdentity: validationPass,
            planningPassIdentity: planningPass
        )
        let planning = try GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority(
            sourcePassIdentity: planningPass,
            identity: identityBinding,
            passLineage: planningLineage,
            confidence: .moderate,
            state: .planningReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try planningReference())
        )

        let umbrellaQV = GenerationEngine3LateStageStrategyCompactAuthority.qualityValidation(qv)
        let umbrellaPlanning = GenerationEngine3LateStageStrategyCompactAuthority.annotationAndLabelPlanning(planning)
        XCTAssertEqual(umbrellaQV.sourceDomain, .qualityValidation)
        XCTAssertEqual(umbrellaPlanning.sourceDomain, .labelPlanning)
        XCTAssertEqual(umbrellaQV.identity.artworkIdentity, artwork)
    }

    // MARK: - Boundary compact

    func testPaintabilityEvaluationBoundaryCompactAuthority() throws {
        let strategy = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: evaluationPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass
            ),
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try peReference())
        )
        let integrity = try GenerationEngine3PaintabilityEvaluationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: [
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-finding-1"),
                GenerationEngine3PaintabilityEvaluationDecisionIdentifier("pe-finding-2"),
            ]
        )
        let geometry = try GenerationEngine3LateStageGeometrySourceIntegrity(
            orderedGeometryRefinementDecisionIdentifiers: [
                GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")
            ]
        )
        let boundary = try GenerationEngine3PaintabilityEvaluationBoundaryCompactAuthority(
            strategy: strategy,
            hasClassifiablePaintabilityContent: true,
            geometrySourceIntegrity: geometry,
            integrityDecisionIdentifierSet: integrity
        )
        XCTAssertTrue(boundary.hasClassifiablePaintabilityContent)
        XCTAssertEqual(
            GenerationEngine3LateStageBoundaryCompactAuthority
                .paintabilityEvaluation(boundary)
                .sourceDomain,
            .paintabilityEvaluation
        )
    }

    func testBoundaryRejectsAnchorMissingFromIntegritySet() throws {
        let strategy = try GenerationEngine3QualityValidationStrategyCompactAuthority(
            sourcePassIdentity: validationPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass,
                validationPassIdentity: validationPass
            ),
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try qvReference())
        )
        let integrity = try GenerationEngine3QualityValidationCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: [
                GenerationEngine3QualityValidationDecisionIdentifier("other-qv")
            ]
        )
        XCTAssertThrowsError(
            try GenerationEngine3QualityValidationBoundaryCompactAuthority(
                strategy: strategy,
                integrityDecisionIdentifierSet: integrity
            )
        )
    }

    func testAnnotationBoundaryIncludesEvidence() throws {
        let strategy = try GenerationEngine3AnnotationAndLabelPlanningStrategyCompactAuthority(
            sourcePassIdentity: planningPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass,
                validationPassIdentity: validationPass,
                planningPassIdentity: planningPass
            ),
            confidence: .strong,
            state: .planningReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try planningReference())
        )
        let integrity = try GenerationEngine3AnnotationAndLabelPlanningCompactIntegrityIdentifierSet(
            orderedDecisionIdentifiers: [
                GenerationEngine3AnnotationAndLabelPlanningDecisionIdentifier("plan-finding-1")
            ]
        )
        let evidence = try GenerationEngine3AnnotationPublicationCompactEvidence(
            hasAnnotationEvidence: true,
            hasLabelAssociationPresence: true,
            hasLabelPlacementPresence: true,
            hasLabelEvidence: true,
            hasLabelAssociationOrPlacement: true,
            planningLineageOK: true,
            allDescriptorsNonEmpty: true,
            structurePresent: true
        )
        let boundary = try GenerationEngine3AnnotationAndLabelPlanningBoundaryCompactAuthority(
            strategy: strategy,
            integrityDecisionIdentifierSet: integrity,
            evidence: evidence
        )
        XCTAssertTrue(boundary.evidence.planningLineageOK)
        XCTAssertTrue(boundary.evidence.structurePresent)
    }

    // MARK: - Equality / Codable / no decision bodies

    func testDeterministicEqualityAndCodableRoundTrip() throws {
        let strategy = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: evaluationPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass
            ),
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try peReference())
        )
        let again = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: evaluationPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass
            ),
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try peReference())
        )
        XCTAssertEqual(strategy, again)

        let encoded = try JSONEncoder().encode(strategy)
        let decoded = try JSONDecoder().decode(
            GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority.self,
            from: encoded
        )
        XCTAssertEqual(decoded, strategy)
    }

    func testCompactAuthorityDoesNotStoreFullDecisionCollectionType() throws {
        let strategy = try GenerationEngine3PaintabilityEvaluationStrategyCompactAuthority(
            sourcePassIdentity: evaluationPass,
            identity: identityBinding,
            passLineage: GenerationEngine3LateStageCompactPassLineage(
                authoringPassIdentity: authoringPass,
                constructionPassIdentity: constructionPass,
                refinementPassIdentity: refinementPass,
                evaluationPassIdentity: evaluationPass
            ),
            confidence: .strong,
            state: .validationReady,
            nonEmpty: true,
            lineageAnchor: GenerationEngine3LateStageLineageAnchor(reference: try peReference())
        )
        let mirror = Mirror(reflecting: strategy)
        let childTypeNames = mirror.children.map { String(describing: type(of: $0.value)) }
        XCTAssertFalse(childTypeNames.contains { $0.contains("DecisionCollection") })
        XCTAssertFalse(childTypeNames.contains { $0.contains("PaintabilityEvaluationDecision") && !$0.contains("Identifier") && !$0.contains("Reference") && !$0.contains("Anchor") })
        // Anchor/reference types are allowed; full PE product / decision collection are not.
        XCTAssertNil(mirror.children.first { $0.label == "orderedDecisions" })
        XCTAssertNil(mirror.children.first { $0.label == "decisions" })
        XCTAssertNil(mirror.children.first { $0.label == "groups" })
    }

    func testHashableStableAcrossEquivalentValues() throws {
        let a = try GenerationEngine3LateStageGeometrySourceIntegrity(
            orderedGeometryRefinementDecisionIdentifiers: [
                GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")
            ]
        )
        let b = try GenerationEngine3LateStageGeometrySourceIntegrity(
            orderedGeometryRefinementDecisionIdentifiers: [
                GenerationEngine3GeometryRefinementDecisionIdentifier("rg-1")
            ]
        )
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.hashValue, b.hashValue)
    }
}
